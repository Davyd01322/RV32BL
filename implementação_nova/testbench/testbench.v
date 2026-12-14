`timescale 1ns/1ps

module testbench();

    reg        clk_i   = 0;
    reg        rst_i   = 1;
    reg        rx_i    = 1;
    wire       tx_o;
    wire [7:0] pins_io;

    always #10 clk_i = ~clk_i;

    top ai45 (
        .clk_i   (clk_i),
        .rst_i   (rst_i),
        .rx_i    (rx_i),
        .tx_o    (tx_o),
        .pins_io (pins_io)
    );

    integer cycle_count    = 0;
    integer instr_count    = 0;
    integer wb_count       = 0;
    integer total_errors   = 0;
    reg     program_halted = 0;
    integer i;

    reg [31:0] shadow_regs [0:31];

    initial begin
        for (i = 0; i < 512; i = i + 1)
            ai45.blk4932_62.imem_rom[i] = 32'h00000013;

        ai45.blk4932_62.imem_rom[  0] = 32'h00000E93;
        ai45.blk4932_62.imem_rom[  1] = 32'h00000F13;
        ai45.blk4932_62.imem_rom[  2] = 32'h00000F93;
        ai45.blk4932_62.imem_rom[  3] = 32'h123450B7;
        ai45.blk4932_62.imem_rom[  4] = 32'h00000117;
        ai45.blk4932_62.imem_rom[  5] = 32'h002E8E93;
        ai45.blk4932_62.imem_rom[  6] = 32'h00A00193;
        ai45.blk4932_62.imem_rom[  7] = 32'hFFB00213;
        ai45.blk4932_62.imem_rom[  8] = 32'h0141A293;
        ai45.blk4932_62.imem_rom[  9] = 32'h0051A313;
        ai45.blk4932_62.imem_rom[ 10] = 32'h0141B393;
        ai45.blk4932_62.imem_rom[ 11] = 32'h00A23413;
        ai45.blk4932_62.imem_rom[ 12] = 32'h00F1C493;
        ai45.blk4932_62.imem_rom[ 13] = 32'h0051E513;
        ai45.blk4932_62.imem_rom[ 14] = 32'h00E1F593;
        ai45.blk4932_62.imem_rom[ 15] = 32'h00219613;
        ai45.blk4932_62.imem_rom[ 16] = 32'h00165693;
        ai45.blk4932_62.imem_rom[ 17] = 32'h40125713;
        ai45.blk4932_62.imem_rom[ 18] = 32'h00AE8E93;
        ai45.blk4932_62.imem_rom[ 19] = 32'h00D187B3;
        ai45.blk4932_62.imem_rom[ 20] = 32'h40368833;
        ai45.blk4932_62.imem_rom[ 21] = 32'h005198B3;
        ai45.blk4932_62.imem_rom[ 22] = 32'h00322933;
        ai45.blk4932_62.imem_rom[ 23] = 32'h0041B9B3;
        ai45.blk4932_62.imem_rom[ 24] = 32'h00D1CA33;
        ai45.blk4932_62.imem_rom[ 25] = 32'h0056DAB3;
        ai45.blk4932_62.imem_rom[ 26] = 32'h40525B33;
        ai45.blk4932_62.imem_rom[ 27] = 32'h00D1EBB3;
        ai45.blk4932_62.imem_rom[ 28] = 32'h00D1FC33;
        ai45.blk4932_62.imem_rom[ 29] = 32'h00AE8E93;
        ai45.blk4932_62.imem_rom[ 30] = 32'h01018463;
        ai45.blk4932_62.imem_rom[ 31] = 32'h001F0F13;
        ai45.blk4932_62.imem_rom[ 32] = 32'h00D19463;
        ai45.blk4932_62.imem_rom[ 33] = 32'h001F0F13;
        ai45.blk4932_62.imem_rom[ 34] = 32'h00324463;
        ai45.blk4932_62.imem_rom[ 35] = 32'h001F0F13;
        ai45.blk4932_62.imem_rom[ 36] = 32'h0041D463;
        ai45.blk4932_62.imem_rom[ 37] = 32'h001F0F13;
        ai45.blk4932_62.imem_rom[ 38] = 32'h0041E463;
        ai45.blk4932_62.imem_rom[ 39] = 32'h001F0F13;
        ai45.blk4932_62.imem_rom[ 40] = 32'h00327463;
        ai45.blk4932_62.imem_rom[ 41] = 32'h001F0F13;
        ai45.blk4932_62.imem_rom[ 42] = 32'h006E8E93;
        ai45.blk4932_62.imem_rom[ 43] = 32'h00800CEF;
        ai45.blk4932_62.imem_rom[ 44] = 32'h001F0F13;
        ai45.blk4932_62.imem_rom[ 45] = 32'h00000D17;
        ai45.blk4932_62.imem_rom[ 46] = 32'h010D0D13;
        ai45.blk4932_62.imem_rom[ 47] = 32'h000D0DE7;
        ai45.blk4932_62.imem_rom[ 48] = 32'h001F0F13;
        ai45.blk4932_62.imem_rom[ 49] = 32'h002E8E93;
        ai45.blk4932_62.imem_rom[ 50] = 32'h48300093;
        ai45.blk4932_62.imem_rom[ 51] = 32'h3E800113;
        ai45.blk4932_62.imem_rom[ 52] = 32'h022081B3;
        ai45.blk4932_62.imem_rom[ 53] = 32'h0011A237;
        ai45.blk4932_62.imem_rom[ 54] = 32'hFB820213;
        ai45.blk4932_62.imem_rom[ 55] = 32'h04419A63;
        ai45.blk4932_62.imem_rom[ 56] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[ 57] = 32'hFFF00093;
        ai45.blk4932_62.imem_rom[ 58] = 32'h00500113;
        ai45.blk4932_62.imem_rom[ 59] = 32'h022091B3;
        ai45.blk4932_62.imem_rom[ 60] = 32'hFFF00213;
        ai45.blk4932_62.imem_rom[ 61] = 32'h02419E63;
        ai45.blk4932_62.imem_rom[ 62] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[ 63] = 32'h800000B7;
        ai45.blk4932_62.imem_rom[ 64] = 32'h80000137;
        ai45.blk4932_62.imem_rom[ 65] = 32'h0220A1B3;
        ai45.blk4932_62.imem_rom[ 66] = 32'hC0000237;
        ai45.blk4932_62.imem_rom[ 67] = 32'h02419263;
        ai45.blk4932_62.imem_rom[ 68] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[ 69] = 32'hFFF00093;
        ai45.blk4932_62.imem_rom[ 70] = 32'h00500113;
        ai45.blk4932_62.imem_rom[ 71] = 32'h0220B1B3;
        ai45.blk4932_62.imem_rom[ 72] = 32'h00400213;
        ai45.blk4932_62.imem_rom[ 73] = 32'h00419663;
        ai45.blk4932_62.imem_rom[ 74] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[ 75] = 32'h00000463;
        ai45.blk4932_62.imem_rom[ 76] = 32'h001F0F13;
        ai45.blk4932_62.imem_rom[ 77] = 32'h03100093;
        ai45.blk4932_62.imem_rom[ 78] = 32'h800081B3;
        ai45.blk4932_62.imem_rom[ 79] = 32'h00002237;
        ai45.blk4932_62.imem_rom[ 80] = 32'h67220213;
        ai45.blk4932_62.imem_rom[ 81] = 32'h06419063;
        ai45.blk4932_62.imem_rom[ 82] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[ 83] = 32'h000010B7;
        ai45.blk4932_62.imem_rom[ 84] = 32'h23408093;
        ai45.blk4932_62.imem_rom[ 85] = 32'h800091B3;
        ai45.blk4932_62.imem_rom[ 86] = 32'h00001237;
        ai45.blk4932_62.imem_rom[ 87] = 32'h3C620213;
        ai45.blk4932_62.imem_rom[ 88] = 32'h04419263;
        ai45.blk4932_62.imem_rom[ 89] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[ 90] = 32'h343330B7;
        ai45.blk4932_62.imem_rom[ 91] = 32'h23108093;
        ai45.blk4932_62.imem_rom[ 92] = 32'h8000A1B3;
        ai45.blk4932_62.imem_rom[ 93] = 32'h00004237;
        ai45.blk4932_62.imem_rom[ 94] = 32'hF6820213;
        ai45.blk4932_62.imem_rom[ 95] = 32'h02419463;
        ai45.blk4932_62.imem_rom[ 96] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[ 97] = 32'h313130B7;
        ai45.blk4932_62.imem_rom[ 98] = 32'h53508093;
        ai45.blk4932_62.imem_rom[ 99] = 32'h8000A1B3;
        ai45.blk4932_62.imem_rom[100] = 32'h00003237;
        ai45.blk4932_62.imem_rom[101] = 32'h45E20213;
        ai45.blk4932_62.imem_rom[102] = 32'h00419663;
        ai45.blk4932_62.imem_rom[103] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[104] = 32'h00000463;
        ai45.blk4932_62.imem_rom[105] = 32'h001F0F13;
        ai45.blk4932_62.imem_rom[106] = 32'h100100B7;
        ai45.blk4932_62.imem_rom[107] = 32'h12345137;
        ai45.blk4932_62.imem_rom[108] = 32'h67810113;
        ai45.blk4932_62.imem_rom[109] = 32'h0020A023;
        ai45.blk4932_62.imem_rom[110] = 32'h0000A183;
        ai45.blk4932_62.imem_rom[111] = 32'h08311C63;
        ai45.blk4932_62.imem_rom[112] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[113] = 32'h00008137;
        ai45.blk4932_62.imem_rom[114] = 32'h00110113;
        ai45.blk4932_62.imem_rom[115] = 32'h00209223;
        ai45.blk4932_62.imem_rom[116] = 32'h00409183;
        ai45.blk4932_62.imem_rom[117] = 32'hFFFF8237;
        ai45.blk4932_62.imem_rom[118] = 32'h00120213;
        ai45.blk4932_62.imem_rom[119] = 32'h06419C63;
        ai45.blk4932_62.imem_rom[120] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[121] = 32'h0040D183;
        ai45.blk4932_62.imem_rom[122] = 32'h06311663;
        ai45.blk4932_62.imem_rom[123] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[124] = 32'h08000113;
        ai45.blk4932_62.imem_rom[125] = 32'h00208423;
        ai45.blk4932_62.imem_rom[126] = 32'h00808183;
        ai45.blk4932_62.imem_rom[127] = 32'hF8000213;
        ai45.blk4932_62.imem_rom[128] = 32'h04419A63;
        ai45.blk4932_62.imem_rom[129] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[130] = 32'h0080C183;
        ai45.blk4932_62.imem_rom[131] = 32'h08000213;
        ai45.blk4932_62.imem_rom[132] = 32'h04419263;
        ai45.blk4932_62.imem_rom[133] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[134] = 32'h0000A623;
        ai45.blk4932_62.imem_rom[135] = 32'h0AA00293;
        ai45.blk4932_62.imem_rom[136] = 32'h00508623;
        ai45.blk4932_62.imem_rom[137] = 32'h0BB00313;
        ai45.blk4932_62.imem_rom[138] = 32'h006086A3;
        ai45.blk4932_62.imem_rom[139] = 32'h0CC00393;
        ai45.blk4932_62.imem_rom[140] = 32'h00708723;
        ai45.blk4932_62.imem_rom[141] = 32'h0DD00413;
        ai45.blk4932_62.imem_rom[142] = 32'h008087A3;
        ai45.blk4932_62.imem_rom[143] = 32'h00C0A483;
        ai45.blk4932_62.imem_rom[144] = 32'hDDCCC237;
        ai45.blk4932_62.imem_rom[145] = 32'hBAA20213;
        ai45.blk4932_62.imem_rom[146] = 32'h00449663;
        ai45.blk4932_62.imem_rom[147] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[148] = 32'h00000463;
        ai45.blk4932_62.imem_rom[149] = 32'h001F0F13;
        ai45.blk4932_62.imem_rom[150] = 32'h100120B7;
        ai45.blk4932_62.imem_rom[151] = 32'h0FF00113;
        ai45.blk4932_62.imem_rom[152] = 32'h0020A223;
        ai45.blk4932_62.imem_rom[153] = 32'h0040A183;
        ai45.blk4932_62.imem_rom[154] = 32'h0FF1F193;
        ai45.blk4932_62.imem_rom[155] = 32'h02311C63;
        ai45.blk4932_62.imem_rom[156] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[157] = 32'h0A500113;
        ai45.blk4932_62.imem_rom[158] = 32'h0020A023;
        ai45.blk4932_62.imem_rom[159] = 32'h00C0A183;
        ai45.blk4932_62.imem_rom[160] = 32'h0FF1F193;
        ai45.blk4932_62.imem_rom[161] = 32'h02311063;
        ai45.blk4932_62.imem_rom[162] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[163] = 32'h0000A223;
        ai45.blk4932_62.imem_rom[164] = 32'h0040A183;
        ai45.blk4932_62.imem_rom[165] = 32'h0FF1F193;
        ai45.blk4932_62.imem_rom[166] = 32'h00019663;
        ai45.blk4932_62.imem_rom[167] = 32'h001E8E93;
        ai45.blk4932_62.imem_rom[168] = 32'h00000463;
        ai45.blk4932_62.imem_rom[169] = 32'h001F0F13;
        ai45.blk4932_62.imem_rom[170] = 32'h000F1663;
        ai45.blk4932_62.imem_rom[171] = 32'h00001FB7;
        ai45.blk4932_62.imem_rom[172] = 32'h155F8F93;
        ai45.blk4932_62.imem_rom[173] = 32'h0000006F;
    end

    always @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            cycle_count <= 0;
            instr_count <= 0;
            wb_count    <= 0;
            for (i = 0; i < 32; i = i + 1) shadow_regs[i] <= 32'h00000000;
        end else begin
            cycle_count <= cycle_count + 1;
            if (ai45.blk4995_44.state_o == 3'd0)
                instr_count <= instr_count + 1;
            if (ai45.blk5006_54.we && (ai45.blk5006_54.wa != 5'd0)) begin
                shadow_regs[ai45.blk5006_54.wa] <= ai45.blk5006_54.wd;
                wb_count <= wb_count + 1;
                if (ai45.blk5006_54.wa == 5'd30 && ai45.blk5006_54.wd != 32'h0) begin
                    $display("[ALERTA] x30 incrementado em PC = 0x%08h (novo valor = %0d)",
                             ai45.blk5007_57.pc_o, ai45.blk5006_54.wd);
                end
            end
        end
    end

    initial begin
      	$dumpfile("testbench.vcd");
        $dumpvars(0, testbench);

        $display("================================================================================");
        $display("  TESTBENCH DE VALIDAÇÃO MASTER: firmware/test_comprehensive.s");
        $display("  Equipe 1155_do_Ceará | RVBL-2 Multi-Ciclo RISC-V (RV32I + Zmmul + Xicrc)");
        $display("================================================================================");

        rst_i = 1;
        #40;
        @(negedge clk_i);
        rst_i = 0;
        $display("[%7t ns] Reset liberado! Processador iniciando execução em 0x00400000...", $time);

        while (!program_halted && (cycle_count < 3000)) begin
            @(posedge clk_i);
            if (!rst_i && (ai45.blk5007_57.pc_o == 32'h004002B4)) begin
                repeat (4) @(posedge clk_i);
                program_halted = 1;
            end
        end

        $display("[%7t ns] Final da execução atingido.", $time);
        $display("--------------------------------------------------------------------------------");
        $display("MÉTRICAS DE EXECUÇÃO:");
        $display("  Total de Ciclos de Clock : %0d", cycle_count);
        $display("  Instruções Executadas    : %0d (de 174 na ROM)", instr_count);
        $display("  Escritas em Registradores: %0d", wb_count);
        $display("  PC Final Alcançado       : 0x%08h", ai45.blk5007_57.pc_o);
        $display("--------------------------------------------------------------------------------");

        if (!program_halted) begin
            $display("[ERRO FATAL] TIMEOUT! PC = 0x%08h (esperado 0x004002B4)", ai45.blk5007_57.pc_o);
            total_errors = total_errors + 1;
        end else begin
            $display("  [OK] Loop de finalização (.L_halt @ 0x004002B4) alcançado com sucesso!");
        end

        if (shadow_regs[29] == 32'd47)
            $display("  [OK] x29 (Testes Aprovados) = 47 / 47 casos aprovados!");
        else begin
            $display("  [FALHA] x29 = %0d (Esperado: 47)", shadow_regs[29]);
            total_errors = total_errors + 1;
        end

        if (shadow_regs[30] == 32'h0)
            $display("  [OK] x30 (Contador de Falhas) = 0x00000000 (Zero falhas detectadas)");
        else begin
            $display("  [FALHA] x30 = %0d!", shadow_regs[30]);
            total_errors = total_errors + 1;
        end

        if (shadow_regs[31] == 32'h00001155)
            $display("  [OK] x31 (Assinatura Equipe 1155_do_Ceará) = 0x00001155 (CONFIRMADA!)");
        else begin
            $display("  [FALHA] x31 = 0x%08h (Esperado: 0x00001155)", shadow_regs[31]);
            total_errors = total_errors + 1;
        end

        if ((shadow_regs[9] == 32'hDDCCBBAA) && (shadow_regs[5] == 32'hAA) &&
            (shadow_regs[6] == 32'hBB) && (shadow_regs[7] == 32'hCC) && (shadow_regs[8] == 32'hDD))
            $display("  [OK] DMEM: Reconstrução por Byte-Enables = 0xDDCCBBAA");
        else begin
            $display("  [FALHA] DMEM: x9 = 0x%08h (Esperado: 0xDDCCBBAA)", shadow_regs[9]);
            total_errors = total_errors + 1;
        end

        $display("================================================================================");
        if (total_errors == 0) begin
            $display(">>> [PASS] SUÍTE COMPLETA MASTER VALIDADA COM 100%% DE SUCESSO! <<<");
            $display(">>> CPI MÉDIO REAL DO RVBL-2 = %0.2f ciclos/instrução <<<", (1.0 * cycle_count) / instr_count);
        end else begin
            $display(">>> [FAIL] TESTE MASTER FALHOU COM %0d ERRO(S)! <<<", total_errors);
        end
        $display("================================================================================\n");

        $finish;
    end

endmodule