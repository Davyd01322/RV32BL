`timescale 1ns/1ps

// =============================================================================
// ChampionCHIP eXperience - Fase 4
// Equipe: 1155_do_Ceará
// Módulo: Decodificador de Endereços com MMIO (Memory Decoder)
// Arquivo: rtl/memory_decoder.v
//
// Função:
//   Mapeia o espaço de endereçamento global de 32 bits para:
//   1. IMEM (ROM): 0x00400000 a 0x007FFFFF (Instruções e Constantes)
//   2. DMEM (RAM): 0x10010000 a 0x10011FFF (Dados/Pilha) e Scratchpad (0x0)
//   3. MMIO GPIO : 0x10012000+, 0x10020000+, 0x20000000+ (Pinos de I/O)
//   Roteia os sinais de controle (we, oe, bw) e multiplexa o dado lido (data_o).
// =============================================================================

module memory_decoder (
    // Interface com o Núcleo (Core / LSU)
    input  wire [31:0] address_i,       // Endereço vindo do PC ou da LSU
    input  wire [31:0] data_i,          // Dado formatado para gravação (mem_wdata)
    input  wire        we_i,            // Write Enable vindo da Control Unit
    input  wire        oe_i,            // Output/Read Enable vindo da Control Unit
    input  wire [3:0]  bw_i,            // Byte Enable vindo da LSU
    output reg  [31:0] data_o,          // Dado selecionado devolvido ao Núcleo

    // Interface com a Memória de Instruções (IMEM: ROM)
    input  wire [31:0] imem_data_i,     // Palavra lida da IMEM
    output wire [31:0] imem_address_o,  // Endereço roteado para a IMEM
    output reg         imem_oe_o,       // Read Enable da IMEM

    // Interface com a Memória de Dados (DMEM: RAM)
    input  wire [31:0] dmem_data_i,     // Palavra lida da DMEM
    output wire [31:0] dmem_address_o,  // Endereço roteado para a DMEM
    output wire [31:0] dmem_data_o,     // Dado a ser gravado na DMEM
    output reg         dmem_we_o,       // Write Enable da DMEM
    output reg         dmem_oe_o,       // Read Enable da DMEM
    output wire [3:0]  dmem_bw_o,       // Byte Enable repassado à DMEM

    // Interface com o Periférico MMIO (Pinos de Entrada e Saída - GPIO)
    input  wire [31:0] gpio_data_i,     // Dado lido dos pinos / registradores GPIO
    output reg         gpio_we_o,       // Write Enable para os registradores GPIO
    output reg         gpio_oe_o        // Read Enable para leitura dos pinos GPIO
);

    // Passagem direta dos barramentos de endereço e dados
    assign imem_address_o = address_i;
    assign dmem_address_o = address_i;
    assign dmem_data_o    = data_i;
    assign dmem_bw_o      = bw_i;

    // Decodificação combinacional com suporte a MMIO GPIO
    always @(*) begin
        // Valores default para evitar geração de latches
        imem_oe_o = 1'b0;
        dmem_we_o = 1'b0;
        dmem_oe_o = 1'b0;
        gpio_we_o = 1'b0;
        gpio_oe_o = 1'b0;
        data_o    = 32'h00000000;

        if (address_i >= 32'h0040_0000 && address_i <= 32'h007F_FFFF) begin
            // -----------------------------------------------------------------
            // Faixa 1: IMEM (ROM de Instruções e Constantes)
            // -----------------------------------------------------------------
            imem_oe_o = oe_i;
            data_o    = imem_data_i;

        end else if ((address_i >= 32'h1001_2000 && address_i <= 32'h1001_2FFF) ||
                     (address_i[31:16] == 16'h1002) || 
                     (address_i[31:16] == 16'h2000)) begin
            // -----------------------------------------------------------------
            // Faixa 2: MMIO GPIO (Pinos de Entrada e Saída)
            // Endereço Base: 0x10012000 (oficial), 0x10020000 ou 0x20000000
            // -----------------------------------------------------------------
            gpio_we_o = we_i;
            gpio_oe_o = oe_i;
            data_o    = gpio_data_i;

        end else if ((address_i >= 32'h1001_0000 && address_i <= 32'h1001_1FFF) || 
                     (address_i < 32'h0040_0000)) begin
            // -----------------------------------------------------------------
            // Faixa 3: DMEM (RAM de Dados - Oficial 0x10010000 e Base 0x0)
            // -----------------------------------------------------------------
            dmem_we_o = we_i;
            dmem_oe_o = oe_i;
            data_o    = dmem_data_i;
        end
    end

endmodule
