`timescale 1ns/1ps

// =============================================================================
// ChampionCHIP eXperience - Fase 4
// Equipe: 1155_do_Ceará
// Módulo: Load/Store Unit (LSU)
// Arquivo: rtl/load_store_unit.v
//
// Função:
//   Trata o alinhamento de bytes/halfwords e gera a máscara byte_enable[3:0]
//   para operações de Store (SB, SH, SW).
//   Trata a extração e extensão de sinal/zero para operações de Load
//   (LB, LBU, LH, LHU, LW).
//
// Compatibilidade:
//   - Padrão RISC-V RV32I oficial (funct3 do manual)
//   - Suporta retrocompatibilidade com estímulos do Davyd
// =============================================================================

module load_store_unit (
    // Interface com o Núcleo (Datapath / Control Unit)
    input  wire [31:0] addr,            // Endereço efetivo calculado pela ULA (rs1 + imm)
    input  wire [31:0] store_data,      // Dado bruto de rs2 para escrita (Store)
    input  wire [2:0]  funct3,          // IR[14:12]: define tipo/tamanho da operação
    output reg  [31:0] load_result,     // Dado formatado pronto para Writeback (rd)

    // Interface com o Barramento de Memória / Memory Decoder
    input  wire [31:0] mem_rdata,       // Palavra de 32 bits bruta lida da memória
    output reg  [3:0]  byte_enable,     // Máscara de escrita de 4 bits (bw_i)
    output reg  [31:0] mem_wdata,       // Dado de 32 bits alinhado para escrita na DMEM
    output wire [31:0] mem_addr         // Endereço alinhado em palavra de 4 bytes
);

    // Endereço alinhado em palavra de 4 bytes (descarta os 2 bits inferiores)
    assign mem_addr = {addr[31:2], 2'b00};

    // Posição do byte dentro da palavra de 32 bits (0, 1, 2 ou 3)
    wire [1:0] byte_offset = addr[1:0];

    // Fatiamento do byte e da halfword correspondente ao endereço
    wire [7:0]  read_byte_val = mem_rdata[(byte_offset * 8) +: 8];
    wire [15:0] read_half_val = byte_offset[1] ? mem_rdata[31:16] : mem_rdata[15:0];

    // =========================================================================
    // 1. LÓGICA DE STORE (Geração de byte_enable e alinhamento de mem_wdata)
    // =========================================================================
    always @(*) begin
        case (funct3)
            // SB (Store Byte - RISC-V 3'b000 ou Davyd 3'b101)
            3'b000, 3'b101: begin
                byte_enable = 4'b0001 << byte_offset;
                mem_wdata   = {24'b0, store_data[7:0]} << (byte_offset * 8);
            end

            // SH (Store Halfword - RISC-V 3'b001 ou Davyd 3'b110)
            3'b001, 3'b110: begin
                byte_enable = byte_offset[1] ? 4'b1100 : 4'b0011;
                mem_wdata   = byte_offset[1] ? {store_data[15:0], 16'b0} : {16'b0, store_data[15:0]};
            end

            // SW (Store Word - RISC-V 3'b010 ou Davyd 3'b111)
            3'b010, 3'b111: begin
                byte_enable = 4'b1111;
                mem_wdata   = store_data;
            end

            default: begin
                byte_enable = 4'b0000;
                mem_wdata   = 32'h00000000;
            end
        endcase
    end

    // =========================================================================
    // 2. LÓGICA DE LOAD (Seleção de byte/halfword e Extensão de Sinal/Zero)
    // =========================================================================
    always @(*) begin
        case (funct3)
            // LB (Load Byte com sinal - 3'b000)
            3'b000: begin
                load_result = {{24{read_byte_val[7]}}, read_byte_val};
            end

            // LH (Load Halfword com sinal - 3'b001)
            3'b001: begin
                load_result = {{16{read_half_val[15]}}, read_half_val};
            end

            // LW (Load Word - 3'b010)
            3'b010: begin
                load_result = mem_rdata;
            end

            // LBU (Load Byte sem sinal - RISC-V 3'b100 ou Davyd 3'b011)
            3'b100, 3'b011: begin
                load_result = {24'b0, read_byte_val};
            end

            // LHU (Load Halfword sem sinal - RISC-V 3'b101 ou Davyd 3'b100)
            3'b101: begin
                load_result = {16'b0, read_half_val};
            end

            default: begin
                load_result = mem_rdata;
            end
        endcase
    end

endmodule
