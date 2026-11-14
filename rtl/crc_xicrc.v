`timescale 1ns/1ps

// =============================================================================
// CONTRATO DE INTERFACE: Unidade CRC-16 Customizada Xicrc (Fase 3 & Oficial CCX)
// Natureza: Puramente Combinacional (sem clock, latencia zero no EXECUTE)
// Polinomio CRC-16-CCITT: 0x1021 (x^16 + x^12 + x^5 + 1)
// Semente inicial: b[15:0] (vindo de rs2)
// Dado de entrada: a[31:0] (vindo de rs1)
// =============================================================================

module crc_xicrc (
    input  wire [31:0] a,       // Dado de entrada vindo de rs1
    input  wire [31:0] b,       // Valor inicial/acumulado do CRC vindo de rs2 (b[15:0])
    input  wire [2:0]  crc_op,  // Conectado a funct3 da instrucao
    output reg  [31:0] result   // Saida: {16'h0000, crc_calculado[15:0]}
);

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
        // Ordem de fluxo de bytes do firmware oficial da competicao (CPA Wernher von Braun):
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
