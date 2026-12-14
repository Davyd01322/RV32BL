`timescale 1ns/1ps

module control_unit (
    input  wire        clk,
    input  wire        rst,

    // Campos extraídos do registrador de instrução (IR)
    input  wire [6:0]  opcode,
    input  wire [2:0]  funct3,
    input  wire [6:0]  funct7,

    // Decisão vinda do branch_comparator
    input  wire        branch_taken,

    // Sinais de controle do Datapath
    output reg         pc_we,
    output reg         pc_src,       // 0: PC + 4, 1: Alvo de Salto (Branch/JAL/JALR)
    output reg         ir_we,
    output reg         reg_we,
    output reg         mem_read,
    output reg         mem_write,
    output reg         alu_src_a,    // 0: rs1, 1: PC
    output reg         alu_src_b,    // 0: rs2, 1: Imediato
    output reg  [3:0]  alu_op,       // Tabela 9 do Block Guide
    output reg  [1:0]  wb_sel,       // 0: Execution Unit (ALU/Zmmul/Xicrc), 1: Mem(LSU), 2: PC+4
    output wire [2:0]  state_o       // Estado atual da FSM
);

    // -------------------------------------------------------------
    // Codificação dos Estados da FSM (5 Estágios)
    // -------------------------------------------------------------
    localparam S_FETCH     = 3'd0;
    localparam S_DECODE    = 3'd1;
    localparam S_EXECUTE   = 3'd2;
    localparam S_MEMORY    = 3'd3;
    localparam S_WRITEBACK = 3'd4;

    reg [2:0] current_state, next_state;
    assign state_o = current_state;

    // -------------------------------------------------------------
    // Opcodes Oficiais da ISA RV32I
    // -------------------------------------------------------------
    localparam OPC_R_TYPE  = 7'b0110011; // ADD, SUB, Zmmul, Xicrc...
    localparam OPC_I_TYPE  = 7'b0010011; // ADDI, SLTI, shifts...
    localparam OPC_LOAD    = 7'b0000011; // LB, LH, LW, LBU, LHU
    localparam OPC_STORE   = 7'b0100011; // SB, SH, SW
    localparam OPC_BRANCH  = 7'b1100011; // BEQ, BNE, BLT, BGE, BLTU, BGEU
    localparam OPC_JAL     = 7'b1101111; // JAL
    localparam OPC_JALR    = 7'b1100111; // JALR
    localparam OPC_LUI     = 7'b0110111; // LUI
    localparam OPC_AUIPC   = 7'b0010111; // AUIPC
    localparam OPC_FENCE   = 7'b0001111; // FENCE (NOP em núcleo in-order sem cache)
    localparam OPC_SYSTEM  = 7'b1110011; // ECALL, EBREAK (NOP em bare-metal)

    // Códigos da ULA (Tabela 9 do Block Guide)
    localparam ALU_PASS_B  = 4'h0;
    localparam ALU_ADD     = 4'h1;
    localparam ALU_SUB     = 4'h2;
    localparam ALU_AND     = 4'h3;
    localparam ALU_OR      = 4'h4;
    localparam ALU_XOR     = 4'h5;
    localparam ALU_SLL     = 4'h6;
    localparam ALU_SRL     = 4'h7;
    localparam ALU_SRA     = 4'h8;
    localparam ALU_SLT     = 4'h9;
    localparam ALU_SLTU    = 4'hA;

    // -------------------------------------------------------------
    // 1. Registrador de Estado Sequencial
    // -------------------------------------------------------------
    always @(posedge clk or posedge rst) begin
        if (rst)
            current_state <= S_FETCH;
        else
            current_state <= next_state;
    end

    // -------------------------------------------------------------
    // 2. Lógica Combinacional de Próximo Estado
    // -------------------------------------------------------------
    always @(*) begin
        case (current_state)
            S_FETCH: begin
                next_state = S_DECODE;
            end

            S_DECODE: begin
                case (opcode)
                    OPC_R_TYPE,
                    OPC_I_TYPE,
                    OPC_LOAD,
                    OPC_STORE,
                    OPC_BRANCH,
                    OPC_JAL,
                    OPC_JALR,
                    OPC_LUI,
                    OPC_AUIPC: next_state = S_EXECUTE;
                    // FENCE, ECALL, EBREAK ou opcode desconhecido -> NOP (avança PC+4)
                    default:   next_state = S_FETCH;
                endcase
            end

            S_EXECUTE: begin
                case (opcode)
                    OPC_LOAD,
                    OPC_STORE:  next_state = S_MEMORY;
                    OPC_BRANCH: next_state = S_FETCH;     // Branch encerra no EXECUTE (3 ciclos)
                    default:    next_state = S_WRITEBACK; // R, I, LUI, AUIPC, JAL, JALR
                endcase
            end

            S_MEMORY: begin
                if (opcode == OPC_LOAD)
                    next_state = S_WRITEBACK;
                else
                    next_state = S_FETCH;                 // Store encerra no MEMORY (4 ciclos)
            end

            S_WRITEBACK: begin
                next_state = S_FETCH;
            end

            default: next_state = S_FETCH;
        endcase
    end

    // -------------------------------------------------------------
    // 3. Decodificação da Operação da ULA (Combinacional)
    // -------------------------------------------------------------
    reg [3:0] dec_alu_op;
    always @(*) begin
        case (opcode)
            OPC_LOAD, OPC_STORE, OPC_AUIPC: dec_alu_op = ALU_ADD;
            OPC_LUI:                        dec_alu_op = ALU_PASS_B;

            OPC_I_TYPE: begin
                case (funct3)
                    3'b000: dec_alu_op = ALU_ADD;
                    3'b010: dec_alu_op = ALU_SLT;
                    3'b011: dec_alu_op = ALU_SLTU;
                    3'b100: dec_alu_op = ALU_XOR;
                    3'b110: dec_alu_op = ALU_OR;
                    3'b111: dec_alu_op = ALU_AND;
                    3'b001: dec_alu_op = ALU_SLL;
                    3'b101: dec_alu_op = (funct7[5]) ? ALU_SRA : ALU_SRL;
                    default: dec_alu_op = ALU_ADD;
                endcase
            end

            OPC_R_TYPE: begin
                case (funct3)
                    3'b000: dec_alu_op = (funct7[5]) ? ALU_SUB : ALU_ADD;
                    3'b001: dec_alu_op = ALU_SLL;
                    3'b010: dec_alu_op = ALU_SLT;
                    3'b011: dec_alu_op = ALU_SLTU;
                    3'b100: dec_alu_op = ALU_XOR;
                    3'b101: dec_alu_op = (funct7[5]) ? ALU_SRA : ALU_SRL;
                    3'b110: dec_alu_op = ALU_OR;
                    3'b111: dec_alu_op = ALU_AND;
                    default: dec_alu_op = ALU_ADD;
                endcase
            end

            default: dec_alu_op = ALU_ADD;
        endcase
    end

    // -------------------------------------------------------------
    // 4. Lógica de Saída dos Sinais de Controle (por Estado)
    // -------------------------------------------------------------
    always @(*) begin
        // Valores default para evitar latches
        pc_we     = 1'b0;
        pc_src    = 1'b0;
        ir_we     = 1'b0;
        reg_we    = 1'b0;
        mem_read  = 1'b0;
        mem_write = 1'b0;
        alu_src_a = 1'b0;
        alu_src_b = 1'b0;
        alu_op    = ALU_ADD;
        wb_sel    = 2'd0;

        case (current_state)
            S_FETCH: begin
                mem_read = 1'b1;
                ir_we    = 1'b1;
            end

            S_DECODE: begin
                case (opcode)
                    OPC_R_TYPE,
                    OPC_I_TYPE,
                    OPC_LOAD,
                    OPC_STORE,
                    OPC_BRANCH,
                    OPC_JAL,
                    OPC_JALR,
                    OPC_LUI,
                    OPC_AUIPC: begin
                        // Amostragem de operandos (combinacional)
                    end
                    default: begin
                        // FENCE / ECALL / EBREAK / opcode inválido: NOP real (avança PC+4)
                        pc_we  = 1'b1;
                        pc_src = 1'b0;
                    end
                endcase
            end

            S_EXECUTE: begin
                alu_op = dec_alu_op;

                case (opcode)
                    OPC_R_TYPE: begin
                        alu_src_a = 1'b0; // rs1
                        alu_src_b = 1'b0; // rs2
                    end

                    OPC_I_TYPE, OPC_LOAD, OPC_STORE: begin
                        alu_src_a = 1'b0; // rs1
                        alu_src_b = 1'b1; // Imediato
                    end

                    OPC_LUI: begin
                        alu_src_a = 1'b0;
                        alu_src_b = 1'b1; // Imediato via PASS_B
                    end

                    OPC_AUIPC: begin
                        alu_src_a = 1'b1; // PC
                        alu_src_b = 1'b1; // Imediato
                    end

                    OPC_BRANCH: begin
                        pc_we  = 1'b1;
                        pc_src = branch_taken; // 1: alvo, 0: PC + 4
                    end

                    OPC_JAL, OPC_JALR: begin
                        // Salto e gravação de PC+4 ocorrem simultaneamente em S_WRITEBACK
                        pc_we  = 1'b0;
                        pc_src = 1'b0;
                    end

                    default: ;
                endcase
            end

            S_MEMORY: begin
                if (opcode == OPC_LOAD) begin
                    mem_read = 1'b1;
                end else if (opcode == OPC_STORE) begin
                    mem_write = 1'b1;
                    pc_we     = 1'b1;
                    pc_src    = 1'b0; // PC + 4
                end
            end

            S_WRITEBACK: begin
                reg_we = 1'b1;
                pc_we  = 1'b1;

                if (opcode == OPC_JAL || opcode == OPC_JALR)
                    pc_src = 1'b1; // Atualiza PC com alvo do salto
                else
                    pc_src = 1'b0; // PC + 4

                if (opcode == OPC_LOAD)
                    wb_sel = 2'd1; // Dado da LSU (Memória / GPIO)
                else if (opcode == OPC_JAL || opcode == OPC_JALR)
                    wb_sel = 2'd2; // Salva PC + 4 em rd
                else
                    wb_sel = 2'd0; // Resultado da Execution Unit (ULA / Zmmul / Xicrc)
            end

            default: ;
        endcase
    end
endmodule