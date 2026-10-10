`timescale 1ns/1ps

// =============================================================================
// CONTRATO DE INTERFACE: Load/Store Unit - LSU (Fase 4)
// Natureza: Puramente Combinacional (alinhamento de bytes e sign-extension)
// =============================================================================
module load_store_unit (
    // Interface com o Núcleo (Datapath / Control Unit)
    input  wire [31:0] addr,            // Endereço efetivo calculado pela ULA (rs1 + imm)
    input  wire [31:0] store_data,      // Dado bruto de rs2 (rd2) para escrita (Store)
    input  wire [2:0]  funct3,          // IR[14:12]: define tipo (byte/half/word e signed/unsigned)
    output reg  [31:0] load_result,     // Dado formatado/estendido pronto para gravar em rd (Load)

    // Interface com o Barramento de Memória / Memory Decoder
    input  wire [31:0] mem_rdata,       // Palavra de 32 bits bruta lida da memória (data_o do decoder)
    output reg  [3:0]  byte_enable,     // Máscara de escrita de 4 bits (bw_i do decoder)
    output reg  [31:0] mem_wdata        // Dado de 32 bits alinhado para escrita na DMEM
);

    // -------------------------------------------------------------------------
    // Codificação padrão RISC-V do funct3 para Load e Store:
    //   3'b000 : LB / SB  (Byte - 8 bits, com extensão de sinal no Load)
    //   3'b001 : LH / SH  (Halfword - 16 bits, com extensão de sinal no Load)
    //   3'b010 : LW / SW  (Word - 32 bits)
    //   3'b100 : LBU      (Byte sem sinal - zero extension)
    //   3'b101 : LHU      (Halfword sem sinal - zero extension)
    //
    // Usa addr[1:0] (offset) para:
    //   1. Gerar byte_enable (4'b0001, 4'b0010, 4'b0100, 4'b1000, 4'b0011, 4'b1100, 4'b1111)
    //   2. Deslocar store_data para a posição correta em mem_wdata
    //   3. Selecionar o byte/halfword correto de mem_rdata e aplicar sign/zero extension
    // -------------------------------------------------------------------------

    always @(*) begin
        byte_enable = 4'b0000;
        mem_wdata   = 32'h00000000;
        load_result = 32'h00000000;
    end

endmodule