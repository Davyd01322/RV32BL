`timescale 1ns/1ps

module rvbl2_memory_subsystem (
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
    output reg  [31:0] instr_o,         // Instrução buscada para alimentar o registrador IR
    output reg  [31:0] load_result_o    // Dado lido para o MUX de Writeback (rd)
);

    // =========================================================================
    // 1. MEMÓRIA DE INSTRUÇÕES EMBUTIDA (ROM - Base: 0x00400000)
    // =========================================================================
    reg [31:0] imem_rom [0:15];

    initial begin
        // Programa em código de máquina para testar o Datapath:
        imem_rom[0]  = 32'h00A00093; // [0x00] addi x1, x0, 10       -> x1 = 10
        imem_rom[1]  = 32'h00500113; // [0x04] addi x2, x0, 5        -> x2 = 5
        imem_rom[2]  = 32'h002081B3; // [0x08] add  x3, x1, x2       -> x3 = 15
        imem_rom[3]  = 32'h40208233; // [0x0C] sub  x4, x1, x2       -> x4 = 5
        imem_rom[4]  = 32'h00302023; // [0x10] sw   x3, 0(x0)        -> Escreve 15 na RAM[0]
        imem_rom[5]  = 32'h00002283; // [0x14] lw   x5, 0(x0)        -> Lê 15 da RAM[0] para x5
        imem_rom[6]  = 32'h00410463; // [0x18] beq  x2, x4, +8       -> Pula para [0x20] (5 == 5)
        imem_rom[7]  = 32'h0FF00313; // [0x1C] addi x6, x0, 255      -> (Deve ser IGNORADO pelo BEQ)
        imem_rom[8]  = 32'h02A00313; // [0x20] addi x6, x0, 42       -> x6 = 42 (Sucesso do salto!)
        imem_rom[9]  = 32'h0000006F; // [0x24] jal  x0, 0            -> Loop infinito (Fim)
        imem_rom[10] = 32'h00000013; // NOP
        imem_rom[11] = 32'h00000013; // NOP
        imem_rom[12] = 32'h00000013; // NOP
        imem_rom[13] = 32'h00000013; // NOP
        imem_rom[14] = 32'h00000013; // NOP
        imem_rom[15] = 32'h00000013; // NOP
    end

    // Endereçamento alinhado em palavras de 4 bytes a partir de 0x00400000
    wire [3:0] rom_addr = pc_i[5:2];

    always @(*) begin
        if (pc_i >= 32'h00400000 && pc_i <= 32'h0040003C)
            instr_o = imem_rom[rom_addr];
        else
            instr_o = 32'h00000013; // Retorna NOP fora da faixa
    end

    // =========================================================================
    // 2. MEMÓRIA DE DADOS EMBUTIDA (SRAM - Base: 0x10010000 ou offset 0x0)
    // =========================================================================
    reg [31:0] dmem_ram [0:15];
    integer i;

    // Endereçamento de palavras para a RAM
    wire [3:0] ram_addr = alu_addr_i[5:2];

    // Escrita Síncrona na subida do clock
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 16; i = i + 1)
                dmem_ram[i] <= 32'h00000000;
        end else if (mem_write_i) begin
            dmem_ram[ram_addr] <= store_data_i;
        end
    end

    // Leitura Combinacional / Emulando LSU básica
    always @(*) begin
        if (mem_read_i)
            load_result_o = dmem_ram[ram_addr];
        else
            load_result_o = 32'h00000000;
    end

endmodule