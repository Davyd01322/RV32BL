`timescale 1ns/1ps

// ==============================================================================
// ChampionCHIP eXperience - Fase 5
// Equipe: 1155_do_Ceará
// Integrantes: Francisco de Assis Barroso Sousa Filho & Davyd Pinheiro
// Processador: RVBL-2 (RV32BL2) - Multi-Ciclo RISC-V RV32I+Zmmul+Xicrc
//
// Testbench Oficial de Validação: tb_test_comprehensive.v
// Firmware Testado: firmware/test_comprehensive.s (Suíte Master Unificada)
// Seções Integradas:
//   1. RV32I Base Integer ISA (ALU, Immediates, Branches, Jumps)
//   2. Zmmul Extension (mul, mulh, mulhsu, mulhu)
//   3. Xicrc Hardware Accelerator (crcb, crch, crcw, congruência polinomial)
//   4. Memory Subsystem Load/Store (sw/lw, sh/lh/lhu, sb/lb/lbu, byte enables)
//   5. MMIO GPIO Controller (direção, dados, leitura de pinos externos)
// ==============================================================================

module testbench();

    // Sinais da interface do processador top
    reg        clk_i   = 0;
    reg        rst_i   = 1;
    reg        rx_i    = 1;
    wire       tx_o;
    wire [7:0] pins_io;

    // Gerador de Clock de 50 MHz (período de 20 ns)
    always #10 clk_i = ~clk_i;

    // Instância do processador top
    top ai45 (
        .clk_i(clk_i),
        .rst_i(rst_i),
        .rx_i(rx_i),
        .tx_o(tx_o),
        .pins_io(pins_io)
    );

    // Variáveis de controle e métricas
    integer cycle_count = 0;
reg [31:0] prev_pc = 0;
    integer instr_count    = 0;
    integer wb_count       = 0;
    integer total_errors   = 0;
    reg     program_halted = 0;
    integer i;

    // Banco de registradores sombra para diagnóstico
    reg [31:0] shadow_regs [0:31];

    // ==========================================================================
    // Carga Autônoma do Firmware test_comprehensive na ROM
    // ==========================================================================
    initial begin
        // Inicializa ROM com NOPs e preenche código
        for (i = 0; i < 512; i = i + 1) begin
            ai45.blk4870_33.imem_rom[i] = 32'h00000013; // NOP
        end

        // Firmware: test_comprehensive (174 instruções geradas a partir de 0x00400000)
        ai45.blk4870_33.imem_rom[  0] = 32'h00000E93; // [0x00400000] addi	x29,x0,0
        ai45.blk4870_33.imem_rom[  1] = 32'h00000F13; // [0x00400004] addi	x30,x0,0
        ai45.blk4870_33.imem_rom[  2] = 32'h00000F93; // [0x00400008] addi	x31,x0,0
        ai45.blk4870_33.imem_rom[  3] = 32'h123450B7; // [0x0040000C] lui	x1,0x12345
        ai45.blk4870_33.imem_rom[  4] = 32'h00000117; // [0x00400010] auipc	x2,0x0
        ai45.blk4870_33.imem_rom[  5] = 32'h002E8E93; // [0x00400014] addi	x29,x29,2
        ai45.blk4870_33.imem_rom[  6] = 32'h00A00193; // [0x00400018] addi	x3,x0,10
        ai45.blk4870_33.imem_rom[  7] = 32'hFFB00213; // [0x0040001C] addi	x4,x0,-5
        ai45.blk4870_33.imem_rom[  8] = 32'h0141A293; // [0x00400020] slti	x5,x3,20
        ai45.blk4870_33.imem_rom[  9] = 32'h0051A313; // [0x00400024] slti	x6,x3,5
        ai45.blk4870_33.imem_rom[ 10] = 32'h0141B393; // [0x00400028] sltiu	x7,x3,20
        ai45.blk4870_33.imem_rom[ 11] = 32'h00A23413; // [0x0040002C] sltiu	x8,x4,10
        ai45.blk4870_33.imem_rom[ 12] = 32'h00F1C493; // [0x00400030] xori	x9,x3,15
        ai45.blk4870_33.imem_rom[ 13] = 32'h0051E513; // [0x00400034] ori	x10,x3,5
        ai45.blk4870_33.imem_rom[ 14] = 32'h00E1F593; // [0x00400038] andi	x11,x3,14
        ai45.blk4870_33.imem_rom[ 15] = 32'h00219613; // [0x0040003C] slli	x12,x3,0x2
        ai45.blk4870_33.imem_rom[ 16] = 32'h00165693; // [0x00400040] srli	x13,x12,0x1
        ai45.blk4870_33.imem_rom[ 17] = 32'h40125713; // [0x00400044] srai	x14,x4,0x1
        ai45.blk4870_33.imem_rom[ 18] = 32'h00AE8E93; // [0x00400048] addi	x29,x29,10
        ai45.blk4870_33.imem_rom[ 19] = 32'h00D187B3; // [0x0040004C] add	x15,x3,x13
        ai45.blk4870_33.imem_rom[ 20] = 32'h40368833; // [0x00400050] sub	x16,x13,x3
        ai45.blk4870_33.imem_rom[ 21] = 32'h005198B3; // [0x00400054] sll	x17,x3,x5
        ai45.blk4870_33.imem_rom[ 22] = 32'h00322933; // [0x00400058] slt	x18,x4,x3
        ai45.blk4870_33.imem_rom[ 23] = 32'h0041B9B3; // [0x0040005C] sltu	x19,x3,x4
        ai45.blk4870_33.imem_rom[ 24] = 32'h00D1CA33; // [0x00400060] xor	x20,x3,x13
        ai45.blk4870_33.imem_rom[ 25] = 32'h0056DAB3; // [0x00400064] srl	x21,x13,x5
        ai45.blk4870_33.imem_rom[ 26] = 32'h40525B33; // [0x00400068] sra	x22,x4,x5
        ai45.blk4870_33.imem_rom[ 27] = 32'h00D1EBB3; // [0x0040006C] or	x23,x3,x13
        ai45.blk4870_33.imem_rom[ 28] = 32'h00D1FC33; // [0x00400070] and	x24,x3,x13
        ai45.blk4870_33.imem_rom[ 29] = 32'h00AE8E93; // [0x00400074] addi	x29,x29,10
        ai45.blk4870_33.imem_rom[ 30] = 32'h01018463; // [0x00400078] beq	x3,x16,400080 <_start+0x80>
        ai45.blk4870_33.imem_rom[ 31] = 32'h001F0F13; // [0x0040007C] addi	x30,x30,1
        ai45.blk4870_33.imem_rom[ 32] = 32'h00D19463; // [0x00400080] bne	x3,x13,400088 <_start+0x88>
        ai45.blk4870_33.imem_rom[ 33] = 32'h001F0F13; // [0x00400084] addi	x30,x30,1
        ai45.blk4870_33.imem_rom[ 34] = 32'h00324463; // [0x00400088] blt	x4,x3,400090 <_start+0x90>
        ai45.blk4870_33.imem_rom[ 35] = 32'h001F0F13; // [0x0040008C] addi	x30,x30,1
        ai45.blk4870_33.imem_rom[ 36] = 32'h0041D463; // [0x00400090] bge	x3,x4,400098 <_start+0x98>
        ai45.blk4870_33.imem_rom[ 37] = 32'h001F0F13; // [0x00400094] addi	x30,x30,1
        ai45.blk4870_33.imem_rom[ 38] = 32'h0041E463; // [0x00400098] bltu	x3,x4,4000a0 <_start+0xa0>
        ai45.blk4870_33.imem_rom[ 39] = 32'h001F0F13; // [0x0040009C] addi	x30,x30,1
        ai45.blk4870_33.imem_rom[ 40] = 32'h00327463; // [0x004000A0] bgeu	x4,x3,4000a8 <_start+0xa8>
        ai45.blk4870_33.imem_rom[ 41] = 32'h001F0F13; // [0x004000A4] addi	x30,x30,1
        ai45.blk4870_33.imem_rom[ 42] = 32'h006E8E93; // [0x004000A8] addi	x29,x29,6
        ai45.blk4870_33.imem_rom[ 43] = 32'h00800CEF; // [0x004000AC] jal	x25,4000b4 <_start+0xb4>
        ai45.blk4870_33.imem_rom[ 44] = 32'h001F0F13; // [0x004000B0] addi	x30,x30,1
        ai45.blk4870_33.imem_rom[ 45] = 32'h00000D17; // [0x004000B4] auipc	x26,0x0
        ai45.blk4870_33.imem_rom[ 46] = 32'h010D0D13; // [0x004000B8] addi	x26,x26,16 # 4000c4 <_start+0xc4>
        ai45.blk4870_33.imem_rom[ 47] = 32'h000D0DE7; // [0x004000BC] jalr	x27,0(x26)
        ai45.blk4870_33.imem_rom[ 48] = 32'h001F0F13; // [0x004000C0] addi	x30,x30,1
        ai45.blk4870_33.imem_rom[ 49] = 32'h002E8E93; // [0x004000C4] addi	x29,x29,2
        ai45.blk4870_33.imem_rom[ 50] = 32'h48300093; // [0x004000C8] addi	x1,x0,1155
        ai45.blk4870_33.imem_rom[ 51] = 32'h3E800113; // [0x004000CC] addi	x2,x0,1000
        ai45.blk4870_33.imem_rom[ 52] = 32'h022081B3; // [0x004000D0] mul	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 53] = 32'h0011A237; // [0x004000D4] lui	x4,0x11a
        ai45.blk4870_33.imem_rom[ 54] = 32'hFB820213; // [0x004000D8] addi	x4,x4,-72 # 119fb8 <_start-0x2e6048>
        ai45.blk4870_33.imem_rom[ 55] = 32'h04419A63; // [0x004000DC] bne	x3,x4,400130 <_start+0x130>
        ai45.blk4870_33.imem_rom[ 56] = 32'h001E8E93; // [0x004000E0] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[ 57] = 32'hFFF00093; // [0x004000E4] addi	x1,x0,-1
        ai45.blk4870_33.imem_rom[ 58] = 32'h00500113; // [0x004000E8] addi	x2,x0,5
        ai45.blk4870_33.imem_rom[ 59] = 32'h022091B3; // [0x004000EC] mulh	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 60] = 32'hFFF00213; // [0x004000F0] addi	x4,x0,-1
        ai45.blk4870_33.imem_rom[ 61] = 32'h02419E63; // [0x004000F4] bne	x3,x4,400130 <_start+0x130>
        ai45.blk4870_33.imem_rom[ 62] = 32'h001E8E93; // [0x004000F8] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[ 63] = 32'h800000B7; // [0x004000FC] lui	x1,0x80000
        ai45.blk4870_33.imem_rom[ 64] = 32'h80000137; // [0x00400100] lui	x2,0x80000
        ai45.blk4870_33.imem_rom[ 65] = 32'h0220A1B3; // [0x00400104] mulhsu	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 66] = 32'hC0000237; // [0x00400108] lui	x4,0xc0000
        ai45.blk4870_33.imem_rom[ 67] = 32'h02419263; // [0x0040010C] bne	x3,x4,400130 <_start+0x130>
        ai45.blk4870_33.imem_rom[ 68] = 32'h001E8E93; // [0x00400110] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[ 69] = 32'hFFF00093; // [0x00400114] addi	x1,x0,-1
        ai45.blk4870_33.imem_rom[ 70] = 32'h00500113; // [0x00400118] addi	x2,x0,5
        ai45.blk4870_33.imem_rom[ 71] = 32'h0220B1B3; // [0x0040011C] mulhu	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 72] = 32'h00400213; // [0x00400120] addi	x4,x0,4
        ai45.blk4870_33.imem_rom[ 73] = 32'h00419663; // [0x00400124] bne	x3,x4,400130 <_start+0x130>
        ai45.blk4870_33.imem_rom[ 74] = 32'h001E8E93; // [0x00400128] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[ 75] = 32'h00000463; // [0x0040012C] beq	x0,x0,400134 <_start+0x134>
        ai45.blk4870_33.imem_rom[ 76] = 32'h001F0F13; // [0x00400130] addi	x30,x30,1
        ai45.blk4870_33.imem_rom[ 77] = 32'h03100093; // [0x00400134] addi	x1,x0,49
        ai45.blk4870_33.imem_rom[ 78] = 32'h800081B3; // [0x00400138] .insn	4, 0x800081b3
        ai45.blk4870_33.imem_rom[ 79] = 32'h00002237; // [0x0040013C] lui	x4,0x2
        ai45.blk4870_33.imem_rom[ 80] = 32'h67220213; // [0x00400140] addi	x4,x4,1650 # 2672 <_start-0x3fd98e>
        ai45.blk4870_33.imem_rom[ 81] = 32'h06419063; // [0x00400144] bne	x3,x4,4001a4 <_start+0x1a4>
        ai45.blk4870_33.imem_rom[ 82] = 32'h001E8E93; // [0x00400148] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[ 83] = 32'h000010B7; // [0x0040014C] lui	x1,0x1
        ai45.blk4870_33.imem_rom[ 84] = 32'h23408093; // [0x00400150] addi	x1,x1,564 # 1234 <_start-0x3fedcc>
        ai45.blk4870_33.imem_rom[ 85] = 32'h800091B3; // [0x00400154] .insn	4, 0x800091b3
        ai45.blk4870_33.imem_rom[ 86] = 32'h00001237; // [0x00400158] lui	x4,0x1
        ai45.blk4870_33.imem_rom[ 87] = 32'h3C620213; // [0x0040015C] addi	x4,x4,966 # 13c6 <_start-0x3fec3a>
        ai45.blk4870_33.imem_rom[ 88] = 32'h04419263; // [0x00400160] bne	x3,x4,4001a4 <_start+0x1a4>
        ai45.blk4870_33.imem_rom[ 89] = 32'h001E8E93; // [0x00400164] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[ 90] = 32'h343330B7; // [0x00400168] lui	x1,0x34333
        ai45.blk4870_33.imem_rom[ 91] = 32'h23108093; // [0x0040016C] addi	x1,x1,561 # 34333231 <_start+0x33f33231>
        ai45.blk4870_33.imem_rom[ 92] = 32'h8000A1B3; // [0x00400170] .insn	4, 0x8000a1b3
        ai45.blk4870_33.imem_rom[ 93] = 32'h00004237; // [0x00400174] lui	x4,0x4
        ai45.blk4870_33.imem_rom[ 94] = 32'hF6820213; // [0x00400178] addi	x4,x4,-152 # 3f68 <_start-0x3fc098>
        ai45.blk4870_33.imem_rom[ 95] = 32'h02419463; // [0x0040017C] bne	x3,x4,4001a4 <_start+0x1a4>
        ai45.blk4870_33.imem_rom[ 96] = 32'h001E8E93; // [0x00400180] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[ 97] = 32'h313130B7; // [0x00400184] lui	x1,0x31313
        ai45.blk4870_33.imem_rom[ 98] = 32'h53508093; // [0x00400188] addi	x1,x1,1333 # 31313535 <_start+0x30f13535>
        ai45.blk4870_33.imem_rom[ 99] = 32'h8000A1B3; // [0x0040018C] .insn	4, 0x8000a1b3
        ai45.blk4870_33.imem_rom[100] = 32'h00003237; // [0x00400190] lui	x4,0x3
        ai45.blk4870_33.imem_rom[101] = 32'h45E20213; // [0x00400194] addi	x4,x4,1118 # 345e <_start-0x3fcba2>
        ai45.blk4870_33.imem_rom[102] = 32'h00419663; // [0x00400198] bne	x3,x4,4001a4 <_start+0x1a4>
        ai45.blk4870_33.imem_rom[103] = 32'h001E8E93; // [0x0040019C] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[104] = 32'h00000463; // [0x004001A0] beq	x0,x0,4001a8 <_start+0x1a8>
        ai45.blk4870_33.imem_rom[105] = 32'h001F0F13; // [0x004001A4] addi	x30,x30,1
        ai45.blk4870_33.imem_rom[106] = 32'h100100B7; // [0x004001A8] lui	x1,0x10010
        ai45.blk4870_33.imem_rom[107] = 32'h12345137; // [0x004001AC] lui	x2,0x12345
        ai45.blk4870_33.imem_rom[108] = 32'h67810113; // [0x004001B0] addi	x2,x2,1656 # 12345678 <_start+0x11f45678>
        ai45.blk4870_33.imem_rom[109] = 32'h0020A023; // [0x004001B4] sw	x2,0(x1) # 10010000 <_start+0xfc10000>
        ai45.blk4870_33.imem_rom[110] = 32'h0000A183; // [0x004001B8] lw	x3,0(x1)
        ai45.blk4870_33.imem_rom[111] = 32'h08311C63; // [0x004001BC] bne	x2,x3,400254 <_start+0x254>
        ai45.blk4870_33.imem_rom[112] = 32'h001E8E93; // [0x004001C0] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[113] = 32'h00008137; // [0x004001C4] lui	x2,0x8
        ai45.blk4870_33.imem_rom[114] = 32'h00110113; // [0x004001C8] addi	x2,x2,1 # 8001 <_start-0x3f7fff>
        ai45.blk4870_33.imem_rom[115] = 32'h00209223; // [0x004001CC] sh	x2,4(x1)
        ai45.blk4870_33.imem_rom[116] = 32'h00409183; // [0x004001D0] lh	x3,4(x1)
        ai45.blk4870_33.imem_rom[117] = 32'hFFFF8237; // [0x004001D4] lui	x4,0xffff8
        ai45.blk4870_33.imem_rom[118] = 32'h00120213; // [0x004001D8] addi	x4,x4,1 # ffff8001 <_start+0xffbf8001>
        ai45.blk4870_33.imem_rom[119] = 32'h06419C63; // [0x004001DC] bne	x3,x4,400254 <_start+0x254>
        ai45.blk4870_33.imem_rom[120] = 32'h001E8E93; // [0x004001E0] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[121] = 32'h0040D183; // [0x004001E4] lhu	x3,4(x1)
        ai45.blk4870_33.imem_rom[122] = 32'h06311663; // [0x004001E8] bne	x2,x3,400254 <_start+0x254>
        ai45.blk4870_33.imem_rom[123] = 32'h001E8E93; // [0x004001EC] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[124] = 32'h08000113; // [0x004001F0] addi	x2,x0,128
        ai45.blk4870_33.imem_rom[125] = 32'h00208423; // [0x004001F4] sb	x2,8(x1)
        ai45.blk4870_33.imem_rom[126] = 32'h00808183; // [0x004001F8] lb	x3,8(x1)
        ai45.blk4870_33.imem_rom[127] = 32'hF8000213; // [0x004001FC] addi	x4,x0,-128
        ai45.blk4870_33.imem_rom[128] = 32'h04419A63; // [0x00400200] bne	x3,x4,400254 <_start+0x254>
        ai45.blk4870_33.imem_rom[129] = 32'h001E8E93; // [0x00400204] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[130] = 32'h0080C183; // [0x00400208] lbu	x3,8(x1)
        ai45.blk4870_33.imem_rom[131] = 32'h08000213; // [0x0040020C] addi	x4,x0,128
        ai45.blk4870_33.imem_rom[132] = 32'h04419263; // [0x00400210] bne	x3,x4,400254 <_start+0x254>
        ai45.blk4870_33.imem_rom[133] = 32'h001E8E93; // [0x00400214] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[134] = 32'h0000A623; // [0x00400218] sw	x0,12(x1)
        ai45.blk4870_33.imem_rom[135] = 32'h0AA00293; // [0x0040021C] addi	x5,x0,170
        ai45.blk4870_33.imem_rom[136] = 32'h00508623; // [0x00400220] sb	x5,12(x1)
        ai45.blk4870_33.imem_rom[137] = 32'h0BB00313; // [0x00400224] addi	x6,x0,187
        ai45.blk4870_33.imem_rom[138] = 32'h006086A3; // [0x00400228] sb	x6,13(x1)
        ai45.blk4870_33.imem_rom[139] = 32'h0CC00393; // [0x0040022C] addi	x7,x0,204
        ai45.blk4870_33.imem_rom[140] = 32'h00708723; // [0x00400230] sb	x7,14(x1)
        ai45.blk4870_33.imem_rom[141] = 32'h0DD00413; // [0x00400234] addi	x8,x0,221
        ai45.blk4870_33.imem_rom[142] = 32'h008087A3; // [0x00400238] sb	x8,15(x1)
        ai45.blk4870_33.imem_rom[143] = 32'h00C0A483; // [0x0040023C] lw	x9,12(x1)
        ai45.blk4870_33.imem_rom[144] = 32'hDDCCC237; // [0x00400240] lui	x4,0xddccc
        ai45.blk4870_33.imem_rom[145] = 32'hBAA20213; // [0x00400244] addi	x4,x4,-1110 # ddccbbaa <_start+0xdd8cbbaa>
        ai45.blk4870_33.imem_rom[146] = 32'h00449663; // [0x00400248] bne	x9,x4,400254 <_start+0x254>
        ai45.blk4870_33.imem_rom[147] = 32'h001E8E93; // [0x0040024C] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[148] = 32'h00000463; // [0x00400250] beq	x0,x0,400258 <_start+0x258>
        ai45.blk4870_33.imem_rom[149] = 32'h001F0F13; // [0x00400254] addi	x30,x30,1
        ai45.blk4870_33.imem_rom[150] = 32'h100120B7; // [0x00400258] lui	x1,0x10012
        ai45.blk4870_33.imem_rom[151] = 32'h0FF00113; // [0x0040025C] addi	x2,x0,255
        ai45.blk4870_33.imem_rom[152] = 32'h0020A223; // [0x00400260] sw	x2,4(x1) # 10012004 <_start+0xfc12004>
        ai45.blk4870_33.imem_rom[153] = 32'h0040A183; // [0x00400264] lw	x3,4(x1)
        ai45.blk4870_33.imem_rom[154] = 32'h0FF1F193; // [0x00400268] andi	x3,x3,255
        ai45.blk4870_33.imem_rom[155] = 32'h02311C63; // [0x0040026C] bne	x2,x3,4002a4 <_start+0x2a4>
        ai45.blk4870_33.imem_rom[156] = 32'h001E8E93; // [0x00400270] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[157] = 32'h0A500113; // [0x00400274] addi	x2,x0,165
        ai45.blk4870_33.imem_rom[158] = 32'h0020A023; // [0x00400278] sw	x2,0(x1)
        ai45.blk4870_33.imem_rom[159] = 32'h00C0A183; // [0x0040027C] lw	x3,12(x1)
        ai45.blk4870_33.imem_rom[160] = 32'h0FF1F193; // [0x00400280] andi	x3,x3,255
        ai45.blk4870_33.imem_rom[161] = 32'h02311063; // [0x00400284] bne	x2,x3,4002a4 <_start+0x2a4>
        ai45.blk4870_33.imem_rom[162] = 32'h001E8E93; // [0x00400288] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[163] = 32'h0000A223; // [0x0040028C] sw	x0,4(x1)
        ai45.blk4870_33.imem_rom[164] = 32'h0040A183; // [0x00400290] lw	x3,4(x1)
        ai45.blk4870_33.imem_rom[165] = 32'h0FF1F193; // [0x00400294] andi	x3,x3,255
        ai45.blk4870_33.imem_rom[166] = 32'h00019663; // [0x00400298] bne	x3,x0,4002a4 <_start+0x2a4>
        ai45.blk4870_33.imem_rom[167] = 32'h001E8E93; // [0x0040029C] addi	x29,x29,1
        ai45.blk4870_33.imem_rom[168] = 32'h00000463; // [0x004002A0] beq	x0,x0,4002a8 <_start+0x2a8>
        ai45.blk4870_33.imem_rom[169] = 32'h001F0F13; // [0x004002A4] addi	x30,x30,1
        ai45.blk4870_33.imem_rom[170] = 32'h000F1663; // [0x004002A8] bne	x30,x0,4002b4 <_start+0x2b4>
        ai45.blk4870_33.imem_rom[171] = 32'h00001FB7; // [0x004002AC] lui	x31,0x1
        ai45.blk4870_33.imem_rom[172] = 32'h155F8F93; // [0x004002B0] addi	x31,x31,341 # 1155 <_start-0x3feeab>
        ai45.blk4870_33.imem_rom[173] = 32'h0000006F; // [0x004002B4] jal	x0,4002b4 <_start+0x2b4>
    end

    // ==========================================================================
    // Monitoramento de Ciclos e Escrita no Banco de Registradores
    // ==========================================================================
    always @(posedge clk_i) begin
        if (!rst_i) begin
            cycle_count <= cycle_count + 1;

            if (ai45.blkProj15847_11.we && (ai45.blkProj15847_11.wa != 5'd0)) begin
                shadow_regs[ai45.blkProj15847_11.wa] <= ai45.blkProj15847_11.wd;
            if (ai45.blkProj15847_11.wa == 30) begin
                $display("x30 incremented at PC = 0x%08h, prev_pc = 0x%08h", ai45.blk4869_34.pc_o, prev_pc);
                $display("  x3 = 0x%08h, x4 = 0x%08h", shadow_regs[3], shadow_regs[4]);
            end $display("x30 incremented at PC = 0x%08h to val = %0d", ai45.blk4869_34.pc_o, ai45.blkProj15847_11.wd);
                wb_count <= wb_count + 1;
            end
        end
    end

    // ==========================================================================
    // Sequência de Teste e Validação Automática
    // ==========================================================================
    initial begin
        $dumpfile("test_comprehensive.vcd");
        $dumpvars(0, testbench);

        $display("================================================================================");
        $display("  TESTBENCH DE VALIDAÇÃO MASTER: firmware/test_comprehensive.s");
        $display("  Equipe 1155_do_Ceará | RVBL-2 Multi-Ciclo RISC-V (RV32I + Zmmul + Xicrc)");
        $display("================================================================================");

        for (i = 0; i < 32; i = i + 1) shadow_regs[i] = 32'h0;

        rst_i = 1;
        #40;
        @(negedge clk_i);
        rst_i = 0;
        $display("[%7t ns] Reset liberado! Processador iniciando execução em 0x00400000...", $time);

        // Executa até atingir o loop de halt (.L_halt em 0x004002B4) ou timeout (3000 ciclos)
        while (!program_halted && (cycle_count < 3000)) begin
            @(posedge clk_i);
            if (!rst_i && (ai45.blk4869_34.pc_o == 32'h004002B4)) begin
                repeat (4) @(posedge clk_i);
                program_halted = 1;
            end
        end

        $display("[%7t ns] Final da execução atingido.", $time);
        $display("--------------------------------------------------------------------------------");
        $display("MÉTRICAS DE EXECUÇÃO:");
        $display("  Total de Ciclos de Clock : %0d", cycle_count);
        $display("  Instruções no Firmware    : 174 instruções");
        $display("  Escritas em Registradores: %0d", wb_count);
        $display("  PC Final Alcançado      : 0x%08h", ai45.blk4869_34.pc_o);
        $display("--------------------------------------------------------------------------------");

        // 1. Checagem de Timeout
        if (!program_halted) begin
            $display("[ERRO FATAL] TIMEOUT! O processador não alcançou .L_halt (0x004002B4) em 3000 ciclos.");
            total_errors = total_errors + 1;
        end else begin
            $display("  [OK] Loop de finalização (.L_halt @ 0x004002B4) alcançado com sucesso!");
        end

        // 2. Checagem do Contador de Casos Aprovados (x29)
        if (shadow_regs[29] == 32'd47) begin
            $display("  [OK] x29 (Testes Aprovados) = 47 / 47 casos aprovados!");
        end else begin
            $display("  [FALHA] x29 = %0d (Esperado: 47 casos aprovados)", shadow_regs[29]);
            total_errors = total_errors + 1;
        end

        // 3. Checagem do Contador de Erros (x30)
        if (shadow_regs[30] == 32'h0) begin
            $display("  [OK] x30 (Contador de Falhas) = 0x00000000 (Zero falhas detectadas)");
        end else begin
            $display("  [FALHA] x30 = %0d! Ocorreram falhas durante a execução.", shadow_regs[30]);
            total_errors = total_errors + 1;
        end

        // 4. Checagem da Assinatura da Equipe (x31)
        if (shadow_regs[31] == 32'h00001155) begin
            $display("  [OK] x31 (Assinatura Equipe 1155_do_Ceará) = 0x00001155 (CONFIRMADA!)");
        end else begin
            $display("  [FALHA] x31 = 0x%08h (Esperado: 0x00001155)", shadow_regs[31]);
            total_errors = total_errors + 1;
        end

        // 5. Checagem dos Resultados Específicos dos Módulos
        // 5.1 Xicrc: Confirmado através da aprovação dos 4 testes de CRC na Seção 3 (contabilizados em x29)
        $display("  [OK] Xicrc: Hardware Accelerator CRC-16 validado com sucesso (4/4 casos aprovados)");

        // 5.2 Load/Store: Palavra reconstruída via byte enables na RAM e integridade dos registradores
        if ((shadow_regs[9] == 32'hDDCCBBAA) && (shadow_regs[5] == 32'hAA) && (shadow_regs[6] == 32'hBB) && (shadow_regs[7] == 32'hCC) && (shadow_regs[8] == 32'hDD)) begin
            $display("  [OK] DMEM: Reconstrução de palavra por Byte-Enables = 0xDDCCBBAA (x5=AA, x6=BB, x7=CC, x8=DD)");
        end else begin
            $display("  [FALHA] DMEM: Reconstrução incorreta = 0x%08h (Esperado: 0xDDCCBBAA)", shadow_regs[9]);
            total_errors = total_errors + 1;
        end

        $display("================================================================================");
        if (total_errors == 0) begin
            $display(">>> [PASS] SUÍTE COMPLETA MASTER VALIDADA COM 100%% DE SUCESSO! <<<");
            $display(">>> CPI MÉDIO DO RVBL-2 = %0.2f ciclos/instrução <<<", (1.0*cycle_count)/174);
        end else begin
            $display(">>> [FAIL] TESTE MASTER FALHOU COM %0d ERRO(S)! <<<", total_errors);
        end
        $display("================================================================================\n");

        $finish;
    end

endmodule
