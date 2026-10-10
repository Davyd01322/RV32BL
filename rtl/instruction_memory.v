`timescale 1ns/1ps

// =============================================================================
// CONTRATO DE INTERFACE: Memória de Instruções - IMEM / ROM (Fase 4)
// Responsável: David
// =============================================================================
module instruction_memory #(
    parameter WORDS = 256,              // Quantidade de palavras de 32 bits (parametrizável)
    parameter INIT_FILE = ""            // Opcional: caminho do arquivo .hex para $readmemh
) (
    input  wire [31:0] address_i,       // Endereço vindo do memory_decoder
    input  wire        oe_i,            // Output Enable vindo do memory_decoder
    output reg  [31:0] data_o           // Instrução de 32 bits lida
);

    // -------------------------------------------------------------------------
    // Notas de implementação:
    // - Indexação por palavra: usar address_i[9:2] (ou $clog2(WORDS)+1 : 2) 
    //   descartando os 2 bits inferiores (alinhamento de 4 bytes).
    // - Se oe_i == 1'b1, data_o recebe mem[word_addr], senão 32'h00000000.
    // -------------------------------------------------------------------------

    always @(*) begin
        data_o = 32'h00000013; // STUB: Retorna NOP (addi x0, x0, 0) por padrão
    end

endmodule