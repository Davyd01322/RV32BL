`timescale 1ns/1ps

// =============================================================================
// ChampionCHIP eXperience - Fase 4
// Equipe: 1155_do_Ceará
// Módulo: Memória de Dados (DMEM / SRAM)
// Arquivo: rtl/data_memory.v
//
// Função:
//   Armazena variáveis, pilha e dados dinâmicos do programa.
//   Escrita síncrona na subida do clock com seleção independente de bytes (bw_i).
//   Leitura combinacional para writeback seguro no multi-ciclo.
//   Implementação sintetizável e limpa para Sky130 PDK (OpenLane).
// =============================================================================

module data_memory #(
    parameter WORDS = 256               // Capacidade padrão: 256 palavras (1 KB)
) (
    input  wire        clk,             // Clock para escrita síncrona
    input  wire [31:0] address_i,       // Endereço vindo do memory_decoder
    input  wire        we_i,            // Write Enable vindo do memory_decoder
    input  wire        oe_i,            // Output/Read Enable vindo do memory_decoder
    input  wire [3:0]  bw_i,            // Byte Enable (4 bits) vindo da LSU via decoder
    input  wire [31:0] wdata_i,         // Dado alinhado vindo da LSU via decoder
    output reg  [31:0] rdata_o          // Palavra lida devolvida ao decoder
);

    // Array de memória RAM
    reg [31:0] ram [0:WORDS-1];
    integer i;

    initial begin
        for (i = 0; i < WORDS; i = i + 1) begin
            ram[i] = 32'h00000000;
        end
    end

    // Endereçamento em palavras de 32 bits (bits [9:2] para 256 palavras)
    wire [7:0] word_addr = address_i[9:2];

    // =========================================================================
    // 1. ESCRITA SÍNCRONA COM MÁSCARA DE BYTES (SB, SH, SW)
    // =========================================================================
    always @(posedge clk) begin
        if (we_i) begin
            if (bw_i[0]) ram[word_addr][ 7: 0] <= wdata_i[ 7: 0];
            if (bw_i[1]) ram[word_addr][15: 8] <= wdata_i[15: 8];
            if (bw_i[2]) ram[word_addr][23:16] <= wdata_i[23:16];
            if (bw_i[3]) ram[word_addr][31:24] <= wdata_i[31:24];
        end
    end

    // =========================================================================
    // 2. LEITURA COMBINACIONAL (LB, LBU, LH, LHU, LW)
    // Fornece o dado continuamente enquanto o endereço estiver estável
    // =========================================================================
    always @(*) begin
        rdata_o = ram[word_addr];
    end

endmodule
