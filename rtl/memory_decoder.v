`timescale 1ns/1ps

// =============================================================================
// CONTRATO DE INTERFACE: Decodificador de Endereços MMIO (Fase 4 - Fig. 4 Block Guide)
// Natureza: Puramente Combinacional (roteamento entre Core, IMEM e DMEM)
// =============================================================================
module memory_decoder (
    // Lado do Núcleo RISC-V (Core / Mux de Endereço PC vs LSU)
    input  wire [31:0] address_i,       // No estado FETCH = PC; No estado MEMORY = ALU_Result (LSU)
    input  wire        we_i,            // Write Enable vindo da Control Unit (mem_write)
    input  wire        oe_i,            // Output/Read Enable vindo da Control Unit (mem_read)
    input  wire [3:0]  bw_i,            // Byte Enable vindo da LSU (byte_enable)
    output reg  [31:0] data_o,          // Dado lido roteado de volta para o Core (IR ou LSU)

    // Interface com a Memória de Instruções (IMEM: 0x00400000 - 0x004FFFFF)
    input  wire [31:0] imem_data_i,     // Palavra lida da IMEM
    output wire [31:0] imem_address_o,  // Endereço local enviado à IMEM
    output reg         imem_oe_o,       // Read Enable da IMEM

    // Interface com a Memória de Dados (DMEM: 0x10010000 - 0x10011FFF)
    input  wire [31:0] dmem_data_i,     // Palavra lida da DMEM
    output wire [31:0] dmem_address_o,  // Endereço local enviado à DMEM
    output reg         dmem_we_o,       // Write Enable da DMEM
    output reg         dmem_oe_o,       // Read Enable da DMEM
    output wire [3:0]  dmem_bw_o        // Byte Enable repassado à DMEM
);

    // -------------------------------------------------------------------------
    // Mapa de Memória Oficial:
    //   IMEM: 0x00400000 a 0x004FFFFF (4 MB)
    //   DMEM: 0x10010000 a 0x10011FFF (8 KB)
    //
    // Funcionamento (Figura 4 do Block Guide):
    //   - Verifica em qual faixa 'address_i' está.
    //   - Ativa imem_oe_o ou dmem_oe_o / dmem_we_o conforme o endereço.
    //   - O MUX de saída seleciona 'imem_data_i' ou 'dmem_data_i' para 'data_o'.
    // -------------------------------------------------------------------------

    assign imem_address_o = address_i;
    assign dmem_address_o = address_i;
    assign dmem_bw_o      = bw_i;

    always @(*) begin
        imem_oe_o = 1'b0;
        dmem_we_o = 1'b0;
        dmem_oe_o = 1'b0;
        data_o    = 32'h00000000;
    end

endmodule