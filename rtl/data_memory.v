`timescale 1ns/1ps

// =============================================================================
// CONTRATO DE INTERFACE: Memória de Dados - DMEM / SRAM (Fase 4)
// Responsável: David
// =============================================================================
module data_memory #(
    parameter WORDS = 256               // Ex: 256 palavras = 1KB (ou 2048 para 8KB)
) (
    input  wire        clk,             // Clock para escrita síncrona
    input  wire [31:0] address_i,       // Endereço vindo do memory_decoder
    input  wire        we_i,            // Write Enable vindo do memory_decoder (dmem_we_o)
    input  wire        oe_i,            // Output Enable vindo do memory_decoder (dmem_oe_o)
    input  wire [3:0]  bw_i,            // Byte Enable (4 bits) vindo do memory_decoder
    input  wire [31:0] wdata_i,         // Dado alinhado vindo da LSU (mem_wdata)
    output reg  [31:0] rdata_o          // Palavra de 32 bits lida enviada ao memory_decoder
);

    // -------------------------------------------------------------------------
    // Notas de implementação:
    // - Escrita síncrona na subida do clock (posedge clk) controlada por we_i e bw_i:
    //     if (we_i) begin
    //         if (bw_i[0]) ram[word_addr][7:0]   <= wdata_i[7:0];
    //         if (bw_i[1]) ram[word_addr][15:8]  <= wdata_i[15:8];
    //         if (bw_i[2]) ram[word_addr][23:16] <= wdata_i[23:16];
    //         if (bw_i[3]) ram[word_addr][31:24] <= wdata_i[31:24];
    //     end
    // - Leitura controlada por oe_i.
    // -------------------------------------------------------------------------

    always @(*) begin
        rdata_o = 32'h00000000; // STUB temporário
    end

endmodule