//  ---------- INLCUDED BLOCK: MUX4_32  ---------- 
module MUX4_32 (
  input [31:0] A, B, C, D,
  input [1:0] S,
  output reg [31:0] Z
);
  always @(*) begin
    case (S)
      2'b00: Z <= A;
      2'b01: Z <= B;
      2'b10: Z <= C;
      2'b11: Z <= D;
    endcase
  end
endmodule



//  ---------- INLCUDED BLOCK: MUX2_32  ---------- 
module MUX2_32 (
  input [31:0] A, 
  input [31:0] B, 
  input S, 
  output [31:0] Z
);
  assign Z = (S) ? B : A;
endmodule



//  ---------- INLCUDED BLOCK: alu32  ---------- 
module alu32 (
    input [31:0] a, b,
    input [3:0] opcode,
  	output reg [31:0] result,
    output zero, negative
);
  	localparam PASS_B=4'h0;
    localparam ADD=4'h1, SUB=4'h2, AND=4'h3, OR=4'h4, XOR=4'h5; 
  	localparam SLL=4'h6, SRL=4'h7, SRA=4'h8, SLT=4'h9, SLTU=4'hA;
    
    always @(*) begin
        case(opcode)
          	PASS_B: result = b;
            ADD: result = a + b;
            SUB: result = a - b;
            AND: result = a & b;
            OR:  result = a | b;
            XOR: result = a ^ b;
          	SLL: result = a << b[4:0];
          	SRL: result = a >> b[4:0];
          	SRA: result = $signed(a) >>> b[4:0];
          	SLT: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
          	SLTU: result = {31'b0, (a < b)};
            default: result = 32'h0;
        endcase
    end
    
    assign zero = (result == 0);
  	assign negative = result[31];
endmodule



//  ---------- INLCUDED BLOCK: immediate_gen  ---------- 
module immediate_gen(
  input wire [31:0] i_instruction,
  output reg [31:0] o_immediate
);
  localparam I_type = 7'b0010011, S_type = 7'b0100011, B_type = 7'b1100011;
  localparam U_type = 7'b0110111, J_type = 7'b1101111, LOAD = 7'b0000011;
  localparam JALR = 7'b1100111, AUIPC = 7'b0010111;
  
  wire [6:0] opcode = i_instruction[6:0];
  
  always @(*) begin
    case (opcode)
      I_type, LOAD, JALR: o_immediate = {{20{i_instruction[31]}}, i_instruction[31:20]};
      S_type: o_immediate = {{20{i_instruction[31]}}, i_instruction[31:25], i_instruction[11:7]};
      B_type: o_immediate = {{20{i_instruction[31]}}, i_instruction[7], i_instruction[30:25], i_instruction[11:8], 1'b0};
      U_type, AUIPC: o_immediate = {i_instruction[31:12], 12'b0};
      J_type: begin 
        o_immediate = {
          {12{i_instruction[31]}}, i_instruction[19:12], i_instruction[20], i_instruction[30:21], 1'b0
        };
      end
	  default: o_immediate = 32'b0;
	endcase
 end
endmodule



//  ---------- INLCUDED BLOCK: branch_comparator  ---------- 
`timescale 1ns/1ps

module branch_comparator (
    input  wire [31:0] rs1,
    input  wire [31:0] rs2,
    input  wire [2:0]  funct3,
    output reg         branch_taken
);

    // Mapeamento dos códigos funct3 conforme a ISA RV32I
    localparam BEQ  = 3'b000; // Branch if Equal
    localparam BNE  = 3'b001; // Branch if Not Equal
    localparam BLT  = 3'b100; // Branch if Less Than (com sinal)
    localparam BGE  = 3'b101; // Branch if Greater or Equal (com sinal)
    localparam BLTU = 3'b110; // Branch if Less Than Unsigned (sem sinal)
    localparam BGEU = 3'b111; // Branch if Greater or Equal Unsigned (sem sinal)

    always @(*) begin
        case (funct3)
            BEQ:  branch_taken = (rs1 == rs2);
            BNE:  branch_taken = (rs1 != rs2);
            BLT:  branch_taken = ($signed(rs1) < $signed(rs2));
            BGE:  branch_taken = ($signed(rs1) >= $signed(rs2));
            BLTU: branch_taken = (rs1 < rs2);
            BGEU: branch_taken = (rs1 >= rs2);
            default: branch_taken = 1'b0;
        endcase
    end

endmodule



//  ---------- INLCUDED BLOCK: register_file  ---------- 
`timescale 1ns/1ps

module register_file (
    input  wire        clk,
    input  wire        rst,
    input  wire        we,          // Write Enable
    input  wire [4:0]  ra1,         // Endereço de leitura 1 (rs1)
    input  wire [4:0]  ra2,         // Endereço de leitura 2 (rs2)
    input  wire [4:0]  wa,          // Endereço de escrita (rd)
    input  wire [31:0] wd,          // Dado para escrita
    output wire [31:0] rd1,         // Dado lido 1 (combinacional)
    output wire [31:0] rd2          // Dado lido 2 (combinacional)
);

    // Matriz de 32 registradores de 32 bits
    reg [31:0] regs [31:0];
    integer i;

    // -------------------------------------------------------------
    // 1. LEITURAS ASSÍNCRONAS / COMBINACIONAIS (Imediatas)
    // O registrador x0 é fixo em zero por hardware
    // -------------------------------------------------------------
    assign rd1 = (ra1 == 5'd0) ? 32'h00000000 : regs[ra1];
    assign rd2 = (ra2 == 5'd0) ? 32'h00000000 : regs[ra2];

    // -------------------------------------------------------------
    // 2. ESCRITA SÍNCRONA (Apenas na borda de subida do clock)
    // -------------------------------------------------------------
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1) begin
                regs[i] <= 32'h00000000;
            end
        end else if (we && (wa != 5'd0)) begin
            regs[wa] <= wd;
        end
    end

endmodule



//  ---------- INLCUDED BLOCK: control_unit  ---------- 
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
                else
                    wb_sel = 3'd0; // Resultado da Execution Unit (ULA / Zmmul / Xicrc)
            end
        endcase
    end

endmodule



//  ---------- INLCUDED BLOCK: crc_xicrc  ---------- 
`timescale 1ns/1ps

// =============================================================================
// CONTRATO DE INTERFACE: Unidade CRC-16 Customizada Xicrc (Fase 3)
// Natureza: Puramente Combinacional (sem clock, latência zero no EXECUTE)
// Polinômio CRC-16-CCITT: 0x1021 (x^16 + x^12 + x^5 + 1)
// Semente inicial: b[15:0] (vindo de rs2)
// Dado de entrada: a[31:0] (vindo de rs1)
// Operações (funct3[1:0]):
//   2'b00 (CRCB) : Processa 1 byte  -> a[7:0]
//   2'b01 (CRCH) : Processa 2 bytes -> a[7:0] seguido de a[15:8]
//   2'b10 (CRCW) : Processa 4 bytes -> a[7:0], a[15:8], a[23:16], a[31:24]
// =============================================================================

module crc_xicrc (
    input  wire [31:0] a,       // Dado de entrada vindo de rs1 (Little-Endian)
    input  wire [31:0] b,       // Valor inicial/acumulado do CRC vindo de rs2 (b[15:0])
    input  wire [2:0]  crc_op,  // Conectado a funct3 da instrução
    output reg  [31:0] result   // Saída: {16'h0000, crc_calculado[15:0]}
);

    // Função combinacional para processar 1 byte com polinômio 0x1021 (CCITT)
    function [15:0] step_byte;
        input [15:0] crc_in;
        input [7:0]  data_in;
        reg   [15:0] c;
        integer i;
        begin
            c = crc_in;
            for (i = 7; i >= 0; i = i - 1) begin
                if (c[15] ^ data_in[i])
                    c = (c << 1) ^ 16'h1021;
                else
                    c = c << 1;
            end
            step_byte = c;
        end
    endfunction

    reg [15:0] crc_b;
    reg [15:0] crc_h1, crc_h0;
    reg [15:0] crc_w3, crc_w2, crc_w1, crc_w0;

    always @(*) begin
        // Ordem de fluxo de bytes do firmware oficial da competição (CPA Wernher von Braun):
        // CRCB: 1 byte a[7:0]
        crc_b  = step_byte(b[15:0], a[7:0]);

        // CRCH: a[15:8] depois a[7:0]
        crc_h1 = step_byte(b[15:0], a[15:8]);
        crc_h0 = step_byte(crc_h1,  a[7:0]);

        // CRCW: a[31:24] -> a[23:16] -> a[15:8] -> a[7:0]
        crc_w3 = step_byte(b[15:0], a[31:24]);
        crc_w2 = step_byte(crc_w3,  a[23:16]);
        crc_w1 = step_byte(crc_w2,  a[15:8]);
        crc_w0 = step_byte(crc_w1,  a[7:0]);

        case (crc_op[1:0])
            2'b00:   result = {16'h0000, crc_b};  // CRCB
            2'b01:   result = {16'h0000, crc_h0}; // CRCH
            2'b10:   result = {16'h0000, crc_w0}; // CRCW
            default: result = 32'h00000000;
        endcase
    end

endmodule



//  ---------- INLCUDED BLOCK: multiplier_zmmul  ---------- 
`timescale 1ns/1ps

// =============================================================================
// CONTRATO DE INTERFACE: Multiplicador Zmmul (Fase 3)
// Natureza: Puramente Combinacional (executa no estágio EXECUTE)
// Operações (mul_op / funct3[1:0]):
//   2'b00 (MUL)    : (signed(a)   * signed(b))[31:0]
//   2'b01 (MULH)   : (signed(a)   * signed(b))[63:32]
//   2'b10 (MULHSU) : (signed(a)   * unsigned(b))[63:32]
//   2'b11 (MULHU)  : (unsigned(a) * unsigned(b))[63:32]
// =============================================================================

module multiplier_zmmul (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [2:0]  mul_op,
    output reg  [31:0] result
);

    reg [63:0] complete_mul;

    always @(*) begin
        case (mul_op[1:0])
            2'b00: begin // MUL (signed * signed, lower 32)
                complete_mul = $signed({{32{a[31]}}, a}) * $signed({{32{b[31]}}, b});
                result = complete_mul[31:0];
            end
            2'b01: begin // MULH (signed * signed, upper 32)
                complete_mul = $signed({{32{a[31]}}, a}) * $signed({{32{b[31]}}, b});
                result = complete_mul[63:32];
            end
            2'b10: begin // MULHSU (signed * unsigned, upper 32)
                complete_mul = $signed({{32{a[31]}}, a}) * $signed({32'b0, b});
                result = complete_mul[63:32];
            end
            2'b11: begin // MULHU (unsigned * unsigned, upper 32)
                complete_mul = $signed({32'b0, a}) * $signed({32'b0, b});
                result = complete_mul[63:32];
            end
            default: begin
                result = 32'b0;
            end
        endcase
    end

endmodule



//  ---------- INLCUDED BLOCK: rvbl2_datapath_registers  ---------- 
`timescale 1ns/1ps

module rvbl2_datapath_registers (
    input  wire        clk,
    input  wire        rst,

    // Sinais para o PC e Cálculo Interno do Próximo Estado
    input  wire        pc_we,
    input  wire        pc_src,         // 0: PC+4, 1: Alvo do Salto (da Control Unit)
    input  wire [31:0] imm_i,          // Imediato de 32 bits (do Immediate Gen)
    input  wire [31:0] rs1_data_i,     // Dado de rs1/rd1 (do Register File, para JALR)
    output reg  [31:0] pc_o,
    output wire [31:0] pc_plus_4_o,

    // Sinais do Registrador de Instrução (IR)
    input  wire        ir_we,
    input  wire [31:0] instr_i,        // Instrução vinda da memória/stub
    output wire [31:0] instr_o,        // Instrução completa para o Immediate Gen
    output wire [6:0]  opcode_o,       // Para Control Unit e Execution Unit
    output wire [2:0]  funct3_o,       // Para Control, Execution, Branch e LSU
    output wire [6:0]  funct7_o,       // Para Control e Execution Unit
    output wire [4:0]  rs1_o,          // Para ra1 do Register File
    output wire [4:0]  rs2_o,          // Para ra2 do Register File
    output wire [4:0]  rd_o,           // Para wa do Register File

    // Registrador ALUOut (Captura o resultado no final de EXECUTE)
    input  wire [31:0] alu_result_i,   // Ligado no 'result' da Execution Unit
    output reg  [31:0] alu_out_o       // Ligado no MUX de Writeback e LSU
);

    // -------------------------------------------------------------------------
    // 1. Registrador de Instrução (IR) e Fatiamento de Campos
    // -------------------------------------------------------------------------
    reg [31:0] ir_reg;

    always @(posedge clk or posedge rst) begin
        if (rst)
            ir_reg <= 32'h00000013; // NOP (addi x0, x0, 0)
        else if (ir_we)
            ir_reg <= instr_i;
    end

    assign instr_o  = ir_reg;
    assign opcode_o = ir_reg[6:0];
    assign rd_o     = ir_reg[11:7];
    assign funct3_o = ir_reg[14:12];
    assign rs1_o    = ir_reg[19:15];
    assign rs2_o    = ir_reg[24:20];
    assign funct7_o = ir_reg[31:25];

    // -------------------------------------------------------------------------
    // 2. Lógica Combinacional do Próximo PC (Resolvida Internamente)
    // -------------------------------------------------------------------------
    assign pc_plus_4_o = pc_o + 32'd4;

    // Se a instrução for JALR (opcode 7'b1100111), alvo é (rs1 + imm) com bit 0 zerado.
    // Para Branch e JAL, o alvo é simplesmente (PC + imm).
    wire [31:0] pc_target = (opcode_o == 7'b1100111) ? 
                            ((rs1_data_i + imm_i) & ~32'd1) : 
                            (pc_o + imm_i);

    // Multiplexador de decisão do próximo PC
    wire [31:0] pc_next = (pc_src) ? pc_target : pc_plus_4_o;

    // Atualização sequencial do PC (Reset no endereço oficial 0x00400000)
    always @(posedge clk or posedge rst) begin
        if (rst)
            pc_o <= 32'h00400000;
        else if (pc_we)
            pc_o <= pc_next;
    end

    // -------------------------------------------------------------------------
    // 3. Registrador de Saída da ULA (ALUOut Register)
    // -------------------------------------------------------------------------
    always @(posedge clk or posedge rst) begin
        if (rst)
            alu_out_o <= 32'h00000000;
        else
            alu_out_o <= alu_result_i;
    end

endmodule



//  ---------- INLCUDED BLOCK: load_store_unit  ---------- 
`timescale 1ns/1ps

module load_store_unit (
    input  wire [31:0] addr,
    input  wire [31:0] store_data,
    input  wire [2:0]  funct3,
    output reg  [31:0] load_result,

    input  wire [31:0] mem_rdata,
    output reg  [3:0]  byte_enable,
    output reg  [31:0] mem_wdata,
    output wire [31:0] mem_addr
);

    assign mem_addr = {addr[31:2], 2'b00};
    wire [1:0] byte_offset = addr[1:0];

    wire [7:0]  read_byte_val = mem_rdata[(byte_offset * 8) +: 8];
    wire [15:0] read_half_val = byte_offset[1] ? mem_rdata[31:16] : mem_rdata[15:0];

    always @(*) begin
        case (funct3)
            3'b000, 3'b101: begin // SB
                byte_enable = 4'b0001 << byte_offset;
                mem_wdata   = {24'b0, store_data[7:0]} << (byte_offset * 8);
            end
            3'b001, 3'b110: begin // SH
                byte_enable = byte_offset[1] ? 4'b1100 : 4'b0011;
                mem_wdata   = byte_offset[1] ? {store_data[15:0], 16'b0} : {16'b0, store_data[15:0]};
            end
            3'b010, 3'b111: begin // SW
                byte_enable = 4'b1111;
                mem_wdata   = store_data;
            end
            default: begin
                byte_enable = 4'b0000;
                mem_wdata   = 32'h00000000;
            end
        endcase
    end

    always @(*) begin
        case (funct3)
            3'b000: begin // LB
                load_result = {{24{read_byte_val[7]}}, read_byte_val};
            end
            3'b001: begin // LH
                load_result = {{16{read_half_val[15]}}, read_half_val};
            end
            3'b010: begin // LW
                load_result = mem_rdata;
            end
            3'b100, 3'b011: begin // LBU
                load_result = {24'b0, read_byte_val};
            end
            3'b101: begin // LHU
                load_result = {16'b0, read_half_val};
            end
            default: begin
                load_result = mem_rdata;
            end
        endcase
    end

endmodule



//  ---------- INLCUDED BLOCK: memory_decoder  ---------- 
`timescale 1ns/1ps

module memory_decoder (
    input  wire [31:0] address_i,
    input  wire [31:0] data_i,
    input  wire        we_i,
    input  wire        oe_i,
    input  wire [3:0]  bw_i,
    output reg  [31:0] data_o,

    input  wire [31:0] imem_data_i,
    output wire [31:0] imem_address_o,
    output reg         imem_oe_o,

    input  wire [31:0] dmem_data_i,
    output wire [31:0] dmem_address_o,
    output wire [31:0] dmem_data_o,
    output reg         dmem_we_o,
    output reg         dmem_oe_o,
    output wire [3:0]  dmem_bw_o,

    input  wire [31:0] gpio_data_i,
    output reg         gpio_we_o,
    output reg         gpio_oe_o
);

    assign imem_address_o = address_i;
    assign dmem_address_o = address_i;
    assign dmem_data_o    = data_i;
    assign dmem_bw_o      = bw_i;

    always @(*) begin
        imem_oe_o = 1'b0;
        dmem_we_o = 1'b0;
        dmem_oe_o = 1'b0;
        gpio_we_o = 1'b0;
        gpio_oe_o = 1'b0;
        data_o    = 32'h00000000;

        if (address_i >= 32'h0040_0000 && address_i <= 32'h007F_FFFF) begin
            imem_oe_o = oe_i;
            data_o    = imem_data_i;
        end else if ((address_i >= 32'h1001_2000 && address_i <= 32'h1001_2FFF) ||
                     (address_i[31:16] == 16'h1002) || 
                     (address_i[31:16] == 16'h2000)) begin
            gpio_we_o = we_i;
            gpio_oe_o = oe_i;
            data_o    = gpio_data_i;
        end else begin
            dmem_we_o = we_i;
            dmem_oe_o = oe_i;
            data_o    = dmem_data_i;
        end
    end

endmodule



//  ---------- INLCUDED BLOCK: data_memory  ---------- 
`timescale 1ns/1ps

module data_memory #(
    parameter WORDS = 512
) (
    input  wire        clk,
    input  wire [31:0] address_i,
    input  wire        we_i,
    input  wire        oe_i,
    input  wire [3:0]  bw_i,
    input  wire [31:0] wdata_i,
    output reg  [31:0] rdata_o
);

    reg [31:0] ram [0:WORDS-1];
    integer i;

    initial begin
        for (i = 0; i < WORDS; i = i + 1) begin
            ram[i] = 32'h00000000;
        end
    end

    wire [8:0] word_addr = address_i[10:2];

    always @(posedge clk) begin
        if (we_i) begin
            if (bw_i[0]) ram[word_addr][ 7: 0] <= wdata_i[ 7: 0];
            if (bw_i[1]) ram[word_addr][15: 8] <= wdata_i[15: 8];
            if (bw_i[2]) ram[word_addr][23:16] <= wdata_i[23:16];
            if (bw_i[3]) ram[word_addr][31:24] <= wdata_i[31:24];
        end
    end

    always @(*) begin
        rdata_o = ram[word_addr];
    end

endmodule



//  ---------- INLCUDED BLOCK: gpio_controller  ---------- 
`timescale 1ns/1ps

module gpio_controller (
    input  wire        clk,
    input  wire        rst,

    input  wire        we_i,
    input  wire        oe_i,
    input  wire [3:0]  addr_i,
    input  wire [31:0] wdata_i,
    output reg  [31:0] rdata_o,

    input  wire [7:0]  pins_i,
    output wire [7:0]  pins_o,
    output wire [7:0]  pins_oe
);

    reg [7:0] gpio_out_reg;
    reg [7:0] gpio_oe_reg;

    assign pins_o  = gpio_out_reg;
    assign pins_oe = gpio_oe_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            gpio_out_reg <= 8'h00;
            gpio_oe_reg  <= 8'h00;
        end else if (we_i) begin
            case (addr_i)
                4'h0: gpio_out_reg <= wdata_i[7:0];
                4'h4: gpio_oe_reg  <= wdata_i[7:0];
                4'hC: gpio_out_reg <= wdata_i[7:0];
                default: ;
            endcase
        end
    end

    always @(*) begin
        case (addr_i)
            4'h0:    rdata_o = {24'h000000, pins_i};
            4'h4:    rdata_o = {24'h000000, gpio_oe_reg};
            4'h8:    rdata_o = {24'h000000, pins_i};
            4'hC:    rdata_o = {24'h000000, gpio_out_reg};
            default: rdata_o = 32'h00000000;
        endcase
    end

endmodule



//  ---------- INLCUDED BLOCK: rvbl2_memory_subsystem  ---------- 
`timescale 1ns/1ps

module rvbl2_memory_subsystem #(
    parameter ROM_WORDS = 512,          // Capacidade da ROM em palavras de 32 bits (2048 bytes)
    parameter RAM_WORDS = 512           // Capacidade da RAM em palavras de 32 bits (2048 bytes)
) (
    input  wire        clk,
    input  wire        rst,

    // Interface com o Datapath e FSM
    input  wire [31:0] pc_i,            // Endereço de busca (vem do PC)
    input  wire [31:0] alu_addr_i,      // Endereço de dados (vem da saída da ALU)
    input  wire [31:0] store_data_i,    // Dado de escrita de rs2 (vem do Register File)
    input  wire [2:0]  funct3_i,        // Define tipo/tamanho (IR[14:12])
    input  wire        mem_read_i,      // Sinal de leitura da FSM
    input  wire        mem_write_i,     // Sinal de escrita da FSM
    input  wire [2:0]  state_i,         // Estado atual da FSM (state_o)

    // Saídas limpas para o Datapath
    output wire [31:0] instr_o,         // Instrução buscada para alimentar o registrador IR
    output wire [31:0] load_result_o,   // Dado lido para o MUX de Writeback (rd)

    // Interface com os Pinos de I/O Externos (MMIO GPIO)
    input  wire [7:0]  pins_i,
    output wire [7:0]  pins_o,
    output wire [7:0]  pins_oe
);

    // =========================================================================
    // 1. MEMÓRIA DE INSTRUÇÕES EMBUTIDA (ROM - Base: 0x00400000)
    // =========================================================================
    reg [31:0] imem_rom [0:ROM_WORDS-1];
    integer k;

    initial begin
        // Inicializa toda a memória com NOPs (addi x0, x0, 0)
        for (k = 0; k < ROM_WORDS; k = k + 1) begin
            imem_rom[k] = 32'h00000013;
        end

        // Firmware de Teste: test_basic (54 instruções geradas a partir de 0x00400000)
        imem_rom[  0] = 32'h00000F13; // [0x00400000] addi	x30,x0,0
        imem_rom[  1] = 32'h00000F93; // [0x00400004] addi	x31,x0,0
        imem_rom[  2] = 32'h123450B7; // [0x00400008] lui	x1,0x12345
        imem_rom[  3] = 32'h00000117; // [0x0040000C] auipc	x2,0x0
        imem_rom[  4] = 32'h00A00193; // [0x00400010] addi	x3,x0,10
        imem_rom[  5] = 32'hFFB00213; // [0x00400014] addi	x4,x0,-5
        imem_rom[  6] = 32'h0141A293; // [0x00400018] slti	x5,x3,20
        imem_rom[  7] = 32'h0051A313; // [0x0040001C] slti	x6,x3,5
        imem_rom[  8] = 32'h0141B393; // [0x00400020] sltiu	x7,x3,20
        imem_rom[  9] = 32'h00A23413; // [0x00400024] sltiu	x8,x4,10
        imem_rom[ 10] = 32'h00F1C493; // [0x00400028] xori	x9,x3,15
        imem_rom[ 11] = 32'h0051E513; // [0x0040002C] ori	x10,x3,5
        imem_rom[ 12] = 32'h00E1F593; // [0x00400030] andi	x11,x3,14
        imem_rom[ 13] = 32'h00219613; // [0x00400034] slli	x12,x3,0x2
        imem_rom[ 14] = 32'h00165693; // [0x00400038] srli	x13,x12,0x1
        imem_rom[ 15] = 32'h40125713; // [0x0040003C] srai	x14,x4,0x1
        imem_rom[ 16] = 32'h00D187B3; // [0x00400040] add	x15,x3,x13
        imem_rom[ 17] = 32'h40368833; // [0x00400044] sub	x16,x13,x3
        imem_rom[ 18] = 32'h005198B3; // [0x00400048] sll	x17,x3,x5
        imem_rom[ 19] = 32'h00322933; // [0x0040004C] slt	x18,x4,x3
        imem_rom[ 20] = 32'h0041B9B3; // [0x00400050] sltu	x19,x3,x4
        imem_rom[ 21] = 32'h00D1CA33; // [0x00400054] xor	x20,x3,x13
        imem_rom[ 22] = 32'h0056DAB3; // [0x00400058] srl	x21,x13,x5
        imem_rom[ 23] = 32'h40525B33; // [0x0040005C] sra	x22,x4,x5
        imem_rom[ 24] = 32'h00D1EBB3; // [0x00400060] or	x23,x3,x13
        imem_rom[ 25] = 32'h00D1FC33; // [0x00400064] and	x24,x3,x13
        imem_rom[ 26] = 32'h01018463; // [0x00400068] beq	x3,x16,400070 <_start+0x70>
        imem_rom[ 27] = 32'h001F0F13; // [0x0040006C] addi	x30,x30,1
        imem_rom[ 28] = 32'h00D19463; // [0x00400070] bne	x3,x13,400078 <_start+0x78>
        imem_rom[ 29] = 32'h002F0F13; // [0x00400074] addi	x30,x30,2
        imem_rom[ 30] = 32'h00324463; // [0x00400078] blt	x4,x3,400080 <_start+0x80>
        imem_rom[ 31] = 32'h004F0F13; // [0x0040007C] addi	x30,x30,4
        imem_rom[ 32] = 32'h0041D463; // [0x00400080] bge	x3,x4,400088 <_start+0x88>
        imem_rom[ 33] = 32'h008F0F13; // [0x00400084] addi	x30,x30,8
        imem_rom[ 34] = 32'h0041E463; // [0x00400088] bltu	x3,x4,400090 <_start+0x90>
        imem_rom[ 35] = 32'h010F0F13; // [0x0040008C] addi	x30,x30,16
        imem_rom[ 36] = 32'h00327463; // [0x00400090] bgeu	x4,x3,400098 <_start+0x98>
        imem_rom[ 37] = 32'h020F0F13; // [0x00400094] addi	x30,x30,32
        imem_rom[ 38] = 32'h00800CEF; // [0x00400098] jal	x25,4000a0 <_start+0xa0>
        imem_rom[ 39] = 32'h040F0F13; // [0x0040009C] addi	x30,x30,64
        imem_rom[ 40] = 32'h00000D17; // [0x004000A0] auipc	x26,0x0
        imem_rom[ 41] = 32'h010D0D13; // [0x004000A4] addi	x26,x26,16 # 4000b0 <_start+0xb0>
        imem_rom[ 42] = 32'h000D0DE7; // [0x004000A8] jalr	x27,0(x26)
        imem_rom[ 43] = 32'h080F0F13; // [0x004000AC] addi	x30,x30,128
        imem_rom[ 44] = 32'h48300E13; // [0x004000B0] addi	x28,x0,1155
        imem_rom[ 45] = 32'h01C02023; // [0x004000B4] sw	x28,0(x0) # 0 <_start-0x400000>
        imem_rom[ 46] = 32'h00002E83; // [0x004000B8] lw	x29,0(x0) # 0 <_start-0x400000>
        imem_rom[ 47] = 32'h01DE1463; // [0x004000BC] bne	x28,x29,4000c4 <_start+0xc4>
        imem_rom[ 48] = 32'h00000463; // [0x004000C0] beq	x0,x0,4000c8 <_start+0xc8>
        imem_rom[ 49] = 32'h100F0F13; // [0x004000C4] addi	x30,x30,256
        imem_rom[ 50] = 32'h000F1663; // [0x004000C8] bne	x30,x0,4000d4 <_start+0xd4>
        imem_rom[ 51] = 32'h00001FB7; // [0x004000CC] lui	x31,0x1
        imem_rom[ 52] = 32'h155F8F93; // [0x004000D0] addi	x31,x31,341 # 1155 <_start-0x3feeab>
        imem_rom[ 53] = 32'h0000006F; // [0x004000D4] jal	x0,4000d4 <_start+0xd4>
    end

    // Endereçamento alinhado em palavras de 4 bytes a partir de 0x00400000
    wire [8:0] rom_addr = pc_i[10:2];
    assign instr_o = (pc_i >= 32'h00400000 && pc_i <= 32'h004007FC) ? imem_rom[rom_addr] : 32'h00000013;

    // =========================================================================
    // 2. Interconexão dos 4 Submódulos da Fase 4
    // =========================================================================
    wire [31:0] lsu_mem_wdata;
    wire [3:0]  lsu_byte_enable;
    wire [31:0] lsu_mem_addr;

    wire [31:0] dmem_rdata;
    wire [31:0] dmem_addr;
    wire [31:0] dmem_wdata;
    wire        dmem_we;
    wire        dmem_oe;
    wire [3:0]  dmem_bw;

    wire [31:0] imem_addr;
    wire        imem_oe;
    wire [31:0] decoder_data_o;

    wire        gpio_we;
    wire        gpio_oe;
    wire [31:0] gpio_rdata;

    wire [31:0] imem_data_for_decoder = (lsu_mem_addr >= 32'h00400000 && lsu_mem_addr <= 32'h004007FC) ?
                                        imem_rom[lsu_mem_addr[10:2]] : 32'h00000013;

    // Trava o endereço durante S_MEMORY para sustentar a leitura estável durante S_WRITEBACK
    reg [31:0] effective_addr_reg;
    always @(posedge clk or posedge rst) begin
        if (rst)
            effective_addr_reg <= 32'h0;
        else if (mem_read_i || mem_write_i)
            effective_addr_reg <= alu_addr_i;
    end

    wire [31:0] effective_addr = (mem_read_i || mem_write_i) ? alu_addr_i : effective_addr_reg;

    load_store_unit u_lsu (
        .addr        (effective_addr),
        .store_data  (store_data_i),
        .funct3      (funct3_i),
        .load_result (load_result_o),
        .mem_rdata   (decoder_data_o),
        .byte_enable (lsu_byte_enable),
        .mem_wdata   (lsu_mem_wdata),
        .mem_addr    (lsu_mem_addr)
    );

    memory_decoder u_decoder (
        .address_i      (lsu_mem_addr),
        .data_i         (lsu_mem_wdata),
        .we_i           (mem_write_i),
        .oe_i           (mem_read_i),
        .bw_i           (lsu_byte_enable),
        .data_o         (decoder_data_o),
        .imem_data_i    (imem_data_for_decoder),
        .imem_address_o (imem_addr),
        .imem_oe_o      (imem_oe),
        .dmem_data_i    (dmem_rdata),
        .dmem_address_o (dmem_addr),
        .dmem_data_o    (dmem_wdata),
        .dmem_we_o      (dmem_we),
        .dmem_oe_o      (dmem_oe),
        .dmem_bw_o      (dmem_bw),
        .gpio_data_i    (gpio_rdata),
        .gpio_we_o      (gpio_we),
        .gpio_oe_o      (gpio_oe)
    );

    data_memory #(
        .WORDS(RAM_WORDS)
    ) u_dmem (
        .clk       (clk),
        .address_i (dmem_addr),
        .we_i      (dmem_we),
        .oe_i      (dmem_oe),
        .bw_i      (dmem_bw),
        .wdata_i   (dmem_wdata),
        .rdata_o   (dmem_rdata)
    );

    gpio_controller u_gpio (
        .clk     (clk),
        .rst     (rst),
        .we_i    (gpio_we),
        .oe_i    (gpio_oe),
        .addr_i  (lsu_mem_addr[3:0]),
        .wdata_i (store_data_i),
        .rdata_o (gpio_rdata),
        .pins_i  (pins_i),
        .pins_o  (pins_o),
        .pins_oe (pins_oe)
    );

endmodule



//  ---------- INLCUDED BLOCK: internal_execution_mux  ---------- 
module internal_execution_mux (
    input  wire [31:0] alu_result,
    input  wire [31:0] xicrc_result,
    input  wire [31:0] zmmul_result,
    input  wire [6:0]  opcode,
    input  wire [6:0]  funct7,
    output reg  [31:0] result
);

    always @(*) begin
        // Extensões Zmmul e Xicrc (Tipo R: opcode 7'b0110011)
        if (opcode == 7'b0110011 && funct7 == 7'b0000001) begin
            result = zmmul_result; // Multiplicador
        end else if (opcode == 7'b0110011 && funct7 == 7'b1000000) begin
            result = xicrc_result; // CRC-16
        end else begin
            result = alu_result;   // ULA RV32I padrão
        end
    end

endmodule



// ---------- INCLUDED IP: RVBL2_ALU ---------- 


// Automatically generated by ChipInventor Cloud EDA Tool - 3.15
// Careful: this file (hdl.v) will be automatically replaced
// when you ask tool to generate top Verilog code by clicking
// at BLOCKS button.

module RVBL2_ALU (
    input wire [31:0] a,
    input wire [31:0] b,
    input wire [3:0] opcode,
    output wire [31:0] result,
    output wire zero,
    output wire negative);
    
    //Instances of Modules
    alu32 blk4542_6 (
        .a (a[31:0]),
        .b (b[31:0]),
        .opcode (opcode[3:0]),
        .result (result[31:0]),
        .zero (zero),
        .negative (negative));
endmodule


// ---------- INCLUDED IP: RVBL2_IMMEDIATE_GEN ---------- 

// Automatically generated by ChipInventor Cloud EDA Tool - 3.15
// Careful: this file (hdl.v) will be automatically replaced
// when you ask tool to generate top Verilog code by clicking
// at BLOCKS button.

module RVBL2_IMMEDIATE_GEN (
    input wire [31:0] i_instruction,
    output wire [31:0] o_immediate);

    //Instances of Modules
    immediate_gen blk4543_18 (
        .i_instruction (i_instruction[31:0]),
        .o_immediate (o_immediate[31:0]));
endmodule


// ---------- INCLUDED IP: RVBL2_BRANCH_COMPARATOR ---------- 


// Automatically generated by ChipInventor Cloud EDA Tool - 3.15
// Careful: this file (hdl.v) will be automatically replaced
// when you ask tool to generate top Verilog code by clicking
// at BLOCKS button.

module RVBL2_BRANCH_COMPARATOR (
    input wire [31:0] rs1,
    input wire [31:0] rs2,
    input wire [2:0] funct,
    output wire branch_taken);

    //Instances of Modules
    branch_comparator blk4840_19 (
        .rs1 (rs1[31:0]),
        .rs2 (rs2[31:0]),
        .funct3 (funct[2:0]),
        .branch_taken (branch_taken));
endmodule


// ---------- INCLUDED IP: RVBL2_REGISTER_FILE ---------- 


// Automatically generated by ChipInventor Cloud EDA Tool - 3.15
// Careful: this file (hdl.v) will be automatically replaced
// when you ask tool to generate top Verilog code by clicking
// at BLOCKS button.

module RVBL2_REGISTER_FILE (
    output wire [31:0] rd1,
    output wire [31:0] rd2,
    input wire we,
    input wire rst,
    input wire [4:0] ra1,
    input wire [4:0] ra2,
    input wire [4:0] wa,
    input wire [31:0] wd,
    input wire clk);

    //Instances of Modules
    register_file blk4841_35 (
        .rd1 (rd1[31:0]),
        .rd2 (rd2[31:0]),
        .we (we),
        .rst (rst),
        .ra1 (ra1[4:0]),
        .ra2 (ra2[4:0]),
        .wa (wa[4:0]),
        .wd (wd[31:0]),
        .clk (clk));
endmodule

// ---------- INCLUDED IP: RVBL2_CONTROL_UNIT ---------- 


// Automatically generated by ChipInventor Cloud EDA Tool - 3.15
// Careful: this file (hdl.v) will be automatically replaced
// when you ask tool to generate top Verilog code by clicking
// at BLOCKS button.

module RVBL2_CONTROL_UNIT (
    input wire clk,
    input wire rst,
    input wire [6:0] opcode,
    input wire [2:0] funct3,
    input wire [6:0] funct7,
    input wire branch_taken,
    output wire pc_we,
    output wire pc_src,
    output wire ir_we,
    output wire reg_we,
    output wire mem_read,
    output wire mem_write,
    output wire alu_src_a,
    output wire [1:0] alu_src_b,
    output wire [3:0] alu_op,
    output wire [2:0] wb_sel,
    output wire [2:0] state_o);

    //Instances of Modules
    control_unit blk4842_54 (
        .clk (clk),
        .rst (rst),
        .opcode (opcode[6:0]),
        .funct3 (funct3[2:0]),
        .funct7 (funct7[6:0]),
        .branch_taken (branch_taken),
        .pc_we (pc_we),
        .pc_src (pc_src),
        .ir_we (ir_we),
        .reg_we (reg_we),
        .mem_read (mem_read),
        .mem_write (mem_write),
        .alu_src_a (alu_src_a),
        .alu_src_b (alu_src_b[1:0]),
        .alu_op (alu_op[3:0]),
        .wb_sel (wb_sel[2:0]),
        .state_o (state_o[2:0]));
endmodule




// ---------- INCLUDED IP: RVLBL2_EXECUTION_UNIT ---------- 


// Automatically generated by ChipInventor Cloud EDA Tool - 3.15
// Careful: this file (hdl.v) will be automatically replaced
// when you ask tool to generate top Verilog code by clicking
// at BLOCKS button.

module RVLBL2_EXECUTION_UNIT (
    input wire [31:0] a,
    output wire [31:0] result,
    input wire [31:0] b,
    input wire [3:0] alu_op,
    input wire [6:0] opcode,
    input wire [6:0] funct7,
    output wire zero,
    output wire negative,
    input wire [2:0] funct3);

    //Internal Wires
    wire [31:0] w_1;
    wire [31:0] w_2;
    wire [31:0] w_3;

    //Instances of Modules
    RVBL2_ALU blkProj15522_39 (
        .a (a[31:0]),
        .b (b[31:0]),
        .opcode (alu_op[3:0]),
        .zero (zero),
        .negative (negative),
        .result (w_1));

    internal_execution_mux blk4871_52 (
        .result (result[31:0]),
        .opcode (opcode[6:0]),
        .funct7 (funct7[6:0]),
        .alu_result (w_1),
        .xicrc_result (w_2),
        .zmmul_result (w_3));

    crc_xicrc blk4863_53 (
        .a (a[31:0]),
        .b (b[31:0]),
        .crc_op (funct3[2:0]),
        .result (w_2));

    multiplier_zmmul blk4868_54 (
        .a (a[31:0]),
        .b (b[31:0]),
        .mul_op (funct3[2:0]),
        .result (w_3));
endmodule


// Automatically generated by ChipInventor Cloud EDA Tool - 3.15
// Careful: this file (hdl.v) will be automatically replaced
// when you ask tool to generate top Verilog code by clicking
// at BLOCKS button.

module top (
    input wire clk_i,
    input wire rst_i,
    input wire rx_i,
    output wire tx_o,
    inout wire [7:0] pins_io);

    //Internal Wires
    wire [31:0] w_1;
    wire [31:0] w_2;
    wire [31:0] w_4;
    wire [31:0] w_5;
    wire [2:0] w_6;
    wire w_7;
    wire w_8;
    wire [4:0] w_9;
    wire [4:0] w_10;
    wire [4:0] w_11;
    wire [31:0] w_12;
    wire [6:0] w_17;
    wire [6:0] w_19;
    wire w_20;
    wire w_21;
    wire w_22;
    wire w_23;
    wire w_24;
    wire w_25;
    wire [1:0] w_26;
    wire [3:0] w_27;
    wire [2:0] w_28;
    wire [2:0] w_29;
    wire [31:0] w_30;
    wire [31:0] w_31;
    wire [31:0] w_32;
    wire [31:0] w_34;
    wire [31:0] w_35;
    wire [31:0] w_36;
    wire [31:0] w_38;
    wire [31:0] w_43;

    //Interface Assigns
	assign tx_o = rx_i;

	wire [7:0] memsys_pins_i;
	wire [7:0] memsys_pins_o;
	wire [7:0] memsys_pins_oe;

	genvar p;
	generate
		for (p = 0; p < 8; p = p + 1) begin : gen_gpio_pads
			assign pins_io[p] = memsys_pins_oe[p] ? memsys_pins_o[p] : 1'bz;
			assign memsys_pins_i[p] = (pins_io[p] === 1'bz) ? 1'b0 : pins_io[p];
		end
	endgenerate

    //Instances of Modules
    RVBL2_IMMEDIATE_GEN blkProj15523_9 (
        .i_instruction (w_1),
        .o_immediate (w_2));

    RVBL2_BRANCH_COMPARATOR blkProj15846_10 (
        .rs1 (w_4),
        .rs2 (w_5),
        .funct (w_6),
        .branch_taken (w_7));

    RVBL2_REGISTER_FILE blkProj15847_11 (
        .clk (clk_i),
        .rst (rst_i),
        .rd1 (w_4),
        .rd2 (w_5),
        .we (w_8),
        .ra1 (w_9),
        .ra2 (w_10),
        .wa (w_11),
        .wd (w_12));

    RVBL2_CONTROL_UNIT blkProj15849_12 (
        .clk (clk_i),
        .rst (rst_i),
        .branch_taken (w_7),
        .reg_we (w_8),
        .opcode (w_17),
        .funct3 (w_6),
        .funct7 (w_19),
        .pc_we (w_20),
        .pc_src (w_21),
        .ir_we (w_22),
        .mem_read (w_23),
        .mem_write (w_24),
        .alu_src_a (w_25),
        .alu_src_b (w_26),
        .alu_op (w_27),
        .wb_sel (w_28),
        .state_o (w_29));

    MUX2_32 blk1779_32 (
        .B (w_2),
        .A (w_5),
        .S (w_26),
        .Z (w_30));

    rvbl2_memory_subsystem blk4870_33 (
        .clk (clk_i),
        .rst (rst_i),
        .store_data_i (w_5),
        .mem_read_i (w_23),
        .mem_write_i (w_24),
        .state_i (w_29),
        .pc_i (w_31),
        .alu_addr_i (w_32),
        .funct3_i (w_6),
        .instr_o (w_34),
        .load_result_o (w_35),
        .pins_i (memsys_pins_i),
        .pins_o (memsys_pins_o),
        .pins_oe (memsys_pins_oe));

    rvbl2_datapath_registers blk4869_34 (
        .clk (clk_i),
        .rst (rst_i),
        .instr_o (w_1),
        .imm_i (w_2),
        .funct3_o (w_6),
        .rs1_o (w_9),
        .rs2_o (w_10),
        .rd_o (w_11),
        .rs1_data_i (w_4),
        .opcode_o (w_17),
        .funct7_o (w_19),
        .pc_we (w_20),
        .pc_src (w_21),
        .ir_we (w_22),
        .pc_o (w_31),
        .alu_out_o (w_32),
        .instr_i (w_34),
        .alu_result_i (w_36),
        .pc_plus_4_o (w_38));

    MUX2_32 blk1779_36 (
        .A (w_4),
        .S (w_25),
        .B (w_31),
        .Z (w_43));

    MUX4_32 blk1778_39 (
        .D (32'b0),
        .Z (w_12),
        .S (w_28),
        .B (w_35),
        .C (w_38),
        .A (w_32));

    RVLBL2_EXECUTION_UNIT blkProj15979_41 (
        .alu_op (w_27),
        .b (w_30),
        .result (w_36),
        .opcode (w_17),
        .funct3 (w_6),
        .funct7 (w_19),
        .a (w_43));
endmodule