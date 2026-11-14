`timescale 1ns/1ps

// =============================================================================
// ChampionCHIP eXperience - Fase 4
// Equipe: 1155_do_Ceará
// Módulo: Subsistema Integrado de Memória e MMIO (rvbl2_memory_subsystem)
// Arquivo: rtl/rvbl2_memory_subsystem.v
//
// Função:
//   Top-level do subsistema de memória que integra os 5 blocos da Fase 4:
//   1. load_store_unit u_lsu
//   2. memory_decoder u_decoder
//   3. instruction_memory u_imem
//   4. data_memory u_dmem
//   5. gpio_controller u_gpio (MMIO para os pinos de entrada e saída)
//
// Compatível com o esquemático do ChipInventor e fluxo OpenLane.
// =============================================================================

module rvbl2_memory_subsystem #(
    parameter ROM_WORDS = 512,          // Capacidade da ROM em palavras de 32 bits (2048 bytes)
    parameter RAM_WORDS = 256           // Capacidade da RAM em palavras de 32 bits (1024 bytes)
) (
    input  wire        clk,
    input  wire        rst,

    // Interface com o Datapath e FSM
    input  wire [31:0] pc_i,            // Endereço de busca (vem do PC)
    input  wire [31:0] alu_addr_i,      // Endereço de dados (vem da saída da ALU)
    input  wire [31:0] store_data_i,    // Dado de escrita de rs2 (vem do Register File)
    input  wire [2:0]  funct3_i,        // Define tipo/tamanho (IR[14:12])
    input  wire        mem_read_i,      // Sinal de leitura da FSM
    input  wire        mem_write_i,     // Sinal de escrita da FSM
    input  wire [2:0]  state_i,         // Estado atual da FSM (state_o)

    // Saídas limpas para o Datapath
    output wire [31:0] instr_o,         // Instrução buscada para alimentar o registrador IR
    output wire [31:0] load_result_o,   // Dado lido para o MUX de Writeback (rd)

    // =========================================================================
    // Interface dos Pinos Externos Mapeados em Memória (MMIO GPIO)
    // Trinca limpa conectada ao bloco Inout Pin do ChipInventor no Datapath
    // =========================================================================
    input  wire [7:0]  pins_i,          // Pinos de entrada externa (recebe do Inout Pin)
    output wire [7:0]  pins_o,          // Pinos de saída externa (conecta no D do Inout Pin)
    output wire [7:0]  pins_oe          // Habilitação de saída (conecta no C do Inout Pin)
);

    // =========================================================================
    // Sinais Internos de Interconexão entre os 5 Blocos
    // =========================================================================
    wire [31:0] lsu_mem_wdata;
    wire [3:0]  lsu_byte_enable;
    wire [31:0] lsu_mem_addr;

    wire [31:0] dmem_rdata;
    wire [31:0] dmem_addr;
    wire [31:0] dmem_wdata;
    wire        dmem_we;
    wire        dmem_oe;
    wire [3:0]  dmem_bw;

    wire [31:0] imem_addr;
    wire        imem_oe;
    wire [31:0] decoder_data_o;

    wire        gpio_we;
    wire        gpio_oe;
    wire [31:0] gpio_rdata;

    // Trava o endereço durante S_MEMORY para sustentar a leitura estável durante S_WRITEBACK
    reg [31:0] effective_addr_reg;
    always @(posedge clk or posedge rst) begin
        if (rst)
            effective_addr_reg <= 32'h0;
        else if (mem_read_i || mem_write_i)
            effective_addr_reg <= alu_addr_i;
    end

    wire [31:0] effective_addr = (mem_read_i || mem_write_i) ? alu_addr_i : effective_addr_reg;

    // =========================================================================
    // 1. UNIDADE DE LOAD/STORE (LSU)
    // =========================================================================
    load_store_unit u_lsu (
        .addr        (effective_addr),
        .store_data  (store_data_i),
        .funct3      (funct3_i),
        .load_result (load_result_o),
        .mem_rdata   (decoder_data_o),  // Recebe dado selecionado do decoder (RAM, ROM ou GPIO)
        .byte_enable (lsu_byte_enable),
        .mem_wdata   (lsu_mem_wdata),
        .mem_addr    (lsu_mem_addr)
    );

    // =========================================================================
    // 2. DECODIFICADOR DE ENDEREÇOS (MEMORY DECODER COM MMIO)
    // =========================================================================
    memory_decoder u_decoder (
        .address_i      (lsu_mem_addr),
        .data_i         (lsu_mem_wdata),
        .we_i           (mem_write_i),
        .oe_i           (mem_read_i),
        .bw_i           (lsu_byte_enable),
        .data_o         (decoder_data_o),
        .imem_data_i    (instr_o),
        .imem_address_o (imem_addr),
        .imem_oe_o      (imem_oe),
        .dmem_data_i    (dmem_rdata),
        .dmem_address_o (dmem_addr),
        .dmem_data_o    (dmem_wdata),
        .dmem_we_o      (dmem_we),
        .dmem_oe_o      (dmem_oe),
        .dmem_bw_o      (dmem_bw),
        .gpio_data_i    (gpio_rdata),
        .gpio_we_o      (gpio_we),
        .gpio_oe_o      (gpio_oe)
    );

    // =========================================================================
    // 3. MEMÓRIA DE INSTRUÇÕES (IMEM / ROM)
    // =========================================================================
    // Multiplexador de endereço da ROM: permite tanto busca de instrução (Fetch)
    // quanto leitura de constantes da ROM via LW/LH/LB (conforme Seção 4.2 do Block Guide)
    wire [31:0] imem_fetch_or_const_addr = (mem_read_i && (lsu_mem_addr >= 32'h0040_0000 && lsu_mem_addr <= 32'h007F_FFFF)) ? lsu_mem_addr : pc_i;

    instruction_memory #(
        .WORDS(ROM_WORDS)
    ) u_imem (
        .clk_i     (clk),
        .oe_i      (1'b1),
        .address_i (imem_fetch_or_const_addr),
        .data_o    (instr_o)
    );

    // =========================================================================
    // 4. MEMÓRIA DE DADOS (DMEM / SRAM)
    // =========================================================================
    data_memory #(
        .WORDS(RAM_WORDS)
    ) u_dmem (
        .clk       (clk),
        .address_i (dmem_addr),
        .we_i      (dmem_we),
        .oe_i      (dmem_oe),
        .bw_i      (dmem_bw),
        .wdata_i   (dmem_wdata),
        .rdata_o   (dmem_rdata)
    );

    // =========================================================================
    // 5. CONTROLADOR MMIO DOS PINOS DE ENTRADA E SAÍDA (GPIO)
    // =========================================================================
    gpio_controller u_gpio (
        .clk     (clk),
        .rst     (rst),
        .we_i    (gpio_we),
        .oe_i    (gpio_oe),
        .addr_i  (lsu_mem_addr[3:0]),
        .wdata_i (store_data_i),
        .rdata_o (gpio_rdata),
        .pins_i  (pins_i),
        .pins_o  (pins_o),
        .pins_oe (pins_oe)
    );

endmodule
