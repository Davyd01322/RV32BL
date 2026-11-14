`timescale 1ns/1ps

// ==============================================================================
// ChampionCHIP eXperience - Fase 5
// Equipe: 1155_do_Ceará
// Integrantes: Francisco de Assis Barroso Sousa Filho & Davyd Pinheiro
// Processador: RVBL-2 (RV32BL2) - Multi-Ciclo RISC-V RV32I+Zmmul+Xicrc
//
// Testbench Oficial de Validação: tb_test_xicrc.v
// Firmware Testado: firmware/test_xicrc.s (Acelerador de Hardware CRC-16 Xicrc)
// Instruções Validadas: CRCB, CRCH, CRCW
// ==============================================================================

module testbench();

    reg        clk_i   = 0;
    reg        rst_i   = 1;
    reg        rx_i    = 1;
    wire       tx_o;
    wire [7:0] pins_io;

    always #10 clk_i = ~clk_i;

    top ai45 (
        .clk_i(clk_i),
        .rst_i(rst_i),
        .rx_i(rx_i),
        .tx_o(tx_o),
        .pins_io(pins_io)
    );

    integer cycle_count    = 0;
    integer instr_count    = 0;
    integer wb_count       = 0;
    integer total_errors   = 0;
    reg     program_halted = 0;
    integer i;

    reg [31:0] shadow_regs [0:31];
    always @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            for (i = 0; i < 32; i = i + 1)
                shadow_regs[i] <= 32'h00000000;
        end else if (ai45.blkProj15847_11.we && (ai45.blkProj15847_11.wa != 5'd0)) begin
            shadow_regs[ai45.blkProj15847_11.wa] <= ai45.blkProj15847_11.wd;
        end
    end


    initial begin
        for (i = 0; i < 512; i = i + 1) begin
            ai45.blk4870_33.imem_rom[i] = 32'h00000013;
        end

        // Firmware: test_xicrc (69 instruções geradas a partir de 0x00400000)
        ai45.blk4870_33.imem_rom[  0] = 32'h00000F13; // [0x00400000] addi	x30,x0,0
        ai45.blk4870_33.imem_rom[  1] = 32'h00000F93; // [0x00400004] addi	x31,x0,0
        ai45.blk4870_33.imem_rom[  2] = 32'h03100093; // [0x00400008] addi	x1,x0,49
        ai45.blk4870_33.imem_rom[  3] = 32'h00000113; // [0x0040000C] addi	x2,x0,0
        ai45.blk4870_33.imem_rom[  4] = 32'h802081B3; // [0x00400010] .insn	4, 0x802081b3
        ai45.blk4870_33.imem_rom[  5] = 32'h00002237; // [0x00400014] lui	x4,0x2
        ai45.blk4870_33.imem_rom[  6] = 32'h67220213; // [0x00400018] addi	x4,x4,1650 # 2672 <_start-0x3fd98e>
        ai45.blk4870_33.imem_rom[  7] = 32'h00418463; // [0x0040001C] beq	x3,x4,400024 <_start+0x24>
        ai45.blk4870_33.imem_rom[  8] = 32'h001F0F13; // [0x00400020] addi	x30,x30,1
        ai45.blk4870_33.imem_rom[  9] = 32'h04100093; // [0x00400024] addi	x1,x0,65
        ai45.blk4870_33.imem_rom[ 10] = 32'hFFF00113; // [0x00400028] addi	x2,x0,-1
        ai45.blk4870_33.imem_rom[ 11] = 32'h802081B3; // [0x0040002C] .insn	4, 0x802081b3
        ai45.blk4870_33.imem_rom[ 12] = 32'h0000C237; // [0x00400030] lui	x4,0xc
        ai45.blk4870_33.imem_rom[ 13] = 32'h91520213; // [0x00400034] addi	x4,x4,-1771 # b915 <_start-0x3f46eb>
        ai45.blk4870_33.imem_rom[ 14] = 32'h00418463; // [0x00400038] beq	x3,x4,400040 <_start+0x40>
        ai45.blk4870_33.imem_rom[ 15] = 32'h002F0F13; // [0x0040003C] addi	x30,x30,2
        ai45.blk4870_33.imem_rom[ 16] = 32'h000010B7; // [0x00400040] lui	x1,0x1
        ai45.blk4870_33.imem_rom[ 17] = 32'h23408093; // [0x00400044] addi	x1,x1,564 # 1234 <_start-0x3fedcc>
        ai45.blk4870_33.imem_rom[ 18] = 32'h00000113; // [0x00400048] addi	x2,x0,0
        ai45.blk4870_33.imem_rom[ 19] = 32'h802091B3; // [0x0040004C] .insn	4, 0x802091b3
        ai45.blk4870_33.imem_rom[ 20] = 32'h00001237; // [0x00400050] lui	x4,0x1
        ai45.blk4870_33.imem_rom[ 21] = 32'h3C620213; // [0x00400054] addi	x4,x4,966 # 13c6 <_start-0x3fec3a>
        ai45.blk4870_33.imem_rom[ 22] = 32'h00418463; // [0x00400058] beq	x3,x4,400060 <_start+0x60>
        ai45.blk4870_33.imem_rom[ 23] = 32'h003F0F13; // [0x0040005C] addi	x30,x30,3
        ai45.blk4870_33.imem_rom[ 24] = 32'h343330B7; // [0x00400060] lui	x1,0x34333
        ai45.blk4870_33.imem_rom[ 25] = 32'h23108093; // [0x00400064] addi	x1,x1,561 # 34333231 <_start+0x33f33231>
        ai45.blk4870_33.imem_rom[ 26] = 32'h00000113; // [0x00400068] addi	x2,x0,0
        ai45.blk4870_33.imem_rom[ 27] = 32'h8020A1B3; // [0x0040006C] .insn	4, 0x8020a1b3
        ai45.blk4870_33.imem_rom[ 28] = 32'h00004237; // [0x00400070] lui	x4,0x4
        ai45.blk4870_33.imem_rom[ 29] = 32'hF6820213; // [0x00400074] addi	x4,x4,-152 # 3f68 <_start-0x3fc098>
        ai45.blk4870_33.imem_rom[ 30] = 32'h00418463; // [0x00400078] beq	x3,x4,400080 <_start+0x80>
        ai45.blk4870_33.imem_rom[ 31] = 32'h004F0F13; // [0x0040007C] addi	x30,x30,4
        ai45.blk4870_33.imem_rom[ 32] = 32'hA5A5A0B7; // [0x00400080] lui	x1,0xa5a5a
        ai45.blk4870_33.imem_rom[ 33] = 32'h5A508093; // [0x00400084] addi	x1,x1,1445 # a5a5a5a5 <_start+0xa565a5a5>
        ai45.blk4870_33.imem_rom[ 34] = 32'h00001137; // [0x00400088] lui	x2,0x1
        ai45.blk4870_33.imem_rom[ 35] = 32'h15510113; // [0x0040008C] addi	x2,x2,341 # 1155 <_start-0x3feeab>
        ai45.blk4870_33.imem_rom[ 36] = 32'h8020A1B3; // [0x00400090] .insn	4, 0x8020a1b3
        ai45.blk4870_33.imem_rom[ 37] = 32'h0000E237; // [0x00400094] lui	x4,0xe
        ai45.blk4870_33.imem_rom[ 38] = 32'hFB620213; // [0x00400098] addi	x4,x4,-74 # dfb6 <_start-0x3f204a>
        ai45.blk4870_33.imem_rom[ 39] = 32'h00418463; // [0x0040009C] beq	x3,x4,4000a4 <_start+0xa4>
        ai45.blk4870_33.imem_rom[ 40] = 32'h005F0F13; // [0x004000A0] addi	x30,x30,5
        ai45.blk4870_33.imem_rom[ 41] = 32'h00000293; // [0x004000A4] addi	x5,x0,0
        ai45.blk4870_33.imem_rom[ 42] = 32'h03100313; // [0x004000A8] addi	x6,x0,49
        ai45.blk4870_33.imem_rom[ 43] = 32'h805302B3; // [0x004000AC] .insn	4, 0x805302b3
        ai45.blk4870_33.imem_rom[ 44] = 32'h805302B3; // [0x004000B0] .insn	4, 0x805302b3
        ai45.blk4870_33.imem_rom[ 45] = 32'h03500313; // [0x004000B4] addi	x6,x0,53
        ai45.blk4870_33.imem_rom[ 46] = 32'h805302B3; // [0x004000B8] .insn	4, 0x805302b3
        ai45.blk4870_33.imem_rom[ 47] = 32'h805302B3; // [0x004000BC] .insn	4, 0x805302b3
        ai45.blk4870_33.imem_rom[ 48] = 32'h00000393; // [0x004000C0] addi	x7,x0,0
        ai45.blk4870_33.imem_rom[ 49] = 32'h00003437; // [0x004000C4] lui	x8,0x3
        ai45.blk4870_33.imem_rom[ 50] = 32'h13140413; // [0x004000C8] addi	x8,x8,305 # 3131 <_start-0x3fcecf>
        ai45.blk4870_33.imem_rom[ 51] = 32'h807413B3; // [0x004000CC] .insn	4, 0x807413b3
        ai45.blk4870_33.imem_rom[ 52] = 32'h00003437; // [0x004000D0] lui	x8,0x3
        ai45.blk4870_33.imem_rom[ 53] = 32'h53540413; // [0x004000D4] addi	x8,x8,1333 # 3535 <_start-0x3fcacb>
        ai45.blk4870_33.imem_rom[ 54] = 32'h807413B3; // [0x004000D8] .insn	4, 0x807413b3
        ai45.blk4870_33.imem_rom[ 55] = 32'h313134B7; // [0x004000DC] lui	x9,0x31313
        ai45.blk4870_33.imem_rom[ 56] = 32'h53548493; // [0x004000E0] addi	x9,x9,1333 # 31313535 <_start+0x30f13535>
        ai45.blk4870_33.imem_rom[ 57] = 32'h8004A533; // [0x004000E4] .insn	4, 0x8004a533
        ai45.blk4870_33.imem_rom[ 58] = 32'h000035B7; // [0x004000E8] lui	x11,0x3
        ai45.blk4870_33.imem_rom[ 59] = 32'h45E58593; // [0x004000EC] addi	x11,x11,1118 # 345e <_start-0x3fcba2>
        ai45.blk4870_33.imem_rom[ 60] = 32'h00B29863; // [0x004000F0] bne	x5,x11,400100 <_start+0x100>
        ai45.blk4870_33.imem_rom[ 61] = 32'h00B39663; // [0x004000F4] bne	x7,x11,400100 <_start+0x100>
        ai45.blk4870_33.imem_rom[ 62] = 32'h00B51463; // [0x004000F8] bne	x10,x11,400100 <_start+0x100>
        ai45.blk4870_33.imem_rom[ 63] = 32'h00000463; // [0x004000FC] beq	x0,x0,400104 <_start+0x104>
        ai45.blk4870_33.imem_rom[ 64] = 32'h006F0F13; // [0x00400100] addi	x30,x30,6
        ai45.blk4870_33.imem_rom[ 65] = 32'h000F1663; // [0x00400104] bne	x30,x0,400110 <_start+0x110>
        ai45.blk4870_33.imem_rom[ 66] = 32'h00001FB7; // [0x00400108] lui	x31,0x1
        ai45.blk4870_33.imem_rom[ 67] = 32'h155F8F93; // [0x0040010C] addi	x31,x31,341 # 1155 <_start-0x3feeab>
        ai45.blk4870_33.imem_rom[ 68] = 32'h0000006F; // [0x00400110] jal	x0,400110 <_start+0x110>




                $dumpfile("test_xicrc.vcd");
        $dumpvars(0, testbench);
        $display("================================================================================");
        $display("  TESTBENCH DE VALIDAÇÃO: firmware/test_xicrc.s (Acelerador CRC-16 Xicrc)");
        $display("================================================================================");

        rst_i = 1;
        #40;
        @(negedge clk_i);
        rst_i = 0;
        $display("[%7t ns] Reset liberado! Processador iniciando execução em 0x00400000...", $time);

        while (!program_halted && (cycle_count < 1000)) begin
            @(posedge clk_i);
            if (!rst_i && (ai45.blk4869_34.pc_o == 32'h00400110)) begin
                repeat (4) @(posedge clk_i);
                program_halted = 1;
            end
        end

        if (!program_halted) begin
            $display("[ERRO FATAL] TIMEOUT! PC final = 0x%08h (esperado: 0x00400110)", ai45.blk4869_34.pc_o);
            total_errors = total_errors + 1;
        end else begin
            $display("[%7t ns] Loop de finalização (.L_halt @ 0x00400110) alcançado!", $time);
        end

        // Verificações
        if (shadow_regs[30] == 32'h0)
            $display("  [OK] x30 (Contador de Falhas) = 0x00000000 (100%% das operações CRC passaram)");
        else begin
            $display("  [FALHA] x30 = 0x%08h! Ocorreram falhas nas instruções Xicrc.", shadow_regs[30]);
            total_errors = total_errors + 1;
        end

        if (shadow_regs[31] == 32'h00001155)
            $display("  [OK] x31 (Assinatura Equipe 1155_do_Ceará) = 0x00001155 (CONFIRMADA!)");
        else begin
            $display("  [FALHA] x31 = 0x%08h (Esperado: 0x00001155)", shadow_regs[31]);
            total_errors = total_errors + 1;
        end

        // Verificação de equivalência da string "1155" (0x345E)
        if (shadow_regs[5] == 32'h0000345E && shadow_regs[7] == 32'h0000345E && shadow_regs[10] == 32'h0000345E)
            $display("  [OK] Equivalência 4x CRCB == 2x CRCH == 1x CRCW comprovada! CRC(\"1155\") = 0x345E");
        else begin
            $display("  [FALHA] Divergência na equivalência! x5=0x%h, x7=0x%h, x10=0x%h",
                     shadow_regs[5], shadow_regs[7], shadow_regs[10]);
            total_errors = total_errors + 1;
        end

        $display("\n================================================================================");
        if (total_errors == 0)
            $display(">>> [PASS] ACELERADOR XICRC VALIDADO COM SUCESSO! CPI = %0.2f <<<", (1.0*cycle_count)/instr_count);
        else
            $display(">>> [FAIL] TESTE DO ACELERADOR XICRC FALHOU! <<<");
        $display("================================================================================\n");

        $finish;
    end

endmodule
