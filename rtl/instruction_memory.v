`timescale 1ns/1ps

// =============================================================================
// ChampionCHIP eXperience - Fase 4
// Equipe: 1155_do_Ceará
// Módulo: Memória de Instruções (IMEM / ROM)
// Arquivo: rtl/instruction_memory.v
//
// Função:
//   Armazena o código do firmware do processador (ROM pré-carregada).
//   Endereçamento em palavras de 4 bytes a partir do endereço base 0x00400000.
//   Implementação sintetizável limpa (sem flip-flops desnecessários para ROM).
// =============================================================================

module instruction_memory #(
    parameter WORDS = 512,              // Capacidade em palavras de 32 bits (512 = 2 KB)
    parameter INIT_FILE = ""            // Arquivo .hex opcional para $readmemh
) (
    input  wire        clk_i,           // Clock do sistema (compatibilidade de interface)
    input  wire        oe_i,            // Output/Read Enable
    input  wire [31:0] address_i,       // Endereço de memória (PC ou do decoder)
    output reg  [31:0] data_o           // Instrução de 32 bits lida
);

    // Array de memória ROM
    reg [31:0] rom [0:WORDS-1];
    integer k;

    initial begin
        // 1. Inicializa toda a memória com NOPs (addi x0, x0, 0)
        for (k = 0; k < WORDS; k = k + 1) begin
            rom[k] = 32'h00000013;
        end

        // 2. Pré-carrega o Firmware Oficial de Teste: test_basic.s (54 instruções)
        rom[  0] = 32'h00000F13; // [0x00400000] addi	x30,x0,0
        rom[  1] = 32'h00000F93; // [0x00400004] addi	x31,x0,0
        rom[  2] = 32'h123450B7; // [0x00400008] lui	x1,0x12345
        rom[  3] = 32'h00000117; // [0x0040000C] auipc	x2,0x0
        rom[  4] = 32'h00A00193; // [0x00400010] addi	x3,x0,10
        rom[  5] = 32'hFFB00213; // [0x00400014] addi	x4,x0,-5
        rom[  6] = 32'h0141A293; // [0x00400018] slti	x5,x3,20
        rom[  7] = 32'h0051A313; // [0x0040001C] slti	x6,x3,5
        rom[  8] = 32'h0141B393; // [0x00400020] sltiu	x7,x3,20
        rom[  9] = 32'h00A23413; // [0x00400024] sltiu	x8,x4,10
        rom[ 10] = 32'h00F1C493; // [0x00400028] xori	x9,x3,15
        rom[ 11] = 32'h0051E513; // [0x0040002C] ori	x10,x3,5
        rom[ 12] = 32'h00E1F593; // [0x00400030] andi	x11,x3,14
        rom[ 13] = 32'h00219613; // [0x00400034] slli	x12,x3,0x2
        rom[ 14] = 32'h00165693; // [0x00400038] srli	x13,x12,0x1
        rom[ 15] = 32'h40125713; // [0x0040003C] srai	x14,x4,0x1
        rom[ 16] = 32'h00D187B3; // [0x00400040] add	x15,x3,x13
        rom[ 17] = 32'h40368833; // [0x00400044] sub	x16,x13,x3
        rom[ 18] = 32'h005198B3; // [0x00400048] sll	x17,x3,x5
        rom[ 19] = 32'h00322933; // [0x0040004C] slt	x18,x4,x3
        rom[ 20] = 32'h0041B9B3; // [0x00400050] sltu	x19,x3,x4
        rom[ 21] = 32'h00D1CA33; // [0x00400054] xor	x20,x3,x13
        rom[ 22] = 32'h0056DAB3; // [0x00400058] srl	x21,x13,x5
        rom[ 23] = 32'h40525B33; // [0x0040005C] sra	x22,x4,x5
        rom[ 24] = 32'h00D1EBB3; // [0x00400060] or	x23,x3,x13
        rom[ 25] = 32'h00D1FC33; // [0x00400064] and	x24,x3,x13
        rom[ 26] = 32'h01018463; // [0x00400068] beq	x3,x16,400070 <_start+0x70>
        rom[ 27] = 32'h001F0F13; // [0x0040006C] addi	x30,x30,1
        rom[ 28] = 32'h00D19463; // [0x00400070] bne	x3,x13,400078 <_start+0x78>
        rom[ 29] = 32'h002F0F13; // [0x00400074] addi	x30,x30,2
        rom[ 30] = 32'h00324463; // [0x00400078] blt	x4,x3,400080 <_start+0x80>
        rom[ 31] = 32'h004F0F13; // [0x0040007C] addi	x30,x30,4
        rom[ 32] = 32'h0041D463; // [0x00400080] bge	x3,x4,400088 <_start+0x88>
        rom[ 33] = 32'h008F0F13; // [0x00400084] addi	x30,x30,8
        rom[ 34] = 32'h0041E463; // [0x00400088] bltu	x3,x4,400090 <_start+0x90>
        rom[ 35] = 32'h010F0F13; // [0x0040008C] addi	x30,x30,16
        rom[ 36] = 32'h00327463; // [0x00400090] bgeu	x4,x3,400098 <_start+0x98>
        rom[ 37] = 32'h020F0F13; // [0x00400094] addi	x30,x30,32
        rom[ 38] = 32'h00800CEF; // [0x00400098] jal	x25,4000a0 <_start+0xa0>
        rom[ 39] = 32'h040F0F13; // [0x0040009C] addi	x30,x30,64
        rom[ 40] = 32'h00000D17; // [0x004000A0] auipc	x26,0x0
        rom[ 41] = 32'h010D0D13; // [0x004000A4] addi	x26,x26,16 # 4000b0 <_start+0xb0>
        rom[ 42] = 32'h000D0DE7; // [0x004000A8] jalr	x27,0(x26)
        rom[ 43] = 32'h080F0F13; // [0x004000AC] addi	x30,x30,128
        rom[ 44] = 32'h48300E13; // [0x004000B0] addi	x28,x0,1155
        rom[ 45] = 32'h01C02023; // [0x004000B4] sw	x28,0(x0) # 0 <_start-0x400000>
        rom[ 46] = 32'h00002E83; // [0x004000B8] lw	x29,0(x0) # 0 <_start-0x400000>
        rom[ 47] = 32'h01DE1463; // [0x004000BC] bne	x28,x29,4000c4 <_start+0xc4>
        rom[ 48] = 32'h00000463; // [0x004000C0] beq	x0,x0,4000c8 <_start+0xc8>
        rom[ 49] = 32'h100F0F13; // [0x004000C4] addi	x30,x30,256
        rom[ 50] = 32'h000F1663; // [0x004000C8] bne	x30,x0,4000d4 <_start+0xd4>
        rom[ 51] = 32'h00001FB7; // [0x004000CC] lui	x31,0x1
        rom[ 52] = 32'h155F8F93; // [0x004000D0] addi	x31,x31,341 # 1155 <_start-0x3feeab>
        rom[ 53] = 32'h0000006F; // [0x004000D4] jal	x0,4000d4 <_start+0xd4>
    end

    wire [31:0] rel_addr = address_i - 32'h00400000;
    wire [15:0] word_idx = rel_addr[17:2];

    always @(*) begin
        if (address_i >= 32'h00400000 && word_idx < WORDS)
            data_o = rom[word_idx];
        else
            data_o = 32'h00000013; // NOP
    end

endmodule
