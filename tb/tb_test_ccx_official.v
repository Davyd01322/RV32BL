`timescale 1ns/1ps

module tb_test_ccx_official;

    reg clk_i;
    reg rst_i;
    reg rx_i;
    wire tx_o;
    wire [7:0] pins_io;

    top ai45 (
        .clk_i   (clk_i),
        .rst_i   (rst_i),
        .rx_i    (rx_i),
        .tx_o    (tx_o),
        .pins_io (pins_io)
    );

    always #10 clk_i = ~clk_i;

    reg [31:0] shadow_regs [0:31];
    integer i;

    always @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            for (i = 0; i < 32; i = i + 1)
                shadow_regs[i] <= 32'h0;
        end else if (ai45.blkProj15847_11.we && (ai45.blkProj15847_11.wa != 5'd0)) begin
            shadow_regs[ai45.blkProj15847_11.wa] <= ai45.blkProj15847_11.wd;
        end
    end

    integer cycle_count;
    reg [31:0] pc_history [0:31];
    integer h_idx;

    initial begin
        clk_i = 0;
        rst_i = 1;
        rx_i  = 1;
        cycle_count = 0;
        h_idx = 0;
        for (i = 0; i < 32; i = i + 1) pc_history[i] = 0;

        $dumpfile("test_ccx_official.vcd");
        $dumpvars(0, tb_test_ccx_official);
        for (i = 0; i < 512; i = i + 1) begin
            ai45.blk4870_33.imem_rom[i] = 32'h00000013;
        end

        ai45.blk4870_33.imem_rom[  0] = 32'h123452B7; // [0x00400000]
        ai45.blk4870_33.imem_rom[  1] = 32'h12345337; // [0x00400004]
        ai45.blk4870_33.imem_rom[  2] = 32'h3E629463; // [0x00400008]
        ai45.blk4870_33.imem_rom[  3] = 32'h00001297; // [0x0040000C]
        ai45.blk4870_33.imem_rom[  4] = 32'h3E028063; // [0x00400010]
        ai45.blk4870_33.imem_rom[  5] = 32'h00A00293; // [0x00400014]
        ai45.blk4870_33.imem_rom[  6] = 32'hFFD28313; // [0x00400018]
        ai45.blk4870_33.imem_rom[  7] = 32'h00700393; // [0x0040001C]
        ai45.blk4870_33.imem_rom[  8] = 32'h3C731863; // [0x00400020]
        ai45.blk4870_33.imem_rom[  9] = 32'h006283B3; // [0x00400024]
        ai45.blk4870_33.imem_rom[ 10] = 32'h01100E13; // [0x00400028]
        ai45.blk4870_33.imem_rom[ 11] = 32'h3DC39263; // [0x0040002C]
        ai45.blk4870_33.imem_rom[ 12] = 32'h405E03B3; // [0x00400030]
        ai45.blk4870_33.imem_rom[ 13] = 32'h3A639E63; // [0x00400034]
        ai45.blk4870_33.imem_rom[ 14] = 32'h0FF00293; // [0x00400038]
        ai45.blk4870_33.imem_rom[ 15] = 32'h0F02C313; // [0x0040003C]
        ai45.blk4870_33.imem_rom[ 16] = 32'h00F00393; // [0x00400040]
        ai45.blk4870_33.imem_rom[ 17] = 32'h3A731663; // [0x00400044]
        ai45.blk4870_33.imem_rom[ 18] = 32'h7002E313; // [0x00400048]
        ai45.blk4870_33.imem_rom[ 19] = 32'h7FF00393; // [0x0040004C]
        ai45.blk4870_33.imem_rom[ 20] = 32'h3A731063; // [0x00400050]
        ai45.blk4870_33.imem_rom[ 21] = 32'h0F02F313; // [0x00400054]
        ai45.blk4870_33.imem_rom[ 22] = 32'h0F000393; // [0x00400058]
        ai45.blk4870_33.imem_rom[ 23] = 32'h38731A63; // [0x0040005C]
        ai45.blk4870_33.imem_rom[ 24] = 32'h0AA00293; // [0x00400060]
        ai45.blk4870_33.imem_rom[ 25] = 32'h05500313; // [0x00400064]
        ai45.blk4870_33.imem_rom[ 26] = 32'h0062C3B3; // [0x00400068]
        ai45.blk4870_33.imem_rom[ 27] = 32'h0FF00E13; // [0x0040006C]
        ai45.blk4870_33.imem_rom[ 28] = 32'h39C39063; // [0x00400070]
        ai45.blk4870_33.imem_rom[ 29] = 32'h0062E3B3; // [0x00400074]
        ai45.blk4870_33.imem_rom[ 30] = 32'h37C39C63; // [0x00400078]
        ai45.blk4870_33.imem_rom[ 31] = 32'h0062F3B3; // [0x0040007C]
        ai45.blk4870_33.imem_rom[ 32] = 32'h36039863; // [0x00400080]
        ai45.blk4870_33.imem_rom[ 33] = 32'h00100293; // [0x00400084]
        ai45.blk4870_33.imem_rom[ 34] = 32'h00429313; // [0x00400088]
        ai45.blk4870_33.imem_rom[ 35] = 32'h01000393; // [0x0040008C]
        ai45.blk4870_33.imem_rom[ 36] = 32'h36731063; // [0x00400090]
        ai45.blk4870_33.imem_rom[ 37] = 32'h0023D313; // [0x00400094]
        ai45.blk4870_33.imem_rom[ 38] = 32'h00400E13; // [0x00400098]
        ai45.blk4870_33.imem_rom[ 39] = 32'h35C31A63; // [0x0040009C]
        ai45.blk4870_33.imem_rom[ 40] = 32'hFF000293; // [0x004000A0]
        ai45.blk4870_33.imem_rom[ 41] = 32'h4022D313; // [0x004000A4]
        ai45.blk4870_33.imem_rom[ 42] = 32'hFFC00393; // [0x004000A8]
        ai45.blk4870_33.imem_rom[ 43] = 32'h34731263; // [0x004000AC]
        ai45.blk4870_33.imem_rom[ 44] = 32'h00100293; // [0x004000B0]
        ai45.blk4870_33.imem_rom[ 45] = 32'h00400313; // [0x004000B4]
        ai45.blk4870_33.imem_rom[ 46] = 32'h006293B3; // [0x004000B8]
        ai45.blk4870_33.imem_rom[ 47] = 32'h01000E13; // [0x004000BC]
        ai45.blk4870_33.imem_rom[ 48] = 32'h33C39863; // [0x004000C0]
        ai45.blk4870_33.imem_rom[ 49] = 32'h00200313; // [0x004000C4]
        ai45.blk4870_33.imem_rom[ 50] = 32'h006E53B3; // [0x004000C8]
        ai45.blk4870_33.imem_rom[ 51] = 32'h00400E93; // [0x004000CC]
        ai45.blk4870_33.imem_rom[ 52] = 32'h33D39063; // [0x004000D0]
        ai45.blk4870_33.imem_rom[ 53] = 32'hFF000293; // [0x004000D4]
        ai45.blk4870_33.imem_rom[ 54] = 32'h4062D3B3; // [0x004000D8]
        ai45.blk4870_33.imem_rom[ 55] = 32'hFFC00E93; // [0x004000DC]
        ai45.blk4870_33.imem_rom[ 56] = 32'h31D39863; // [0x004000E0]
        ai45.blk4870_33.imem_rom[ 57] = 32'h00A00293; // [0x004000E4]
        ai45.blk4870_33.imem_rom[ 58] = 32'h0142A313; // [0x004000E8]
        ai45.blk4870_33.imem_rom[ 59] = 32'h00100393; // [0x004000EC]
        ai45.blk4870_33.imem_rom[ 60] = 32'h30731063; // [0x004000F0]
        ai45.blk4870_33.imem_rom[ 61] = 32'hFF600293; // [0x004000F4]
        ai45.blk4870_33.imem_rom[ 62] = 32'h0142B313; // [0x004000F8]
        ai45.blk4870_33.imem_rom[ 63] = 32'h2E031A63; // [0x004000FC]
        ai45.blk4870_33.imem_rom[ 64] = 32'h00A00293; // [0x00400100]
        ai45.blk4870_33.imem_rom[ 65] = 32'h01400313; // [0x00400104]
        ai45.blk4870_33.imem_rom[ 66] = 32'h0062A3B3; // [0x00400108]
        ai45.blk4870_33.imem_rom[ 67] = 32'h00100E13; // [0x0040010C]
        ai45.blk4870_33.imem_rom[ 68] = 32'h2FC39063; // [0x00400110]
        ai45.blk4870_33.imem_rom[ 69] = 32'h005333B3; // [0x00400114]
        ai45.blk4870_33.imem_rom[ 70] = 32'h2C039C63; // [0x00400118]
        ai45.blk4870_33.imem_rom[ 71] = 32'h0FC10417; // [0x0040011C]
        ai45.blk4870_33.imem_rom[ 72] = 32'hEE440413; // [0x00400120]
        ai45.blk4870_33.imem_rom[ 73] = 32'h12345337; // [0x00400124]
        ai45.blk4870_33.imem_rom[ 74] = 32'h67830313; // [0x00400128]
        ai45.blk4870_33.imem_rom[ 75] = 32'h00642023; // [0x0040012C]
        ai45.blk4870_33.imem_rom[ 76] = 32'h0000B3B7; // [0x00400130]
        ai45.blk4870_33.imem_rom[ 77] = 32'hABB38393; // [0x00400134]
        ai45.blk4870_33.imem_rom[ 78] = 32'h00741223; // [0x00400138]
        ai45.blk4870_33.imem_rom[ 79] = 32'h0CC00E13; // [0x0040013C]
        ai45.blk4870_33.imem_rom[ 80] = 32'h01C40423; // [0x00400140]
        ai45.blk4870_33.imem_rom[ 81] = 32'h00042E83; // [0x00400144]
        ai45.blk4870_33.imem_rom[ 82] = 32'h2A6E9463; // [0x00400148]
        ai45.blk4870_33.imem_rom[ 83] = 32'h00441F03; // [0x0040014C]
        ai45.blk4870_33.imem_rom[ 84] = 32'hFFFFBFB7; // [0x00400150]
        ai45.blk4870_33.imem_rom[ 85] = 32'hABBF8F93; // [0x00400154]
        ai45.blk4870_33.imem_rom[ 86] = 32'h29FF1C63; // [0x00400158]
        ai45.blk4870_33.imem_rom[ 87] = 32'h00445F03; // [0x0040015C]
        ai45.blk4870_33.imem_rom[ 88] = 32'h0000BFB7; // [0x00400160]
        ai45.blk4870_33.imem_rom[ 89] = 32'hABBF8F93; // [0x00400164]
        ai45.blk4870_33.imem_rom[ 90] = 32'h29FF1463; // [0x00400168]
        ai45.blk4870_33.imem_rom[ 91] = 32'h00840F03; // [0x0040016C]
        ai45.blk4870_33.imem_rom[ 92] = 32'hFCC00F93; // [0x00400170]
        ai45.blk4870_33.imem_rom[ 93] = 32'h27FF1E63; // [0x00400174]
        ai45.blk4870_33.imem_rom[ 94] = 32'h00844F03; // [0x00400178]
        ai45.blk4870_33.imem_rom[ 95] = 32'h0CC00F93; // [0x0040017C]
        ai45.blk4870_33.imem_rom[ 96] = 32'h27FF1863; // [0x00400180]
        ai45.blk4870_33.imem_rom[ 97] = 32'h00500293; // [0x00400184]
        ai45.blk4870_33.imem_rom[ 98] = 32'h00A00313; // [0x00400188]
        ai45.blk4870_33.imem_rom[ 99] = 32'h00500393; // [0x0040018C]
        ai45.blk4870_33.imem_rom[100] = 32'hFF600E13; // [0x00400190]
        ai45.blk4870_33.imem_rom[101] = 32'hFF600E93; // [0x00400194]
        ai45.blk4870_33.imem_rom[102] = 32'h00728463; // [0x00400198]
        ai45.blk4870_33.imem_rom[103] = 32'h2540006F; // [0x0040019C]
        ai45.blk4870_33.imem_rom[104] = 32'h01DE0463; // [0x004001A0]
        ai45.blk4870_33.imem_rom[105] = 32'h24C0006F; // [0x004001A4]
        ai45.blk4870_33.imem_rom[106] = 32'h00629463; // [0x004001A8]
        ai45.blk4870_33.imem_rom[107] = 32'h2440006F; // [0x004001AC]
        ai45.blk4870_33.imem_rom[108] = 32'h01C29463; // [0x004001B0]
        ai45.blk4870_33.imem_rom[109] = 32'h23C0006F; // [0x004001B4]
        ai45.blk4870_33.imem_rom[110] = 32'h0062C463; // [0x004001B8]
        ai45.blk4870_33.imem_rom[111] = 32'h2340006F; // [0x004001BC]
        ai45.blk4870_33.imem_rom[112] = 32'h005E4463; // [0x004001C0]
        ai45.blk4870_33.imem_rom[113] = 32'h22C0006F; // [0x004001C4]
        ai45.blk4870_33.imem_rom[114] = 32'h00535463; // [0x004001C8]
        ai45.blk4870_33.imem_rom[115] = 32'h2240006F; // [0x004001CC]
        ai45.blk4870_33.imem_rom[116] = 32'h01C2D463; // [0x004001D0]
        ai45.blk4870_33.imem_rom[117] = 32'h21C0006F; // [0x004001D4]
        ai45.blk4870_33.imem_rom[118] = 32'h0062E463; // [0x004001D8]
        ai45.blk4870_33.imem_rom[119] = 32'h2140006F; // [0x004001DC]
        ai45.blk4870_33.imem_rom[120] = 32'h01C2E463; // [0x004001E0]
        ai45.blk4870_33.imem_rom[121] = 32'h20C0006F; // [0x004001E4]
        ai45.blk4870_33.imem_rom[122] = 32'h00537463; // [0x004001E8]
        ai45.blk4870_33.imem_rom[123] = 32'h2040006F; // [0x004001EC]
        ai45.blk4870_33.imem_rom[124] = 32'h005E7463; // [0x004001F0]
        ai45.blk4870_33.imem_rom[125] = 32'h1FC0006F; // [0x004001F4]
        ai45.blk4870_33.imem_rom[126] = 32'h00800F6F; // [0x004001F8]
        ai45.blk4870_33.imem_rom[127] = 32'h1F40006F; // [0x004001FC]
        ai45.blk4870_33.imem_rom[128] = 32'h00000F97; // [0x00400200]
        ai45.blk4870_33.imem_rom[129] = 32'h010F8F93; // [0x00400204]
        ai45.blk4870_33.imem_rom[130] = 32'h000F8067; // [0x00400208]
        ai45.blk4870_33.imem_rom[131] = 32'h1E40006F; // [0x0040020C]
        ai45.blk4870_33.imem_rom[132] = 32'h00100013; // [0x00400210]
        ai45.blk4870_33.imem_rom[133] = 32'h1C001E63; // [0x00400214]
        ai45.blk4870_33.imem_rom[134] = 32'hDEADC2B7; // [0x00400218]
        ai45.blk4870_33.imem_rom[135] = 32'hEEF28293; // [0x0040021C]
        ai45.blk4870_33.imem_rom[136] = 32'h00028313; // [0x00400220]
        ai45.blk4870_33.imem_rom[137] = 32'h00030393; // [0x00400224]
        ai45.blk4870_33.imem_rom[138] = 32'h00038F93; // [0x00400228]
        ai45.blk4870_33.imem_rom[139] = 32'hDEADC2B7; // [0x0040022C]
        ai45.blk4870_33.imem_rom[140] = 32'hEEF28293; // [0x00400230]
        ai45.blk4870_33.imem_rom[141] = 32'h1A5F9E63; // [0x00400234]
        ai45.blk4870_33.imem_rom[142] = 32'h000185B7; // [0x00400238]
        ai45.blk4870_33.imem_rom[143] = 32'h6A058593; // [0x0040023C]
        ai45.blk4870_33.imem_rom[144] = 32'h00200613; // [0x00400240]
        ai45.blk4870_33.imem_rom[145] = 32'hEE6B36B7; // [0x00400244]
        ai45.blk4870_33.imem_rom[146] = 32'h80068693; // [0x00400248]
        ai45.blk4870_33.imem_rom[147] = 32'h000312B7; // [0x0040024C]
        ai45.blk4870_33.imem_rom[148] = 32'hD4028293; // [0x00400250]
        ai45.blk4870_33.imem_rom[149] = 32'hDCD65337; // [0x00400254]
        ai45.blk4870_33.imem_rom[150] = 32'hFFF00393; // [0x00400258]
        ai45.blk4870_33.imem_rom[151] = 32'h00100E13; // [0x0040025C]
        ai45.blk4870_33.imem_rom[152] = 32'h02C58533; // [0x00400260]
        ai45.blk4870_33.imem_rom[153] = 32'h18551663; // [0x00400264]
        ai45.blk4870_33.imem_rom[154] = 32'h02C68533; // [0x00400268]
        ai45.blk4870_33.imem_rom[155] = 32'h18651263; // [0x0040026C]
        ai45.blk4870_33.imem_rom[156] = 32'h02C59533; // [0x00400270]
        ai45.blk4870_33.imem_rom[157] = 32'h16051E63; // [0x00400274]
        ai45.blk4870_33.imem_rom[158] = 32'h02C69533; // [0x00400278]
        ai45.blk4870_33.imem_rom[159] = 32'h16751A63; // [0x0040027C]
        ai45.blk4870_33.imem_rom[160] = 32'h02C6B533; // [0x00400280]
        ai45.blk4870_33.imem_rom[161] = 32'h17C51663; // [0x00400284]
        ai45.blk4870_33.imem_rom[162] = 32'h02C6A533; // [0x00400288]
        ai45.blk4870_33.imem_rom[163] = 32'h16751263; // [0x0040028C]
        ai45.blk4870_33.imem_rom[164] = 32'h02D62533; // [0x00400290]
        ai45.blk4870_33.imem_rom[165] = 32'h15C51E63; // [0x00400294]
        ai45.blk4870_33.imem_rom[166] = 32'h000028B7; // [0x00400298]
        ai45.blk4870_33.imem_rom[167] = 32'hE8288893; // [0x0040029C]
        ai45.blk4870_33.imem_rom[168] = 32'h00010437; // [0x004002A0]
        ai45.blk4870_33.imem_rom[169] = 32'hFFF40413; // [0x004002A4]
        ai45.blk4870_33.imem_rom[170] = 32'h01200493; // [0x004002A8]
        ai45.blk4870_33.imem_rom[171] = 32'h03400913; // [0x004002AC]
        ai45.blk4870_33.imem_rom[172] = 32'h05600993; // [0x004002B0]
        ai45.blk4870_33.imem_rom[173] = 32'h07800A13; // [0x004002B4]
        ai45.blk4870_33.imem_rom[174] = 32'h09000A93; // [0x004002B8]
        ai45.blk4870_33.imem_rom[175] = 32'h0AB00B13; // [0x004002BC]
        ai45.blk4870_33.imem_rom[176] = 32'h0CD00B93; // [0x004002C0]
        ai45.blk4870_33.imem_rom[177] = 32'h0EF00C13; // [0x004002C4]
        ai45.blk4870_33.imem_rom[178] = 32'h80848433; // [0x004002C8]
        ai45.blk4870_33.imem_rom[179] = 32'h80890433; // [0x004002CC]
        ai45.blk4870_33.imem_rom[180] = 32'h80898433; // [0x004002D0]
        ai45.blk4870_33.imem_rom[181] = 32'h808A0433; // [0x004002D4]
        ai45.blk4870_33.imem_rom[182] = 32'h808A8433; // [0x004002D8]
        ai45.blk4870_33.imem_rom[183] = 32'h808B0433; // [0x004002DC]
        ai45.blk4870_33.imem_rom[184] = 32'h808B8433; // [0x004002E0]
        ai45.blk4870_33.imem_rom[185] = 32'h808C0433; // [0x004002E4]
        ai45.blk4870_33.imem_rom[186] = 32'h11141463; // [0x004002E8]
        ai45.blk4870_33.imem_rom[187] = 32'h000102B7; // [0x004002EC]
        ai45.blk4870_33.imem_rom[188] = 32'hFFF28293; // [0x004002F0]
        ai45.blk4870_33.imem_rom[189] = 32'h00001337; // [0x004002F4]
        ai45.blk4870_33.imem_rom[190] = 32'h23430313; // [0x004002F8]
        ai45.blk4870_33.imem_rom[191] = 32'h000053B7; // [0x004002FC]
        ai45.blk4870_33.imem_rom[192] = 32'h67838393; // [0x00400300]
        ai45.blk4870_33.imem_rom[193] = 32'h00009E37; // [0x00400304]
        ai45.blk4870_33.imem_rom[194] = 32'h0ABE0E13; // [0x00400308]
        ai45.blk4870_33.imem_rom[195] = 32'h0000DEB7; // [0x0040030C]
        ai45.blk4870_33.imem_rom[196] = 32'hDEFE8E93; // [0x00400310]
        ai45.blk4870_33.imem_rom[197] = 32'h805312B3; // [0x00400314]
        ai45.blk4870_33.imem_rom[198] = 32'h805392B3; // [0x00400318]
        ai45.blk4870_33.imem_rom[199] = 32'h805E12B3; // [0x0040031C]
        ai45.blk4870_33.imem_rom[200] = 32'h805E92B3; // [0x00400320]
        ai45.blk4870_33.imem_rom[201] = 32'h0D129663; // [0x00400324]
        ai45.blk4870_33.imem_rom[202] = 32'h00010537; // [0x00400328]
        ai45.blk4870_33.imem_rom[203] = 32'hFFF50513; // [0x0040032C]
        ai45.blk4870_33.imem_rom[204] = 32'h123455B7; // [0x00400330]
        ai45.blk4870_33.imem_rom[205] = 32'h67858593; // [0x00400334]
        ai45.blk4870_33.imem_rom[206] = 32'h90ABD637; // [0x00400338]
        ai45.blk4870_33.imem_rom[207] = 32'hDEF60613; // [0x0040033C]
        ai45.blk4870_33.imem_rom[208] = 32'h80A5A533; // [0x00400340]
        ai45.blk4870_33.imem_rom[209] = 32'h80A62533; // [0x00400344]
        ai45.blk4870_33.imem_rom[210] = 32'h0B151463; // [0x00400348]
        ai45.blk4870_33.imem_rom[211] = 32'h00000297; // [0x0040034C]
        ai45.blk4870_33.imem_rom[212] = 32'h0AC28293; // [0x00400350]
        ai45.blk4870_33.imem_rom[213] = 32'h0002A303; // [0x00400354]
        ai45.blk4870_33.imem_rom[214] = 32'h0042A383; // [0x00400358]
        ai45.blk4870_33.imem_rom[215] = 32'h00010537; // [0x0040035C]
        ai45.blk4870_33.imem_rom[216] = 32'hFFF50513; // [0x00400360]
        ai45.blk4870_33.imem_rom[217] = 32'h80A32533; // [0x00400364]
        ai45.blk4870_33.imem_rom[218] = 32'h80A3A533; // [0x00400368]
        ai45.blk4870_33.imem_rom[219] = 32'h000028B7; // [0x0040036C]
        ai45.blk4870_33.imem_rom[220] = 32'hE8288893; // [0x00400370]
        ai45.blk4870_33.imem_rom[221] = 32'h07151E63; // [0x00400374]
        ai45.blk4870_33.imem_rom[222] = 32'h01400293; // [0x00400378]
        ai45.blk4870_33.imem_rom[223] = 32'h00A00313; // [0x0040037C]
        ai45.blk4870_33.imem_rom[224] = 32'h006283B3; // [0x00400380]
        ai45.blk4870_33.imem_rom[225] = 32'h40628E33; // [0x00400384]
        ai45.blk4870_33.imem_rom[226] = 32'h03C38EB3; // [0x00400388]
        ai45.blk4870_33.imem_rom[227] = 32'h12C00F13; // [0x0040038C]
        ai45.blk4870_33.imem_rom[228] = 32'h07EE9063; // [0x00400390]
        ai45.blk4870_33.imem_rom[229] = 32'h00000297; // [0x00400394]
        ai45.blk4870_33.imem_rom[230] = 32'h06C28293; // [0x00400398]
        ai45.blk4870_33.imem_rom[231] = 32'h0FC10317; // [0x0040039C]
        ai45.blk4870_33.imem_rom[232] = 32'hC7430313; // [0x004003A0]
        ai45.blk4870_33.imem_rom[233] = 32'h00300393; // [0x004003A4]
        ai45.blk4870_33.imem_rom[234] = 32'h0002AE03; // [0x004003A8]
        ai45.blk4870_33.imem_rom[235] = 32'h01C32023; // [0x004003AC]
        ai45.blk4870_33.imem_rom[236] = 32'h00428293; // [0x004003B0]
        ai45.blk4870_33.imem_rom[237] = 32'h00430313; // [0x004003B4]
        ai45.blk4870_33.imem_rom[238] = 32'hFFF38393; // [0x004003B8]
        ai45.blk4870_33.imem_rom[239] = 32'hFE0396E3; // [0x004003BC]
        ai45.blk4870_33.imem_rom[240] = 32'h0FC10317; // [0x004003C0]
        ai45.blk4870_33.imem_rom[241] = 32'hC5030313; // [0x004003C4]
        ai45.blk4870_33.imem_rom[242] = 32'h00032E03; // [0x004003C8]
        ai45.blk4870_33.imem_rom[243] = 32'h11111EB7; // [0x004003CC]
        ai45.blk4870_33.imem_rom[244] = 32'h111E8E93; // [0x004003D0]
        ai45.blk4870_33.imem_rom[245] = 32'h01DE1E63; // [0x004003D4]
        ai45.blk4870_33.imem_rom[246] = 32'h00832E03; // [0x004003D8]
        ai45.blk4870_33.imem_rom[247] = 32'h33333EB7; // [0x004003DC]
        ai45.blk4870_33.imem_rom[248] = 32'h333E8E93; // [0x004003E0]
        ai45.blk4870_33.imem_rom[249] = 32'h01DE1663; // [0x004003E4]
        ai45.blk4870_33.imem_rom[250] = 32'h00000213; // [0x004003E8]
        ai45.blk4870_33.imem_rom[251] = 32'h0000006F; // [0x004003EC]
        ai45.blk4870_33.imem_rom[252] = 32'hFFF00213; // [0x004003F0]
        ai45.blk4870_33.imem_rom[253] = 32'h0000006F; // [0x004003F4]
        ai45.blk4870_33.imem_rom[254] = 32'h12345678; // [0x004003F8]
        ai45.blk4870_33.imem_rom[255] = 32'h90ABCDEF; // [0x004003FC]
        ai45.blk4870_33.imem_rom[256] = 32'h11111111; // [0x00400400]
        ai45.blk4870_33.imem_rom[257] = 32'h22222222; // [0x00400404]
        ai45.blk4870_33.imem_rom[258] = 32'h33333333; // [0x00400408]

        #100;
        @(negedge clk_i);
        rst_i = 0;
        $display("[%7t ns] Reset liberado! Processador iniciando execucao em 0x00400000...", $time);

        while (cycle_count < 3000) begin
            @(posedge clk_i);
            cycle_count = cycle_count + 1;

            if (ai45.blkProj15849_12.state_o == 3'd0) begin
                pc_history[h_idx % 32] = ai45.blk4869_34.pc_o;
                h_idx = h_idx + 1;
            end

            if (ai45.blk4869_34.pc_o == 32'h004003EC) begin
                #100;
                $display("\n[%7t ns] SUCESSO! Processador atingiu all_good @ 0x004003EC!", $time);
                $display("  Ciclos: %0d | x4: 0x%08h", cycle_count, shadow_regs[4]);
                if (shadow_regs[4] == 32'h00000000) begin
                    $display(">>> [PASS] RESULTADO: APROVACAO COM SUCESSO TOTAL NO FIRMWARE OFICIAL! <<<\n");
                end else begin
                    $display(">>> [FAIL] x4 != 0! <<<\n");
                end
                $finish;
            end

            if (ai45.blk4869_34.pc_o == 32'h004003F4) begin
                #100;
                $display("\n[%7t ns] [ERRO FATAL] O processador saltou para o tratador de erro @ 0x004003F4!", $time);
                $display("  Registrador x4 : 0x%08h", shadow_regs[4]);
                $display("\n[ULTIMOS PCs EXECUTADOS ANTES DO ERRO]:");
                for (i = 0; i < 16; i = i + 1) begin
                    $display("  PC [- %0d] = 0x%08h", 16 - i, pc_history[(h_idx - 16 + i) % 32]);
                end
                $display("\n[DUMP DOS REGISTRADORES NO ERRO]:");
                for (i = 0; i < 32; i = i + 1) begin
                    $display("  x%0d = 0x%08h", i, shadow_regs[i]);
                end
                $display(">>> [FAIL] O FIRMWARE OFICIAL FALHOU! <<<\n");
                $finish;
            end
        end

        $display("\n[TIMEOUT] 3000 ciclos atingidos.");
        $finish;
    end

endmodule
