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

    reg [15:0] crc_byte0, crc_byte1, crc_byte2, crc_byte3;

    always @(*) begin
        // Ordem Little-Endian conforme especificação RISC-V:
        // a[7:0] -> a[15:8] -> a[23:16] -> a[31:24]
        crc_byte0 = step_byte(b[15:0],   a[7:0]);
        crc_byte1 = step_byte(crc_byte0, a[15:8]);
        crc_byte2 = step_byte(crc_byte1, a[23:16]);
        crc_byte3 = step_byte(crc_byte2, a[31:24]);

        case (crc_op[1:0])
            2'b00:   result = {16'h0000, crc_byte0}; // CRCB (1 byte)
            2'b01:   result = {16'h0000, crc_byte1}; // CRCH (2 bytes)
            2'b10:   result = {16'h0000, crc_byte3}; // CRCW (4 bytes)
            default: result = 32'h00000000;
        endcase
    end

endmodule

// Wrapper de compatibilidade com a interface utilizada nos testes do Davyd
module xicrc (
    output wire [31:0] rd,
    input  wire [6:0]  op,
    input  wire [2:0]  funct3,
    input  wire [6:0]  funct7,
    input  wire [31:0] rs1,
    input  wire [31:0] rs2
);
    crc_xicrc u_crc_xicrc (
        .a(rs1),
        .b(rs2),
        .crc_op(funct3),
        .result(rd)
    );
endmodule