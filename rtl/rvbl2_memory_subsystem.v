`timescale 1ns/1ps

module rvbl2_memory_subsystem #(
    parameter ROM_WORDS = 512,          // Capacidade da ROM em palavras de 32 bits (2048 bytes)
    parameter RAM_WORDS = 64            // Capacidade da RAM em palavras de 32 bits (256 bytes)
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
    output reg  [31:0] instr_o,         // Instrução buscada para alimentar o registrador IR
    output reg  [31:0] load_result_o    // Dado lido para o MUX de Writeback (rd)
);

    // =========================================================================
    // 1. MEMÓRIA DE INSTRUÇÕES EMBUTIDA (ROM - Base: 0x00400000)
    // Capacidade: 512 palavras de 32 bits (2048 bytes = 0x00400000 a 0x004007FC)
    // =========================================================================
    reg [31:0] imem_rom [0:ROM_WORDS-1];
    integer k;

    initial begin
        // Inicializa toda a memória com NOPs (addi x0, x0, 0)
        for (k = 0; k < ROM_WORDS; k = k + 1) begin
            imem_rom[k] = 32'h00000013;
        end

        // Firmware de Teste: test_basic (54 instruções geradas a partir de 0x00400000)
        imem_rom[  0] = 32'h00000F13; // [0x00400000] addi	x30,x0,0
        imem_rom[  1] = 32'h00000F93; // [0x00400004] addi	x31,x0,0
        imem_rom[  2] = 32'h123450B7; // [0x00400008] lui	x1,0x12345
        imem_rom[  3] = 32'h00000117; // [0x0040000C] auipc	x2,0x0
        imem_rom[  4] = 32'h00A00193; // [0x00400010] addi	x3,x0,10
        imem_rom[  5] = 32'hFFB00213; // [0x00400014] addi	x4,x0,-5
        imem_rom[  6] = 32'h0141A293; // [0x00400018] slti	x5,x3,20
        imem_rom[  7] = 32'h0051A313; // [0x0040001C] slti	x6,x3,5
        imem_rom[  8] = 32'h0141B393; // [0x00400020] sltiu	x7,x3,20
        imem_rom[  9] = 32'h00A23413; // [0x00400024] sltiu	x8,x4,10
        imem_rom[ 10] = 32'h00F1C493; // [0x00400028] xori	x9,x3,15
        imem_rom[ 11] = 32'h0051E513; // [0x0040002C] ori	x10,x3,5
        imem_rom[ 12] = 32'h00E1F593; // [0x00400030] andi	x11,x3,14
        imem_rom[ 13] = 32'h00219613; // [0x00400034] slli	x12,x3,0x2
        imem_rom[ 14] = 32'h00165693; // [0x00400038] srli	x13,x12,0x1
        imem_rom[ 15] = 32'h40125713; // [0x0040003C] srai	x14,x4,0x1
        imem_rom[ 16] = 32'h00D187B3; // [0x00400040] add	x15,x3,x13
        imem_rom[ 17] = 32'h40368833; // [0x00400044] sub	x16,x13,x3
        imem_rom[ 18] = 32'h005198B3; // [0x00400048] sll	x17,x3,x5
        imem_rom[ 19] = 32'h00322933; // [0x0040004C] slt	x18,x4,x3
        imem_rom[ 20] = 32'h0041B9B3; // [0x00400050] sltu	x19,x3,x4
        imem_rom[ 21] = 32'h00D1CA33; // [0x00400054] xor	x20,x3,x13
        imem_rom[ 22] = 32'h0056DAB3; // [0x00400058] srl	x21,x13,x5
        imem_rom[ 23] = 32'h40525B33; // [0x0040005C] sra	x22,x4,x5
        imem_rom[ 24] = 32'h00D1EBB3; // [0x00400060] or	x23,x3,x13
        imem_rom[ 25] = 32'h00D1FC33; // [0x00400064] and	x24,x3,x13
        imem_rom[ 26] = 32'h01018463; // [0x00400068] beq	x3,x16,400070 <_start+0x70>
        imem_rom[ 27] = 32'h001F0F13; // [0x0040006C] addi	x30,x30,1
        imem_rom[ 28] = 32'h00D19463; // [0x00400070] bne	x3,x13,400078 <_start+0x78>
        imem_rom[ 29] = 32'h002F0F13; // [0x00400074] addi	x30,x30,2
        imem_rom[ 30] = 32'h00324463; // [0x00400078] blt	x4,x3,400080 <_start+0x80>
        imem_rom[ 31] = 32'h004F0F13; // [0x0040007C] addi	x30,x30,4
        imem_rom[ 32] = 32'h0041D463; // [0x00400080] bge	x3,x4,400088 <_start+0x88>
        imem_rom[ 33] = 32'h008F0F13; // [0x00400084] addi	x30,x30,8
        imem_rom[ 34] = 32'h0041E463; // [0x00400088] bltu	x3,x4,400090 <_start+0x90>
        imem_rom[ 35] = 32'h010F0F13; // [0x0040008C] addi	x30,x30,16
        imem_rom[ 36] = 32'h00327463; // [0x00400090] bgeu	x4,x3,400098 <_start+0x98>
        imem_rom[ 37] = 32'h020F0F13; // [0x00400094] addi	x30,x30,32
        imem_rom[ 38] = 32'h00800CEF; // [0x00400098] jal	x25,4000a0 <_start+0xa0>
        imem_rom[ 39] = 32'h040F0F13; // [0x0040009C] addi	x30,x30,64
        imem_rom[ 40] = 32'h00000D17; // [0x004000A0] auipc	x26,0x0
        imem_rom[ 41] = 32'h010D0D13; // [0x004000A4] addi	x26,x26,16 # 4000b0 <_start+0xb0>
        imem_rom[ 42] = 32'h000D0DE7; // [0x004000A8] jalr	x27,0(x26)
        imem_rom[ 43] = 32'h080F0F13; // [0x004000AC] addi	x30,x30,128
        imem_rom[ 44] = 32'h48300E13; // [0x004000B0] addi	x28,x0,1155
        imem_rom[ 45] = 32'h01C02023; // [0x004000B4] sw	x28,0(x0) # 0 <_start-0x400000>
        imem_rom[ 46] = 32'h00002E83; // [0x004000B8] lw	x29,0(x0) # 0 <_start-0x400000>
        imem_rom[ 47] = 32'h01DE1463; // [0x004000BC] bne	x28,x29,4000c4 <_start+0xc4>
        imem_rom[ 48] = 32'h00000463; // [0x004000C0] beq	x0,x0,4000c8 <_start+0xc8>
        imem_rom[ 49] = 32'h100F0F13; // [0x004000C4] addi	x30,x30,256
        imem_rom[ 50] = 32'h000F1663; // [0x004000C8] bne	x30,x0,4000d4 <_start+0xd4>
        imem_rom[ 51] = 32'h00001FB7; // [0x004000CC] lui	x31,0x1
        imem_rom[ 52] = 32'h155F8F93; // [0x004000D0] addi	x31,x31,341 # 1155 <_start-0x3feeab>
        imem_rom[ 53] = 32'h0000006F; // [0x004000D4] jal	x0,4000d4 <_start+0xd4>
    end

    // Endereçamento alinhado em palavras de 4 bytes a partir de 0x00400000
    wire [8:0] rom_addr = pc_i[10:2];

    always @(*) begin
        if (pc_i >= 32'h00400000 && pc_i <= 32'h004007FC)
            instr_o = imem_rom[rom_addr];
        else
            instr_o = 32'h00000013; // Retorna NOP fora da faixa
    end

    // =========================================================================
    // 2. MEMÓRIA DE DADOS EMBUTIDA (SRAM - Base: 0x10010000 ou offset 0x0)
    // Capacidade: 64 palavras de 32 bits (256 bytes)
    // =========================================================================
    reg [31:0] dmem_ram [0:RAM_WORDS-1];
    integer i;

    // Endereçamento de palavras para a RAM
    wire [5:0] ram_addr = alu_addr_i[7:2];

    // Escrita Síncrona na subida do clock
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < RAM_WORDS; i = i + 1)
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