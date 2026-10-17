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
    output reg         pc_src,       // 0: PC + 4, 1: Alvo de Salto (ALU / Target)
    output reg         ir_we,
    output reg         reg_we,
    output reg         mem_read,
    output reg         mem_write,
    output reg         alu_src_a,    // 0: rs1, 1: PC
    output reg  [1:0]  alu_src_b,    // 0: rs2, 1: Imediato, 2: Constante 4
    output reg  [3:0]  alu_op,       // Tabela 9 do Block Guide
  	output reg [2:0]   wb_sel,       // 0: ALU, 1: Mem(LSU), 2: PC+4, 3: Zmmul, 4: Xicrc
    output wire [2:0]  state_o       // Estado exposto diretamente via wire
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

    // Conexão contínua direta para observabilidade do estado
    assign state_o = current_state;

    // -------------------------------------------------------------
    // Opcodes Oficiais da ISA RV32I
    // -------------------------------------------------------------
    localparam OPC_R_TYPE  = 7'b0110011; // ADD, SUB, etc.
    localparam OPC_I_TYPE  = 7'b0010011; // ADDI, etc.
    localparam OPC_LOAD    = 7'b0000011; // LW, LH, LB...
    localparam OPC_STORE   = 7'b0100011; // SW, SH, SB
    localparam OPC_BRANCH  = 7'b1100011; // BEQ, BNE, BLT...
    localparam OPC_JAL     = 7'b1101111; // JAL
    localparam OPC_JALR    = 7'b1100111; // JALR
    localparam OPC_LUI     = 7'b0110111; // LUI
    localparam OPC_AUIPC   = 7'b0010111; // AUIPC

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
    // 1. Registrador de Estado Sequencial (Clock + Reset Assíncrono)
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
                    default:   next_state = S_FETCH; // Rejeita opcodes inválidos
                endcase
            end

            S_EXECUTE: begin
                case (opcode)
                    OPC_LOAD,
                    OPC_STORE:  next_state = S_MEMORY;
                    OPC_BRANCH: next_state = S_FETCH;     // Encerra no EXECUTE (3 ciclos)
                    default:    next_state = S_WRITEBACK; // R, I, LUI, JAL, etc.
                endcase
            end

            S_MEMORY: begin
                if (opcode == OPC_LOAD)
                    next_state = S_WRITEBACK;
                else // STORE
                    next_state = S_FETCH;                 // Store termina no ciclo de memória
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
            OPC_LUI: dec_alu_op = ALU_PASS_B;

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
        // Valores default para evitar inferência de latches
        pc_we     = 1'b0;
        pc_src    = 1'b0;
        ir_we     = 1'b0;
        reg_we    = 1'b0;
        mem_read  = 1'b0;
        mem_write = 1'b0;
        alu_src_a = 1'b0;
        alu_src_b = 2'd0;
        alu_op    = ALU_ADD;
        wb_sel    = 2'd0;

        case (current_state)
            S_FETCH: begin
                mem_read = 1'b1;
                ir_we    = 1'b1;
            end

            S_DECODE: begin
                // Estado reservado para amostragem dos operandos (combinacional)
            end

            S_EXECUTE: begin
                alu_op = dec_alu_op;

                case (opcode)
                    OPC_R_TYPE: begin
                        alu_src_a = 1'b0; // rs1
                        alu_src_b = 2'd0; // rs2
                    end

                    OPC_I_TYPE: begin
                        alu_src_a = 1'b0; // rs1
                        alu_src_b = 2'd1; // Imediato
                    end

                    OPC_LOAD, OPC_STORE: begin
                        alu_src_a = 1'b0; // rs1 (endereço base)
                        alu_src_b = 2'd1; // Imediato (offset)
                    end

                    OPC_LUI: begin
                        alu_src_a = 1'b0;
                        alu_src_b = 2'd1; // Passa o imediato via PASS_B
                    end

                    OPC_AUIPC: begin
                        alu_src_a = 1'b1; // PC
                        alu_src_b = 2'd1; // Imediato
                    end

                    OPC_BRANCH: begin
                        if (branch_taken) begin
                            pc_we  = 1'b1;
                            pc_src = 1'b1; // PC alvo de salto
                        end else begin
                            pc_we  = 1'b1;
                            pc_src = 1'b0; // PC + 4
                        end
                    end

                    OPC_JAL, OPC_JALR: begin
                        pc_we  = 1'b0;
                        pc_src = 1'b0;
                    end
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
                	pc_src = 1'b1;
            	else
                  	pc_src = 1'b0;

                if (opcode == OPC_LOAD)
                    wb_sel = 3'd1; // Dado vindo da LSU (Memória)
                else if (opcode == OPC_JAL || opcode == OPC_JALR)
                    wb_sel = 3'd2; // Salva PC + 4 no registrador rd
                else if (opcode == OPC_R_TYPE && funct7 == 7'b0000001)
                    wb_sel = 3'd3; // Resultado do Multiplicador (Zmmul)
                else if (opcode == OPC_R_TYPE && funct7 == 7'b1000000)
                    wb_sel = 3'd4; // Resultado do CRC-16 (Xicrc)
                else
                    wb_sel = 3'd0; // Resultado padrão da ULA
            end
        endcase
    end

endmodule