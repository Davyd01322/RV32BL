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