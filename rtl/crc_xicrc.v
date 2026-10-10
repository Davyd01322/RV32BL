`timescale 1ns/1ps

// =============================================================================
// CONTRATO DE INTERFACE: Unidade CRC-16 Customizada Xicrc (Fase 3)
// Responsável: David
// Natureza: Puramente Combinacional (sem clock, latência zero no EXECUTE)
// =============================================================================
module crc_xicrc (
    input  wire [31:0] a,       // Dado de entrada vindo de rs1 (rd1)
    input  wire [31:0] b,       // Valor inicial/acumulado do CRC vindo de rs2 (rd2[15:0])
    input  wire [1:0]  crc_op,  // Conectado a funct3[1:0] da instrução (IR[13:12])
    output reg  [31:0] result   // Saída: {16'h0000, crc_calculado[15:0]}
);

    // -------------------------------------------------------------------------
    // Especificação (Tabela 8 e Tabela 11 do Block Guide):
    // Opcode = 7'b0110011 | funct7 = 7'b1000000
    // Polinômio CRC-16-CCITT: 0x1021 (x^16 + x^12 + x^5 + 1)
    // Semente inicial do cálculo: b[15:0] (vindo de rs2)
    //
    // crc_op (funct3[1:0]):
    //   2'b00 (CRCB) : Processa 1 byte  -> a[7:0]
    //   2'b01 (CRCH) : Processa 2 bytes -> a[7:0] seguido de a[15:8]
    //   2'b10 (CRCW) : Processa 4 bytes -> a[7:0], a[15:8], a[23:16], a[31:24]
    //   default      : result = 32'h0
    //
    // Os 16 bits superiores de 'result' devem ser sempre zero: {16'h0, crc16}.
    // -------------------------------------------------------------------------

    always @(*) begin
        result = 32'h00000000; // STUB temporário: substituir pela lógica CRC-16
    end

endmodule