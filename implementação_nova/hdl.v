

//  ---------- INLCUDED BLOCK: MUX4_32  ---------- 
module MUX4_32 (
  input [31:0] A, B, C, D,
  input [1:0] S,
  output reg [31:0] Z
);
  always @(*) begin
    case (S)
      2'b00: Z <= A;
      2'b01: Z <= B;
      2'b10: Z <= C;
      2'b11: Z <= D;
    endcase
  end
endmodule



//  ---------- INLCUDED BLOCK: MUX2_32  ---------- 
module MUX2_32 (
  input [31:0] A, 
  input [31:0] B, 
  input S, 
  output [31:0] Z
);
  assign Z = (S) ? B : A;
endmodule



//  ---------- INLCUDED BLOCK: rvbl2_memory_subsystem  ---------- 
`timescale 1ns/1ps

module rvbl2_memory_subsystem #(
    parameter ROM_WORDS = 512,
    parameter RAM_WORDS = 64
) (
    input  wire        clk,
    input  wire        rst,

    input  wire [31:0] pc_i,
    input  wire [31:0] alu_addr_i,
    input  wire [31:0] store_data_i,
    input  wire [2:0]  funct3_i,
    input  wire        mem_read_i,
    input  wire        mem_write_i,
    input  wire [2:0]  state_i,

    output wire [31:0] instr_o,
    output wire [31:0] load_result_o,

    input  wire [7:0]  pins_i,
    output wire [7:0]  pins_o,
    output wire [7:0]  pins_oe
);

    localparam S_MEMORY = 3'd3;

    wire [8:0] rom_fetch_idx = pc_i[10:2];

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

    // =========================================================================
    // 1. MEMÓRIA DE INSTRUÇÕES (IMEM / ROM - Base: 0x00400000)
    // =========================================================================
`ifdef SYNTHESIS
    // ROM combinacional garantida para Yosys/OpenLane (Firmware Oficial CCX)
    function [31:0] rom_lookup;
        input [8:0] idx;
        begin
            case (idx)
                9'd0:   rom_lookup = 32'h123452B7;
                9'd1:   rom_lookup = 32'h12345337;
                9'd2:   rom_lookup = 32'h3E629463;
                9'd3:   rom_lookup = 32'h00001297;
                9'd4:   rom_lookup = 32'h3E028063;
                9'd5:   rom_lookup = 32'h00A00293;
                9'd6:   rom_lookup = 32'hFFD28313;
                9'd7:   rom_lookup = 32'h00700393;
                9'd8:   rom_lookup = 32'h3C731863;
                9'd9:   rom_lookup = 32'h006283B3;
                9'd10:  rom_lookup = 32'h01100E13;
                9'd11:  rom_lookup = 32'h3DC39263;
                9'd12:  rom_lookup = 32'h405E03B3;
                9'd13:  rom_lookup = 32'h3A639E63;
                9'd14:  rom_lookup = 32'h0FF00293;
                9'd15:  rom_lookup = 32'h0F02C313;
                9'd16:  rom_lookup = 32'h00F00393;
                9'd17:  rom_lookup = 32'h3A731663;
                9'd18:  rom_lookup = 32'h7002E313;
                9'd19:  rom_lookup = 32'h7FF00393;
                9'd20:  rom_lookup = 32'h3A731063;
                9'd21:  rom_lookup = 32'h0F02F313;
                9'd22:  rom_lookup = 32'h0F000393;
                9'd23:  rom_lookup = 32'h38731A63;
                9'd24:  rom_lookup = 32'h0AA00293;
                9'd25:  rom_lookup = 32'h05500313;
                9'd26:  rom_lookup = 32'h0062C3B3;
                9'd27:  rom_lookup = 32'h0FF00E13;
                9'd28:  rom_lookup = 32'h39C39063;
                9'd29:  rom_lookup = 32'h0062E3B3;
                9'd30:  rom_lookup = 32'h37C39C63;
                9'd31:  rom_lookup = 32'h0062F3B3;
                9'd32:  rom_lookup = 32'h36039863;
                9'd33:  rom_lookup = 32'h00100293;
                9'd34:  rom_lookup = 32'h00429313;
                9'd35:  rom_lookup = 32'h01000393;
                9'd36:  rom_lookup = 32'h36731063;
                9'd37:  rom_lookup = 32'h0023D313;
                9'd38:  rom_lookup = 32'h00400E13;
                9'd39:  rom_lookup = 32'h35C31A63;
                9'd40:  rom_lookup = 32'hFF000293;
                9'd41:  rom_lookup = 32'h4022D313;
                9'd42:  rom_lookup = 32'hFFC00393;
                9'd43:  rom_lookup = 32'h34731263;
                9'd44:  rom_lookup = 32'h00100293;
                9'd45:  rom_lookup = 32'h00400313;
                9'd46:  rom_lookup = 32'h006293B3;
                9'd47:  rom_lookup = 32'h01000E13;
                9'd48:  rom_lookup = 32'h33C39863;
                9'd49:  rom_lookup = 32'h00200313;
                9'd50:  rom_lookup = 32'h006E53B3;
                9'd51:  rom_lookup = 32'h00400E93;
                9'd52:  rom_lookup = 32'h33D39063;
                9'd53:  rom_lookup = 32'hFF000293;
                9'd54:  rom_lookup = 32'h4062D3B3;
                9'd55:  rom_lookup = 32'hFFC00E93;
                9'd56:  rom_lookup = 32'h31D39863;
                9'd57:  rom_lookup = 32'h00A00293;
                9'd58:  rom_lookup = 32'h0142A313;
                9'd59:  rom_lookup = 32'h00100393;
                9'd60:  rom_lookup = 32'h30731063;
                9'd61:  rom_lookup = 32'hFF600293;
                9'd62:  rom_lookup = 32'h0142B313;
                9'd63:  rom_lookup = 32'h2E031A63;
                9'd64:  rom_lookup = 32'h00A00293;
                9'd65:  rom_lookup = 32'h01400313;
                9'd66:  rom_lookup = 32'h0062A3B3;
                9'd67:  rom_lookup = 32'h00100E13;
                9'd68:  rom_lookup = 32'h2FC39063;
                9'd69:  rom_lookup = 32'h005333B3;
                9'd70:  rom_lookup = 32'h2C039C63;
                9'd71:  rom_lookup = 32'h0FC10417;
                9'd72:  rom_lookup = 32'hEE440413;
                9'd73:  rom_lookup = 32'h12345337;
                9'd74:  rom_lookup = 32'h67830313;
                9'd75:  rom_lookup = 32'h00642023;
                9'd76:  rom_lookup = 32'h0000B3B7;
                9'd77:  rom_lookup = 32'hABB38393;
                9'd78:  rom_lookup = 32'h00741223;
                9'd79:  rom_lookup = 32'h0CC00E13;
                9'd80:  rom_lookup = 32'h01C40423;
                9'd81:  rom_lookup = 32'h00042E83;
                9'd82:  rom_lookup = 32'h2A6E9463;
                9'd83:  rom_lookup = 32'h00441F03;
                9'd84:  rom_lookup = 32'hFFFFBFB7;
                9'd85:  rom_lookup = 32'hABBF8F93;
                9'd86:  rom_lookup = 32'h29FF1C63;
                9'd87:  rom_lookup = 32'h00445F03;
                9'd88:  rom_lookup = 32'h0000BFB7;
                9'd89:  rom_lookup = 32'hABBF8F93;
                9'd90:  rom_lookup = 32'h29FF1463;
                9'd91:  rom_lookup = 32'h00840F03;
                9'd92:  rom_lookup = 32'hFCC00F93;
                9'd93:  rom_lookup = 32'h27FF1E63;
                9'd94:  rom_lookup = 32'h00844F03;
                9'd95:  rom_lookup = 32'h0CC00F93;
                9'd96:  rom_lookup = 32'h27FF1863;
                9'd97:  rom_lookup = 32'h00500293;
                9'd98:  rom_lookup = 32'h00A00313;
                9'd99:  rom_lookup = 32'h00500393;
                9'd100: rom_lookup = 32'hFF600E13;
                9'd101: rom_lookup = 32'hFF600E93;
                9'd102: rom_lookup = 32'h00728463;
                9'd103: rom_lookup = 32'h2540006F;
                9'd104: rom_lookup = 32'h01DE0463;
                9'd105: rom_lookup = 32'h24C0006F;
                9'd106: rom_lookup = 32'h00629463;
                9'd107: rom_lookup = 32'h2440006F;
                9'd108: rom_lookup = 32'h01C29463;
                9'd109: rom_lookup = 32'h23C0006F;
                9'd110: rom_lookup = 32'h0062C463;
                9'd111: rom_lookup = 32'h2340006F;
                9'd112: rom_lookup = 32'h005E4463;
                9'd113: rom_lookup = 32'h22C0006F;
                9'd114: rom_lookup = 32'h00535463;
                9'd115: rom_lookup = 32'h2240006F;
                9'd116: rom_lookup = 32'h01C2D463;
                9'd117: rom_lookup = 32'h21C0006F;
                9'd118: rom_lookup = 32'h0062E463;
                9'd119: rom_lookup = 32'h2140006F;
                9'd120: rom_lookup = 32'h01C2E463;
                9'd121: rom_lookup = 32'h20C0006F;
                9'd122: rom_lookup = 32'h00537463;
                9'd123: rom_lookup = 32'h2040006F;
                9'd124: rom_lookup = 32'h005E7463;
                9'd125: rom_lookup = 32'h1FC0006F;
                9'd126: rom_lookup = 32'h00800F6F;
                9'd127: rom_lookup = 32'h1F40006F;
                9'd128: rom_lookup = 32'h00000F97;
                9'd129: rom_lookup = 32'h010F8F93;
                9'd130: rom_lookup = 32'h000F8067;
                9'd131: rom_lookup = 32'h1E40006F;
                9'd132: rom_lookup = 32'h00100013;
                9'd133: rom_lookup = 32'h1C001E63;
                9'd134: rom_lookup = 32'hDEADC2B7;
                9'd135: rom_lookup = 32'hEEF28293;
                9'd136: rom_lookup = 32'h00028313;
                9'd137: rom_lookup = 32'h00030393;
                9'd138: rom_lookup = 32'h00038F93;
                9'd139: rom_lookup = 32'hDEADC2B7;
                9'd140: rom_lookup = 32'hEEF28293;
                9'd141: rom_lookup = 32'h1A5F9E63;
                9'd142: rom_lookup = 32'h000185B7;
                9'd143: rom_lookup = 32'h6A058593;
                9'd144: rom_lookup = 32'h00200613;
                9'd145: rom_lookup = 32'hEE6B36B7;
                9'd146: rom_lookup = 32'h80068693;
                9'd147: rom_lookup = 32'h000312B7;
                9'd148: rom_lookup = 32'hD4028293;
                9'd149: rom_lookup = 32'hDCD65337;
                9'd150: rom_lookup = 32'hFFF00393;
                9'd151: rom_lookup = 32'h00100E13;
                9'd152: rom_lookup = 32'h02C58533;
                9'd153: rom_lookup = 32'h18551663;
                9'd154: rom_lookup = 32'h02C68533;
                9'd155: rom_lookup = 32'h18651263;
                9'd156: rom_lookup = 32'h02C59533;
                9'd157: rom_lookup = 32'h16051E63;
                9'd158: rom_lookup = 32'h02C69533;
                9'd159: rom_lookup = 32'h16751A63;
                9'd160: rom_lookup = 32'h02C6B533;
                9'd161: rom_lookup = 32'h17C51663;
                9'd162: rom_lookup = 32'h02C6A533;
                9'd163: rom_lookup = 32'h16751263;
                9'd164: rom_lookup = 32'h02D62533;
                9'd165: rom_lookup = 32'h15C51E63;
                9'd166: rom_lookup = 32'h000028B7;
                9'd167: rom_lookup = 32'hE8288893;
                9'd168: rom_lookup = 32'h00010437;
                9'd169: rom_lookup = 32'hFFF40413;
                9'd170: rom_lookup = 32'h01200493;
                9'd171: rom_lookup = 32'h03400913;
                9'd172: rom_lookup = 32'h05600993;
                9'd173: rom_lookup = 32'h07800A13;
                9'd174: rom_lookup = 32'h09000A93;
                9'd175: rom_lookup = 32'h0AB00B13;
                9'd176: rom_lookup = 32'h0CD00B93;
                9'd177: rom_lookup = 32'h0EF00C13;
                9'd178: rom_lookup = 32'h80848433;
                9'd179: rom_lookup = 32'h80890433;
                9'd180: rom_lookup = 32'h80898433;
                9'd181: rom_lookup = 32'h808A0433;
                9'd182: rom_lookup = 32'h808A8433;
                9'd183: rom_lookup = 32'h808B0433;
                9'd184: rom_lookup = 32'h808B8433;
                9'd185: rom_lookup = 32'h808C0433;
                9'd186: rom_lookup = 32'h11141463;
                9'd187: rom_lookup = 32'h000102B7;
                9'd188: rom_lookup = 32'hFFF28293;
                9'd189: rom_lookup = 32'h00001337;
                9'd190: rom_lookup = 32'h23430313;
                9'd191: rom_lookup = 32'h000053B7;
                9'd192: rom_lookup = 32'h67838393;
                9'd193: rom_lookup = 32'h00009E37;
                9'd194: rom_lookup = 32'h0ABE0E13;
                9'd195: rom_lookup = 32'h0000DEB7;
                9'd196: rom_lookup = 32'hDEFE8E93;
                9'd197: rom_lookup = 32'h805312B3;
                9'd198: rom_lookup = 32'h805392B3;
                9'd199: rom_lookup = 32'h805E12B3;
                9'd200: rom_lookup = 32'h805E92B3;
                9'd201: rom_lookup = 32'h0D129663;
                9'd202: rom_lookup = 32'h00010537;
                9'd203: rom_lookup = 32'hFFF50513;
                9'd204: rom_lookup = 32'h123455B7;
                9'd205: rom_lookup = 32'h67858593;
                9'd206: rom_lookup = 32'h90ABD637;
                9'd207: rom_lookup = 32'hDEF60613;
                9'd208: rom_lookup = 32'h80A5A533;
                9'd209: rom_lookup = 32'h80A62533;
                9'd210: rom_lookup = 32'h0B151463;
                9'd211: rom_lookup = 32'h00000297;
                9'd212: rom_lookup = 32'h0AC28293;
                9'd213: rom_lookup = 32'h0002A303;
                9'd214: rom_lookup = 32'h0042A383;
                9'd215: rom_lookup = 32'h00010537;
                9'd216: rom_lookup = 32'hFFF50513;
                9'd217: rom_lookup = 32'h80A32533;
                9'd218: rom_lookup = 32'h80A3A533;
                9'd219: rom_lookup = 32'h000028B7;
                9'd220: rom_lookup = 32'hE8288893;
                9'd221: rom_lookup = 32'h07151E63;
                9'd222: rom_lookup = 32'h01400293;
                9'd223: rom_lookup = 32'h00A00313;
                9'd224: rom_lookup = 32'h006283B3;
                9'd225: rom_lookup = 32'h40628E33;
                9'd226: rom_lookup = 32'h03C38EB3;
                9'd227: rom_lookup = 32'h12C00F13;
                9'd228: rom_lookup = 32'h07EE9063;
                9'd229: rom_lookup = 32'h00000297;
                9'd230: rom_lookup = 32'h06C28293;
                9'd231: rom_lookup = 32'h0FC10317;
                9'd232: rom_lookup = 32'hC7430313;
                9'd233: rom_lookup = 32'h00300393;
                9'd234: rom_lookup = 32'h0002AE03;
                9'd235: rom_lookup = 32'h01C32023;
                9'd236: rom_lookup = 32'h00428293;
                9'd237: rom_lookup = 32'h00430313;
                9'd238: rom_lookup = 32'hFFF38393;
                9'd239: rom_lookup = 32'hFE0396E3;
                9'd240: rom_lookup = 32'h0FC10317;
                9'd241: rom_lookup = 32'hC5030313;
                9'd242: rom_lookup = 32'h00032E03;
                9'd243: rom_lookup = 32'h11111EB7;
                9'd244: rom_lookup = 32'h111E8E93;
                9'd245: rom_lookup = 32'h01DE1E63;
                9'd246: rom_lookup = 32'h00832E03;
                9'd247: rom_lookup = 32'h33333EB7;
                9'd248: rom_lookup = 32'h333E8E93;
                9'd249: rom_lookup = 32'h01DE1663;
                9'd250: rom_lookup = 32'h00000213;
                9'd251: rom_lookup = 32'h0000006F;
                9'd252: rom_lookup = 32'hFFF00213;
                9'd253: rom_lookup = 32'h0000006F;
                9'd254: rom_lookup = 32'h12345678;
                9'd255: rom_lookup = 32'h90ABCDEF;
                9'd256: rom_lookup = 32'h11111111;
                9'd257: rom_lookup = 32'h22222222;
                9'd258: rom_lookup = 32'h33333333;
                default: rom_lookup = 32'h00000013; // NOP
            endcase
        end
    endfunction

    assign instr_o = (pc_i >= 32'h00400000 && pc_i <= 32'h004007FC) ?
                     rom_lookup(rom_fetch_idx) : 32'h00000013;

    wire [31:0] imem_data_for_decoder = (lsu_mem_addr >= 32'h00400000 && lsu_mem_addr <= 32'h004007FC) ?
                                        rom_lookup(lsu_mem_addr[10:2]) : 32'h00000013;
`else
    reg [31:0] imem_rom [0:ROM_WORDS-1];
    integer k;

    initial begin
        for (k = 0; k < ROM_WORDS; k = k + 1) begin
            imem_rom[k] = 32'h00000013;
        end

        // Padrão em simulação RTL: test_basic (sobrescrito pelos demais TBs)
        imem_rom[  0] = 32'h00000F13;
        imem_rom[  1] = 32'h00000F93;
        imem_rom[  2] = 32'h123450B7;
        imem_rom[  3] = 32'h00000117;
        imem_rom[  4] = 32'h00A00193;
        imem_rom[  5] = 32'hFFB00213;
        imem_rom[  6] = 32'h0141A293;
        imem_rom[  7] = 32'h0051A313;
        imem_rom[  8] = 32'h0141B393;
        imem_rom[  9] = 32'h00A23413;
        imem_rom[ 10] = 32'h00F1C493;
        imem_rom[ 11] = 32'h0051E513;
        imem_rom[ 12] = 32'h00E1F593;
        imem_rom[ 13] = 32'h00219613;
        imem_rom[ 14] = 32'h00165693;
        imem_rom[ 15] = 32'h40125713;
        imem_rom[ 16] = 32'h00D187B3;
        imem_rom[ 17] = 32'h40368833;
        imem_rom[ 18] = 32'h005198B3;
        imem_rom[ 19] = 32'h00322933;
        imem_rom[ 20] = 32'h0041B9B3;
        imem_rom[ 21] = 32'h00D1CA33;
        imem_rom[ 22] = 32'h0056DAB3;
        imem_rom[ 23] = 32'h40525B33;
        imem_rom[ 24] = 32'h00D1EBB3;
        imem_rom[ 25] = 32'h00D1FC33;
        imem_rom[ 26] = 32'h01018463;
        imem_rom[ 27] = 32'h001F0F13;
        imem_rom[ 28] = 32'h00D19463;
        imem_rom[ 29] = 32'h002F0F13;
        imem_rom[ 30] = 32'h00324463;
        imem_rom[ 31] = 32'h004F0F13;
        imem_rom[ 32] = 32'h0041D463;
        imem_rom[ 33] = 32'h008F0F13;
        imem_rom[ 34] = 32'h0041E463;
        imem_rom[ 35] = 32'h010F0F13;
        imem_rom[ 36] = 32'h00327463;
        imem_rom[ 37] = 32'h020F0F13;
        imem_rom[ 38] = 32'h00800CEF;
        imem_rom[ 39] = 32'h040F0F13;
        imem_rom[ 40] = 32'h00000D17;
        imem_rom[ 41] = 32'h010D0D13;
        imem_rom[ 42] = 32'h000D0DE7;
        imem_rom[ 43] = 32'h080F0F13;
        imem_rom[ 44] = 32'h48300E13;
        imem_rom[ 45] = 32'h01C02023;
        imem_rom[ 46] = 32'h00002E83;
        imem_rom[ 47] = 32'h01DE1463;
        imem_rom[ 48] = 32'h00000463;
        imem_rom[ 49] = 32'h100F0F13;
        imem_rom[ 50] = 32'h000F1663;
        imem_rom[ 51] = 32'h00001FB7;
        imem_rom[ 52] = 32'h155F8F93;
        imem_rom[ 53] = 32'h0000006F;
    end

    assign instr_o = (pc_i >= 32'h00400000 && pc_i <= 32'h004007FC) ?
                     imem_rom[rom_fetch_idx] : 32'h00000013;

    wire [31:0] imem_data_for_decoder = (lsu_mem_addr >= 32'h00400000 && lsu_mem_addr <= 32'h004007FC) ?
                                        imem_rom[lsu_mem_addr[10:2]] : 32'h00000013;
`endif

    // =========================================================================
    // 2. Qualificação de Acesso de Dados (Apenas em S_MEMORY)
    // =========================================================================
    wire data_read_en  = mem_read_i  && (state_i == S_MEMORY);
    wire data_write_en = mem_write_i && (state_i == S_MEMORY);

    reg [31:0] effective_addr_reg;
    always @(posedge clk or posedge rst) begin
        if (rst)
            effective_addr_reg <= 32'h00000000;
        else if (data_read_en || data_write_en)
            effective_addr_reg <= alu_addr_i;
    end

    wire [31:0] effective_addr = (data_read_en || data_write_en) ? alu_addr_i : effective_addr_reg;

    load_store_unit u_lsu (
        .addr        (effective_addr),
        .store_data  (store_data_i),
        .funct3      (funct3_i),
        .load_result (load_result_o),
        .mem_rdata   (decoder_data_o),
        .byte_enable (lsu_byte_enable),
        .mem_wdata   (lsu_mem_wdata),
        .mem_addr    (lsu_mem_addr)
    );

    memory_decoder u_decoder (
        .address_i      (lsu_mem_addr),
        .data_i         (lsu_mem_wdata),
        .we_i           (data_write_en),
        .oe_i           (data_read_en),
        .bw_i           (lsu_byte_enable),
        .data_o         (decoder_data_o),
        .imem_data_i    (imem_data_for_decoder),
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

`timescale 1ns/1ps

// =============================================================================
// Memória de Dados (DMEM) — Parametrizável e Sintetizável para Sky130/OpenLane
// Padrão: 64 palavras (256 bytes = 2.048 FFs) — enxuta para OpenLane sem macro SRAM
// =============================================================================

module data_memory #(
    parameter WORDS = 64
) (
    input  wire        clk,
    input  wire [31:0] address_i,
    input  wire        we_i,
    input  wire        oe_i,
    input  wire [3:0]  bw_i,
    input  wire [31:0] wdata_i,
    output reg  [31:0] rdata_o
);

    localparam ADDR_W = $clog2(WORDS);

    reg [31:0] ram [0:WORDS-1];

`ifndef SYNTHESIS
    integer i;
    initial begin
        for (i = 0; i < WORDS; i = i + 1) begin
            ram[i] = 32'h00000000;
        end
    end
`endif

    wire [ADDR_W-1:0] word_addr = address_i[ADDR_W+1:2];

    // Escrita síncrona com máscara de bytes (SB, SH, SW)
    always @(posedge clk) begin
        if (we_i) begin
            if (bw_i[0]) ram[word_addr][ 7: 0] <= wdata_i[ 7: 0];
            if (bw_i[1]) ram[word_addr][15: 8] <= wdata_i[15: 8];
            if (bw_i[2]) ram[word_addr][23:16] <= wdata_i[23:16];
            if (bw_i[3]) ram[word_addr][31:24] <= wdata_i[31:24];
        end
    end

    // Leitura combinacional sustentada por effective_addr_reg no S_WRITEBACK
    always @(*) begin
        rdata_o = ram[word_addr];
    end

endmodule

`timescale 1ns/1ps

// =============================================================================
// Decodificador de Endereços com MMIO (IMEM, DMEM e GPIO)
//   1. IMEM (ROM) : 0x00400000 - 0x007FFFFF
//   2. MMIO GPIO  : 0x10012000 - 0x10012FFF (e aliases 0x1002xxxx / 0x2000xxxx)
//   3. DMEM (RAM) : 0x10010000 - 0x10011FFF (e base 0x00000000 - 0x003FFFFF)
// =============================================================================

module memory_decoder (
    input  wire [31:0] address_i,
    input  wire [31:0] data_i,
    input  wire        we_i,
    input  wire        oe_i,
    input  wire [3:0]  bw_i,
    output reg  [31:0] data_o,

    input  wire [31:0] imem_data_i,
    output wire [31:0] imem_address_o,
    output reg         imem_oe_o,

    input  wire [31:0] dmem_data_i,
    output wire [31:0] dmem_address_o,
    output wire [31:0] dmem_data_o,
    output reg         dmem_we_o,
    output reg         dmem_oe_o,
    output wire [3:0]  dmem_bw_o,

    input  wire [31:0] gpio_data_i,
    output reg         gpio_we_o,
    output reg         gpio_oe_o
);

    assign imem_address_o = address_i;
    assign dmem_address_o = address_i;
    assign dmem_data_o    = data_i;
    assign dmem_bw_o      = bw_i;

    always @(*) begin
        imem_oe_o = 1'b0;
        dmem_we_o = 1'b0;
        dmem_oe_o = 1'b0;
        gpio_we_o = 1'b0;
        gpio_oe_o = 1'b0;
        data_o    = 32'h00000000;

        if (address_i >= 32'h0040_0000 && address_i <= 32'h007F_FFFF) begin
            imem_oe_o = oe_i;
            data_o    = imem_data_i;
        end else if ((address_i >= 32'h1001_2000 && address_i <= 32'h1001_2FFF) ||
                     (address_i[31:16] == 16'h1002) ||
                     (address_i[31:16] == 16'h2000)) begin
            gpio_we_o = we_i;
            gpio_oe_o = oe_i;
            data_o    = gpio_data_i;
        end else if ((address_i >= 32'h1001_0000 && address_i <= 32'h1001_1FFF) ||
                     (address_i < 32'h0040_0000)) begin
            dmem_we_o = we_i;
            dmem_oe_o = oe_i;
            data_o    = dmem_data_i;
        end
    end

endmodule

module load_store_unit (
    input  wire [31:0] addr,
    input  wire [31:0] store_data,
    input  wire [2:0]  funct3,
    output reg  [31:0] load_result,
    input  wire [31:0] mem_rdata,
    output reg  [3:0]  byte_enable,
    output reg  [31:0] mem_wdata,
    output wire [31:0] mem_addr
);
    assign mem_addr = {addr[31:2], 2'b00};
    wire [1:0] byte_offset = addr[1:0];

    wire [7:0]  read_byte_val = mem_rdata[(byte_offset * 8) +: 8];
    wire [15:0] read_half_val = byte_offset[1] ? mem_rdata[31:16] : mem_rdata[15:0];

    always @(*) begin
        case (funct3)
            3'b000: begin // SB
                byte_enable = 4'b0001 << byte_offset;
                mem_wdata   = {24'b0, store_data[7:0]} << (byte_offset * 8);
            end
            3'b001: begin // SH
                byte_enable = byte_offset[1] ? 4'b1100 : 4'b0011;
                mem_wdata   = byte_offset[1] ? {store_data[15:0], 16'b0} : {16'b0, store_data[15:0]};
            end
            3'b010: begin // SW
                byte_enable = 4'b1111;
                mem_wdata   = store_data;
            end
            default: begin
                byte_enable = 4'b0000;
                mem_wdata   = 32'h00000000;
            end
        endcase
    end

    always @(*) begin
        case (funct3)
            3'b000:  load_result = {{24{read_byte_val[7]}}, read_byte_val};  // LB
            3'b001:  load_result = {{16{read_half_val[15]}}, read_half_val}; // LH
            3'b010:  load_result = mem_rdata;                                // LW
            3'b100:  load_result = {24'b0, read_byte_val};                   // LBU
            3'b101:  load_result = {16'b0, read_half_val};                   // LHU
            default: load_result = mem_rdata;
        endcase
    end
endmodule

module gpio_controller (
    input  wire        clk,
    input  wire        rst,
    input  wire        we_i,
    input  wire        oe_i,
    input  wire [3:0]  addr_i,
    input  wire [31:0] wdata_i,
    output reg  [31:0] rdata_o,
    input  wire [7:0]  pins_i,
    output wire [7:0]  pins_o,
    output wire [7:0]  pins_oe
);
    reg [7:0] gpio_out_reg;
    reg [7:0] gpio_oe_reg;

    assign pins_o  = gpio_out_reg;
    assign pins_oe = gpio_oe_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            gpio_out_reg <= 8'h00;
            gpio_oe_reg  <= 8'h00;
        end else if (we_i) begin
            case (addr_i)
                4'h0:    gpio_out_reg <= wdata_i[7:0];
                4'h4:    gpio_oe_reg  <= wdata_i[7:0];
                4'hC:    gpio_out_reg <= wdata_i[7:0];
                default: ;
            endcase
        end
    end

    always @(*) begin
        case (addr_i)
            4'h0:    rdata_o = {24'h000000, pins_i};
            4'h4:    rdata_o = {24'h000000, gpio_oe_reg};
            4'h8:    rdata_o = {24'h000000, pins_i};
            4'hC:    rdata_o = {24'h000000, gpio_out_reg};
            default: rdata_o = 32'h00000000;
        endcase
    end
endmodule



//  ---------- INLCUDED BLOCK: branch_comparator  ---------- 
module branch_comparator (
    input  wire [31:0] rs1,
    input  wire [31:0] rs2,
    input  wire [2:0]  funct3,
    output reg         branch_taken
);
    localparam BEQ  = 3'b000;
    localparam BNE  = 3'b001;
    localparam BLT  = 3'b100;
    localparam BGE  = 3'b101;
    localparam BLTU = 3'b110;
    localparam BGEU = 3'b111;

    always @(*) begin
        case (funct3)
            BEQ:     branch_taken = (rs1 == rs2);
            BNE:     branch_taken = (rs1 != rs2);
            BLT:     branch_taken = ($signed(rs1) < $signed(rs2));
            BGE:     branch_taken = ($signed(rs1) >= $signed(rs2));
            BLTU:    branch_taken = (rs1 < rs2);
            BGEU:    branch_taken = (rs1 >= rs2);
            default: branch_taken = 1'b0;
        endcase
    end
endmodule



//  ---------- INLCUDED BLOCK: control_unit  ---------- 
`timescale 1ns/1ps

module control_unit (
    input  wire        clk,
    input  wire        rst,

    // Campos extraídos do registrador de instrução (IR)
    input  wire [6:0]  opcode,
    input  wire [2:0]  funct3,
    input  wire [6:0]  funct7,

    // Decisão vinda do branch_comparator
    input  wire        branch_taken,

    // Sinais de controle do Datapath
    output reg         pc_we,
    output reg         pc_src,       // 0: PC + 4, 1: Alvo de Salto (Branch/JAL/JALR)
    output reg         ir_we,
    output reg         reg_we,
    output reg         mem_read,
    output reg         mem_write,
    output reg         alu_src_a,    // 0: rs1, 1: PC
    output reg         alu_src_b,    // 0: rs2, 1: Imediato
    output reg  [3:0]  alu_op,       // Tabela 9 do Block Guide
    output reg  [1:0]  wb_sel,       // 0: Execution Unit (ALU/Zmmul/Xicrc), 1: Mem(LSU), 2: PC+4
    output wire [2:0]  state_o       // Estado atual da FSM
);

    // -------------------------------------------------------------
    // Codificação dos Estados da FSM (5 Estágios)
    // -------------------------------------------------------------
    localparam S_FETCH     = 3'd0;
    localparam S_DECODE    = 3'd1;
    localparam S_EXECUTE   = 3'd2;
    localparam S_MEMORY    = 3'd3;
    localparam S_WRITEBACK = 3'd4;

    reg [2:0] current_state, next_state;
    assign state_o = current_state;

    // -------------------------------------------------------------
    // Opcodes Oficiais da ISA RV32I
    // -------------------------------------------------------------
    localparam OPC_R_TYPE  = 7'b0110011; // ADD, SUB, Zmmul, Xicrc...
    localparam OPC_I_TYPE  = 7'b0010011; // ADDI, SLTI, shifts...
    localparam OPC_LOAD    = 7'b0000011; // LB, LH, LW, LBU, LHU
    localparam OPC_STORE   = 7'b0100011; // SB, SH, SW
    localparam OPC_BRANCH  = 7'b1100011; // BEQ, BNE, BLT, BGE, BLTU, BGEU
    localparam OPC_JAL     = 7'b1101111; // JAL
    localparam OPC_JALR    = 7'b1100111; // JALR
    localparam OPC_LUI     = 7'b0110111; // LUI
    localparam OPC_AUIPC   = 7'b0010111; // AUIPC
    localparam OPC_FENCE   = 7'b0001111; // FENCE (NOP em núcleo in-order sem cache)
    localparam OPC_SYSTEM  = 7'b1110011; // ECALL, EBREAK (NOP em bare-metal)

    // Códigos da ULA (Tabela 9 do Block Guide)
    localparam ALU_PASS_B  = 4'h0;
    localparam ALU_ADD     = 4'h1;
    localparam ALU_SUB     = 4'h2;
    localparam ALU_AND     = 4'h3;
    localparam ALU_OR      = 4'h4;
    localparam ALU_XOR     = 4'h5;
    localparam ALU_SLL     = 4'h6;
    localparam ALU_SRL     = 4'h7;
    localparam ALU_SRA     = 4'h8;
    localparam ALU_SLT     = 4'h9;
    localparam ALU_SLTU    = 4'hA;

    // -------------------------------------------------------------
    // 1. Registrador de Estado Sequencial
    // -------------------------------------------------------------
    always @(posedge clk or posedge rst) begin
        if (rst)
            current_state <= S_FETCH;
        else
            current_state <= next_state;
    end

    // -------------------------------------------------------------
    // 2. Lógica Combinacional de Próximo Estado
    // -------------------------------------------------------------
    always @(*) begin
        case (current_state)
            S_FETCH: begin
                next_state = S_DECODE;
            end

            S_DECODE: begin
                case (opcode)
                    OPC_R_TYPE,
                    OPC_I_TYPE,
                    OPC_LOAD,
                    OPC_STORE,
                    OPC_BRANCH,
                    OPC_JAL,
                    OPC_JALR,
                    OPC_LUI,
                    OPC_AUIPC: next_state = S_EXECUTE;
                    // FENCE, ECALL, EBREAK ou opcode desconhecido -> NOP (avança PC+4)
                    default:   next_state = S_FETCH;
                endcase
            end

            S_EXECUTE: begin
                case (opcode)
                    OPC_LOAD,
                    OPC_STORE:  next_state = S_MEMORY;
                    OPC_BRANCH: next_state = S_FETCH;     // Branch encerra no EXECUTE (3 ciclos)
                    default:    next_state = S_WRITEBACK; // R, I, LUI, AUIPC, JAL, JALR
                endcase
            end

            S_MEMORY: begin
                if (opcode == OPC_LOAD)
                    next_state = S_WRITEBACK;
                else
                    next_state = S_FETCH;                 // Store encerra no MEMORY (4 ciclos)
            end

            S_WRITEBACK: begin
                next_state = S_FETCH;
            end

            default: next_state = S_FETCH;
        endcase
    end

    // -------------------------------------------------------------
    // 3. Decodificação da Operação da ULA (Combinacional)
    // -------------------------------------------------------------
    reg [3:0] dec_alu_op;
    always @(*) begin
        case (opcode)
            OPC_LOAD, OPC_STORE, OPC_AUIPC: dec_alu_op = ALU_ADD;
            OPC_LUI:                        dec_alu_op = ALU_PASS_B;

            OPC_I_TYPE: begin
                case (funct3)
                    3'b000: dec_alu_op = ALU_ADD;
                    3'b010: dec_alu_op = ALU_SLT;
                    3'b011: dec_alu_op = ALU_SLTU;
                    3'b100: dec_alu_op = ALU_XOR;
                    3'b110: dec_alu_op = ALU_OR;
                    3'b111: dec_alu_op = ALU_AND;
                    3'b001: dec_alu_op = ALU_SLL;
                    3'b101: dec_alu_op = (funct7[5]) ? ALU_SRA : ALU_SRL;
                    default: dec_alu_op = ALU_ADD;
                endcase
            end

            OPC_R_TYPE: begin
                case (funct3)
                    3'b000: dec_alu_op = (funct7[5]) ? ALU_SUB : ALU_ADD;
                    3'b001: dec_alu_op = ALU_SLL;
                    3'b010: dec_alu_op = ALU_SLT;
                    3'b011: dec_alu_op = ALU_SLTU;
                    3'b100: dec_alu_op = ALU_XOR;
                    3'b101: dec_alu_op = (funct7[5]) ? ALU_SRA : ALU_SRL;
                    3'b110: dec_alu_op = ALU_OR;
                    3'b111: dec_alu_op = ALU_AND;
                    default: dec_alu_op = ALU_ADD;
                endcase
            end

            default: dec_alu_op = ALU_ADD;
        endcase
    end

    // -------------------------------------------------------------
    // 4. Lógica de Saída dos Sinais de Controle (por Estado)
    // -------------------------------------------------------------
    always @(*) begin
        // Valores default para evitar latches
        pc_we     = 1'b0;
        pc_src    = 1'b0;
        ir_we     = 1'b0;
        reg_we    = 1'b0;
        mem_read  = 1'b0;
        mem_write = 1'b0;
        alu_src_a = 1'b0;
        alu_src_b = 1'b0;
        alu_op    = ALU_ADD;
        wb_sel    = 2'd0;

        case (current_state)
            S_FETCH: begin
                mem_read = 1'b1;
                ir_we    = 1'b1;
            end

            S_DECODE: begin
                case (opcode)
                    OPC_R_TYPE,
                    OPC_I_TYPE,
                    OPC_LOAD,
                    OPC_STORE,
                    OPC_BRANCH,
                    OPC_JAL,
                    OPC_JALR,
                    OPC_LUI,
                    OPC_AUIPC: begin
                        // Amostragem de operandos (combinacional)
                    end
                    default: begin
                        // FENCE / ECALL / EBREAK / opcode inválido: NOP real (avança PC+4)
                        pc_we  = 1'b1;
                        pc_src = 1'b0;
                    end
                endcase
            end

            S_EXECUTE: begin
                alu_op = dec_alu_op;

                case (opcode)
                    OPC_R_TYPE: begin
                        alu_src_a = 1'b0; // rs1
                        alu_src_b = 1'b0; // rs2
                    end

                    OPC_I_TYPE, OPC_LOAD, OPC_STORE: begin
                        alu_src_a = 1'b0; // rs1
                        alu_src_b = 1'b1; // Imediato
                    end

                    OPC_LUI: begin
                        alu_src_a = 1'b0;
                        alu_src_b = 1'b1; // Imediato via PASS_B
                    end

                    OPC_AUIPC: begin
                        alu_src_a = 1'b1; // PC
                        alu_src_b = 1'b1; // Imediato
                    end

                    OPC_BRANCH: begin
                        pc_we  = 1'b1;
                        pc_src = branch_taken; // 1: alvo, 0: PC + 4
                    end

                    OPC_JAL, OPC_JALR: begin
                        // Salto e gravação de PC+4 ocorrem simultaneamente em S_WRITEBACK
                        pc_we  = 1'b0;
                        pc_src = 1'b0;
                    end

                    default: ;
                endcase
            end

            S_MEMORY: begin
                if (opcode == OPC_LOAD) begin
                    mem_read = 1'b1;
                end else if (opcode == OPC_STORE) begin
                    mem_write = 1'b1;
                    pc_we     = 1'b1;
                    pc_src    = 1'b0; // PC + 4
                end
            end

            S_WRITEBACK: begin
                reg_we = 1'b1;
                pc_we  = 1'b1;

                if (opcode == OPC_JAL || opcode == OPC_JALR)
                    pc_src = 1'b1; // Atualiza PC com alvo do salto
                else
                    pc_src = 1'b0; // PC + 4

                if (opcode == OPC_LOAD)
                    wb_sel = 2'd1; // Dado da LSU (Memória / GPIO)
                else if (opcode == OPC_JAL || opcode == OPC_JALR)
                    wb_sel = 2'd2; // Salva PC + 4 em rd
                else
                    wb_sel = 2'd0; // Resultado da Execution Unit (ULA / Zmmul / Xicrc)
            end

            default: ;
        endcase
    end
endmodule



//  ---------- INLCUDED BLOCK: immediate_gen  ---------- 
module immediate_gen (
    input  wire [31:0] i_instruction,
    output reg  [31:0] o_immediate
);
    localparam I_type = 7'b0010011, S_type = 7'b0100011, B_type = 7'b1100011;
    localparam U_type = 7'b0110111, J_type = 7'b1101111, LOAD   = 7'b0000011;
    localparam JALR   = 7'b1100111, AUIPC  = 7'b0010111;

    wire [6:0] opcode = i_instruction[6:0];

    always @(*) begin
        case (opcode)
            I_type, LOAD, JALR: o_immediate = {{20{i_instruction[31]}}, i_instruction[31:20]};
            S_type:             o_immediate = {{20{i_instruction[31]}}, i_instruction[31:25], i_instruction[11:7]};
            B_type:             o_immediate = {{20{i_instruction[31]}}, i_instruction[7], i_instruction[30:25], i_instruction[11:8], 1'b0};
            U_type, AUIPC:      o_immediate = {i_instruction[31:12], 12'b0};
            J_type:             o_immediate = {{12{i_instruction[31]}}, i_instruction[19:12], i_instruction[20], i_instruction[30:21], 1'b0};
            default:            o_immediate = 32'b0;
        endcase
    end
endmodule



//  ---------- INLCUDED BLOCK: register_file  ---------- 
module register_file (
    input  wire        clk,
    input  wire        rst,
    input  wire        we,
    input  wire [4:0]  ra1,
    input  wire [4:0]  ra2,
    input  wire [4:0]  wa,
    input  wire [31:0] wd,
    output wire [31:0] rd1,
    output wire [31:0] rd2
);
    reg [31:0] regs [31:0];
    integer i;

    assign rd1 = (ra1 == 5'd0) ? 32'h00000000 : regs[ra1];
    assign rd2 = (ra2 == 5'd0) ? 32'h00000000 : regs[ra2];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1) begin
                regs[i] <= 32'h00000000;
            end
        end else if (we && (wa != 5'd0)) begin
            regs[wa] <= wd;
        end
    end
endmodule



//  ---------- INLCUDED BLOCK: rvbl2_datapath_registers  ---------- 
module rvbl2_datapath_registers (
    input  wire        clk,
    input  wire        rst,
    input  wire        pc_we,
    input  wire        pc_src,
    input  wire [31:0] imm_i,
    input  wire [31:0] rs1_data_i,
    output reg  [31:0] pc_o,
    output wire [31:0] pc_plus_4_o,
    input  wire        ir_we,
    input  wire [31:0] instr_i,
    output wire [31:0] instr_o,
    output wire [6:0]  opcode_o,
    output wire [2:0]  funct3_o,
    output wire [6:0]  funct7_o,
    output wire [4:0]  rs1_o,
    output wire [4:0]  rs2_o,
    output wire [4:0]  rd_o,
    input  wire [31:0] alu_result_i,
    output reg  [31:0] alu_out_o
);
    reg [31:0] ir_reg;

    always @(posedge clk or posedge rst) begin
        if (rst)
            ir_reg <= 32'h00000013;
        else if (ir_we)
            ir_reg <= instr_i;
    end

    assign instr_o  = ir_reg;
    assign opcode_o = ir_reg[6:0];
    assign rd_o     = ir_reg[11:7];
    assign funct3_o = ir_reg[14:12];
    assign rs1_o    = ir_reg[19:15];
    assign rs2_o    = ir_reg[24:20];
    assign funct7_o = ir_reg[31:25];

    assign pc_plus_4_o = pc_o + 32'd4;

    wire [31:0] pc_target = (opcode_o == 7'b1100111) ?
                            ((rs1_data_i + imm_i) & ~32'd1) :
                            (pc_o + imm_i);

    wire [31:0] pc_next = (pc_src) ? pc_target : pc_plus_4_o;

    always @(posedge clk or posedge rst) begin
        if (rst)
            pc_o <= 32'h00400000;
        else if (pc_we)
            pc_o <= pc_next;
    end

    always @(posedge clk or posedge rst) begin
        if (rst)
            alu_out_o <= 32'h00000000;
        else
            alu_out_o <= alu_result_i;
    end
endmodule



//  ---------- INLCUDED BLOCK: RVLBL2_EXECUTION_UNIT  ---------- 
module RVLBL2_EXECUTION_UNIT (
  	input wire [31:0] a,
  	output wire [31:0] result,
  	input wire [31:0] b,
  	input wire [3:0] alu_op,
  	input wire [6:0] opcode,
  	input wire [6:0] funct7,
  	output wire zero,
  	output wire negative,
  	input wire [2:0] funct3
);

	//Internal Wires
 	wire [31:0] w_1;
 	wire [31:0] w_2;
 	wire [31:0] w_3;

	//Instances of Modules
	alu32 blkProj15522_39 (
         .a (a[31:0]),
         .b (b[31:0]),
         .opcode (alu_op[3:0]),
         .zero (zero),
         .negative (negative),
         .result (w_1)
     );

	internal_execution_mux blk4871_52 (
         .result (result[31:0]),
         .opcode (opcode[6:0]),
         .funct7 (funct7[6:0]),
         .alu_result (w_1),
         .xicrc_result (w_2),
         .zmmul_result (w_3)
     );

	crc_xicrc blk4863_53 (
         .a (a[31:0]),
         .b (b[31:0]),
         .crc_op (funct3[2:0]),
         .result (w_2)
     );

	multiplier_zmmul blk4868_54 (
         .a (a[31:0]),
         .b (b[31:0]),
         .mul_op (funct3[2:0]),
         .result (w_3)
     );
endmodule

`timescale 1ns/1ps

// =============================================================================
// Multiplicador Zmmul (RV32I + Zmmul) — 1 único multiplicador 33x33 (Sky130)
// Operações (mul_op[1:0] / funct3[1:0]):
//   2'b00 (MUL)    : (signed(a)   * signed(b))[31:0]
//   2'b01 (MULH)   : (signed(a)   * signed(b))[63:32]
//   2'b10 (MULHSU) : (signed(a)   * unsigned(b))[63:32]
//   2'b11 (MULHU)  : (unsigned(a) * unsigned(b))[63:32]
// =============================================================================

module multiplier_zmmul (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [2:0]  mul_op,
    output wire [31:0] result
);

    wire a_is_signed = (mul_op[1:0] != 2'b11);
    wire b_is_signed = (mul_op[1:0] == 2'b00) || (mul_op[1:0] == 2'b01);

    wire signed [32:0] op_a = {a_is_signed ? a[31] : 1'b0, a};
    wire signed [32:0] op_b = {b_is_signed ? b[31] : 1'b0, b};
    wire signed [65:0] complete_mul = op_a * op_b;

    assign result = (mul_op[1:0] == 2'b00) ? complete_mul[31:0] : complete_mul[63:32];

endmodule

module alu32 (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [3:0]  opcode,
    output reg  [31:0] result,
    output wire        zero,
    output wire        negative
);
    localparam PASS_B = 4'h0;
    localparam ADD    = 4'h1, SUB  = 4'h2, AND = 4'h3, OR  = 4'h4, XOR = 4'h5;
    localparam SLL    = 4'h6, SRL  = 4'h7, SRA = 4'h8, SLT = 4'h9, SLTU = 4'hA;

    always @(*) begin
        case (opcode)
            PASS_B:  result = b;
            ADD:     result = a + b;
            SUB:     result = a - b;
            AND:     result = a & b;
            OR:      result = a | b;
            XOR:     result = a ^ b;
            SLL:     result = a << b[4:0];
            SRL:     result = a >> b[4:0];
            SRA:     result = $signed(a) >>> b[4:0];
            SLT:     result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            SLTU:    result = {31'b0, (a < b)};
            default: result = 32'h00000000;
        endcase
    end

    assign zero     = (result == 32'h00000000);
    assign negative = result[31];
endmodule

module crc_xicrc (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [2:0]  crc_op,
    output reg  [31:0] result
);
    function [15:0] step_byte;
        input [15:0] crc_in;
        input [7:0]  data_in;
        reg   [15:0] c;
        integer i;
        begin
            c = crc_in;
            for (i = 7; i >= 0; i = i - 1) begin
                if (c[15] ^ data_in[i])
                    c = (c << 1) ^ 16'h1021;
                else
                    c = c << 1;
            end
            step_byte = c;
        end
    endfunction

    reg [15:0] crc_b;
    reg [15:0] crc_h1, crc_h0;
    reg [15:0] crc_w3, crc_w2, crc_w1, crc_w0;

    always @(*) begin
        crc_b  = step_byte(b[15:0], a[7:0]);

        crc_h1 = step_byte(b[15:0], a[15:8]);
        crc_h0 = step_byte(crc_h1,  a[7:0]);

        crc_w3 = step_byte(b[15:0], a[31:24]);
        crc_w2 = step_byte(crc_w3,  a[23:16]);
        crc_w1 = step_byte(crc_w2,  a[15:8]);
        crc_w0 = step_byte(crc_w1,  a[7:0]);

        case (crc_op[1:0])
            2'b00:   result = {16'h0000, crc_b};
            2'b01:   result = {16'h0000, crc_h0};
            2'b10:   result = {16'h0000, crc_w0};
            default: result = 32'h00000000;
        endcase
    end
endmodule

module internal_execution_mux (
    input  wire [31:0] alu_result,
    input  wire [31:0] xicrc_result,
    input  wire [31:0] zmmul_result,
    input  wire [6:0]  opcode,
    input  wire [6:0]  funct7,
    output reg  [31:0] result
);
    always @(*) begin
        if (opcode == 7'b0110011 && funct7 == 7'b0000001)
            result = zmmul_result;
        else if (opcode == 7'b0110011 && funct7 == 7'b1000000)
            result = xicrc_result;
        else
            result = alu_result;
    end
endmodule


// Automatically generated by ChipInventor Cloud EDA Tool - 3.15
// Careful: this file (hdl.v) will be automatically replaced
// when you ask tool to generate top Verilog code by clicking
// at BLOCKS button.

module top (input wire clk_i,input wire rst_i,inout wire [7:0] pins_io,input wire rx_i,
output wire tx_o);
    //Internal Wires
    wire [31:0] w_1;
    wire [31:0] w_2;
    wire [31:0] w_3;
    wire [1:0] w_4;
    wire [31:0] w_5;
    wire [31:0] w_6;
    wire [31:0] w_7;
    wire w_8;
    wire [31:0] w_9;
    wire [31:0] w_10;
    wire [31:0] w_11;
    wire w_12;
    wire [31:0] w_13;
    wire [6:0] w_14;
    wire [2:0] w_15;
    wire [6:0] w_16;
    wire w_17;
    wire w_18;
    wire w_19;
    wire w_20;
    wire w_21;
    wire w_22;
    wire w_23;
    wire [3:0] w_24;
    wire [2:0] w_25;
    wire [31:0] w_26;
    wire [4:0] w_31;
    wire [4:0] w_32;
    wire [4:0] w_33;
    wire [31:0] w_36;
    wire [31:0] w_37;

	// fios do padframe
	wire [7:0] memsys_pins_i;
	wire [7:0] memsys_pins_o;
	wire [7:0] memsys_pins_oe;

    //Interface Assigns
	assign tx_o = rx_i;

    //Instances of Modules
    MUX4_32 blk1778_1 (
        .D (32'b0),
        .A (w_1),
        .B (w_2),
        .C (w_3),
        .S (w_4),
        .Z (w_5));

    MUX2_32 blk1779_2 (
        .A (w_6),
        .B (w_7),
        .S (w_8),
        .Z (w_9));

    MUX2_32 blk1779_23 (
        .A (w_10),
        .B (w_11),
        .S (w_12),
        .Z (w_13));

    control_unit blk4995_44 (
        .clk (clk_i),
        .rst (rst_i),
        .wb_sel (w_4),
        .alu_src_a (w_8),
        .alu_src_b (w_12),
        .opcode (w_14),
        .funct3 (w_15),
        .funct7 (w_16),
        .branch_taken (w_17),
        .pc_we (w_18),
        .pc_src (w_19),
        .ir_we (w_20),
        .reg_we (w_21),
        .mem_read (w_22),
        .mem_write (w_23),
        .alu_op (w_24),
        .state_o (w_25));

    immediate_gen blk4999_52 (
        .o_immediate (w_11),
        .i_instruction (w_26));

    branch_comparator blk4993_53 (
        .branch_taken (w_17),
        .rs1 (w_6),
        .rs2 (w_10),
        .funct3 (w_15));

    register_file blk5006_54 (
        .clk (clk_i),
        .rst (rst_i),
        .wd (w_5),
        .rd1 (w_6),
        .rd2 (w_10),
        .we (w_21),
        .ra1 (w_31),
        .ra2 (w_32),
        .wa (w_33));

    rvbl2_datapath_registers blk5007_57 (
        .clk (clk_i),
        .rst (rst_i),
        .alu_out_o (w_1),
        .pc_plus_4_o (w_3),
        .pc_o (w_7),
        .opcode_o (w_14),
        .funct3_o (w_15),
        .funct7_o (w_16),
        .pc_we (w_18),
        .pc_src (w_19),
        .ir_we (w_20),
        .instr_o (w_26),
        .imm_i (w_11),
        .rs1_o (w_31),
        .rs2_o (w_32),
        .rd_o (w_33),
        .rs1_data_i (w_6),
        .instr_i (w_36),
        .alu_result_i (w_37));

    rvbl2_memory_subsystem #(.ROM_WORDS(512), .RAM_WORDS(64)) blk4932_62 (
        .clk (clk_i),
        .rst (rst_i),
        .load_result_o (w_2),
        .mem_read_i (w_22),
        .mem_write_i (w_23),
        .state_i (w_25),
        .store_data_i (w_10),
        .instr_o (w_36),
        .pc_i (w_7),
        .funct3_i (w_15),
        .alu_addr_i (w_1),
        .pins_i(memsys_pins_i),
        .pins_o(memsys_pins_o),
        .pins_oe(memsys_pins_oe));

    RVLBL2_EXECUTION_UNIT blk5009_64 (
        .a (w_9),
        .b (w_13),
        .alu_op (w_24),
        .result (w_37),
        .opcode (w_14),
        .funct3 (w_15),
        .funct7 (w_16));
		
	genvar p;
	generate 
		for (p = 0; p < 8; p = p + 1) begin : gen_gpio_pads
			// Se pins_oe == 1: conduz dado do registrador GPIO_OUT
			// Se pins_oe == 0: alta impedância (1'bz), permitindo leitura externa
			assign pins_io[p] = memsys_pins_oe[p] ? memsys_pins_o[p] : 1'bz;
			assign memsys_pins_i[p] = pins_io[p];
		end
	endgenerate
endmodule