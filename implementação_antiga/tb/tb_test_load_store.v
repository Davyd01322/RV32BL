`timescale 1ns/1ps

// ==============================================================================
// ChampionCHIP eXperience - Fase 5
// Equipe: 1155_do_Ceará
// Integrantes: Francisco de Assis Barroso Sousa Filho & Davyd Pinheiro
// Processador: RVBL-2 (RV32BL2) - Multi-Ciclo RISC-V RV32I+Zmmul+Xicrc
//
// Testbench Oficial de Validação: tb_test_load_store.v
// Firmware Testado: firmware/test_load_store.s (Subsistema de Memória e LSU)
// Instruções Validadas: SW, LW, SH, LH, LHU, SB, LB, LBU e Byte-Enables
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

    initial begin
        for (i = 0; i < 512; i = i + 1) begin
            ai45.blk4870_33.imem_rom[i] = 32'h00000013;
        end

        ai45.blk4870_33.imem_rom[  0] = 32'h00000F13; // addi x30,x0,0
        ai45.blk4870_33.imem_rom[  1] = 32'h00000F93; // addi x31,x0,0
        ai45.blk4870_33.imem_rom[  2] = 32'h100100B7; // lui x1,0x10010
        ai45.blk4870_33.imem_rom[  3] = 32'h12345137; // lui x2,0x12345
        ai45.blk4870_33.imem_rom[  4] = 32'h67810113; // addi x2,x2,1656
        ai45.blk4870_33.imem_rom[  5] = 32'h0020A023; // sw x2,0(x1)
        ai45.blk4870_33.imem_rom[  6] = 32'h0000A183; // lw x3,0(x1)
        ai45.blk4870_33.imem_rom[  7] = 32'h00310463; // beq x2,x3,400024
        ai45.blk4870_33.imem_rom[  8] = 32'h001F0F13; // addi x30,x30,1
        ai45.blk4870_33.imem_rom[  9] = 32'hA5A5A237; // lui x4,0xa5a5a
        ai45.blk4870_33.imem_rom[ 10] = 32'h5A520213; // addi x4,x4,1445
        ai45.blk4870_33.imem_rom[ 11] = 32'h0040A223; // sw x4,4(x1)
        ai45.blk4870_33.imem_rom[ 12] = 32'h0040A283; // lw x5,4(x1)
        ai45.blk4870_33.imem_rom[ 13] = 32'h00520463; // beq x4,x5,40003c
        ai45.blk4870_33.imem_rom[ 14] = 32'h002F0F13; // addi x30,x30,2
        ai45.blk4870_33.imem_rom[ 15] = 32'h00008337; // lui x6,0x8
        ai45.blk4870_33.imem_rom[ 16] = 32'h00130313; // addi x6,x6,1
        ai45.blk4870_33.imem_rom[ 17] = 32'h00609423; // sh x6,8(x1)
        ai45.blk4870_33.imem_rom[ 18] = 32'h00809383; // lh x7,8(x1)
        ai45.blk4870_33.imem_rom[ 19] = 32'hFFFF8437; // lui x8,0xffff8
        ai45.blk4870_33.imem_rom[ 20] = 32'h00140413; // addi x8,x8,1
        ai45.blk4870_33.imem_rom[ 21] = 32'h00838463; // beq x7,x8,40005c
        ai45.blk4870_33.imem_rom[ 22] = 32'h003F0F13; // addi x30,x30,3
        ai45.blk4870_33.imem_rom[ 23] = 32'h0080D483; // lhu x9,8(x1)
        ai45.blk4870_33.imem_rom[ 24] = 32'h00930463; // beq x6,x9,400068
        ai45.blk4870_33.imem_rom[ 25] = 32'h004F0F13; // addi x30,x30,4
        ai45.blk4870_33.imem_rom[ 26] = 32'h00008537; // lui x10,0x8
        ai45.blk4870_33.imem_rom[ 27] = 32'hFFF50513; // addi x10,x10,-1
        ai45.blk4870_33.imem_rom[ 28] = 32'h00A09523; // sh x10,10(x1)
        ai45.blk4870_33.imem_rom[ 29] = 32'h00A09583; // lh x11,10(x1)
        ai45.blk4870_33.imem_rom[ 30] = 32'h00B50463; // beq x10,x11,400080
        ai45.blk4870_33.imem_rom[ 31] = 32'h005F0F13; // addi x30,x30,5
        ai45.blk4870_33.imem_rom[ 32] = 32'h08000613; // addi x12,x0,128
        ai45.blk4870_33.imem_rom[ 33] = 32'h00C08823; // sb x12,16(x1)
        ai45.blk4870_33.imem_rom[ 34] = 32'h01008683; // lb x13,16(x1)
        ai45.blk4870_33.imem_rom[ 35] = 32'hF8000713; // addi x14,x0,-128
        ai45.blk4870_33.imem_rom[ 36] = 32'h00E68463; // beq x13,x14,400098
        ai45.blk4870_33.imem_rom[ 37] = 32'h006F0F13; // addi x30,x30,6
        ai45.blk4870_33.imem_rom[ 38] = 32'h0100C783; // lbu x15,16(x1)
        ai45.blk4870_33.imem_rom[ 39] = 32'h08000813; // addi x16,x0,128
        ai45.blk4870_33.imem_rom[ 40] = 32'h01078463; // beq x15,x16,4000a8
        ai45.blk4870_33.imem_rom[ 41] = 32'h007F0F13; // addi x30,x30,7
        ai45.blk4870_33.imem_rom[ 42] = 32'h0200A023; // sw x0,32(x1)
        ai45.blk4870_33.imem_rom[ 43] = 32'h0AA00893; // addi x17,x0,170
        ai45.blk4870_33.imem_rom[ 44] = 32'h03108023; // sb x17,32(x1)
        ai45.blk4870_33.imem_rom[ 45] = 32'h0BB00913; // addi x18,x0,187
        ai45.blk4870_33.imem_rom[ 46] = 32'h032080A3; // sb x18,33(x1)
        ai45.blk4870_33.imem_rom[ 47] = 32'h0CC00993; // addi x19,x0,204
        ai45.blk4870_33.imem_rom[ 48] = 32'h03308123; // sb x19,34(x1)
        ai45.blk4870_33.imem_rom[ 49] = 32'h0DD00A13; // addi x20,x0,221
        ai45.blk4870_33.imem_rom[ 50] = 32'h034081A3; // sb x20,35(x1)
        ai45.blk4870_33.imem_rom[ 51] = 32'h0200AA83; // lw x21,32(x1)
        ai45.blk4870_33.imem_rom[ 52] = 32'hDDCCBB37; // lui x22,0xddccb
        ai45.blk4870_33.imem_rom[ 53] = 32'hBAAB0B13; // addi x22,x22,-1110
        ai45.blk4870_33.imem_rom[ 54] = 32'hDDCCCB37; // lui x22,0xddccc
        ai45.blk4870_33.imem_rom[ 55] = 32'hBAAB0B13; // addi x22,x22,-1110
        ai45.blk4870_33.imem_rom[ 56] = 32'h016A8463; // beq x21,x22,4000e8
        ai45.blk4870_33.imem_rom[ 57] = 32'h008F0F13; // addi x30,x30,8
        ai45.blk4870_33.imem_rom[ 58] = 32'h000F1663; // bne x30,x0,4000f4
        ai45.blk4870_33.imem_rom[ 59] = 32'h00001FB7; // lui x31,0x1
        ai45.blk4870_33.imem_rom[ 60] = 32'h155F8F93; // addi x31,x31,341
        ai45.blk4870_33.imem_rom[ 61] = 32'h0000006F; // jal x0,4000f4
    end

    always @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            cycle_count <= 0;
            instr_count <= 0;
            wb_count    <= 0;
            for (i = 0; i < 32; i = i + 1) shadow_regs[i] <= 0;
        end else begin
            cycle_count <= cycle_count + 1;
            if (ai45.blkProj15849_12.state_o == 3'd0) instr_count <= instr_count + 1;
            if (ai45.blkProj15847_11.we && (ai45.blkProj15847_11.wa != 5'd0)) begin
                shadow_regs[ai45.blkProj15847_11.wa] <= ai45.blkProj15847_11.wd;
                wb_count <= wb_count + 1;
            end
        end
    end

    initial begin
        $dumpfile("test_load_store.vcd");
        $dumpvars(0, testbench);

        $display("================================================================================");
        $display("  TESTBENCH DE VALIDAÇÃO: firmware/test_load_store.s (LSU e Memória de Dados)");
        $display("================================================================================");

        rst_i = 1;
        #40;
        @(negedge clk_i);
        rst_i = 0;
        $display("[%7t ns] Reset liberado! Processador iniciando execução em 0x00400000...", $time);

        while (!program_halted && (cycle_count < 1000)) begin
            @(posedge clk_i);
            if (!rst_i && (ai45.blk4869_34.pc_o == 32'h004000F4)) begin
                repeat (4) @(posedge clk_i);
                program_halted = 1;
            end
        end

        if (!program_halted) begin
            $display("[ERRO FATAL] TIMEOUT! PC final = 0x%08h (esperado: 0x004000F4)", ai45.blk4869_34.pc_o);
            total_errors = total_errors + 1;
        end else begin
            $display("[%7t ns] Loop de finalização (.L_halt @ 0x004000F4) alcançado!", $time);
        end

        // Verificações
        if (shadow_regs[30] == 32'h0)
            $display("  [OK] x30 (Contador de Falhas) = 0x00000000 (100%% das operações de memória passaram)");
        else begin
            $display("  [FALHA] x30 = 0x%08h! Ocorreram falhas nas instruções Load/Store.", shadow_regs[30]);
            total_errors = total_errors + 1;
        end

        if (shadow_regs[31] == 32'h00001155)
            $display("  [OK] x31 (Assinatura Equipe 1155_do_Ceará) = 0x00001155 (CONFIRMADA!)");
        else begin
            $display("  [FALHA] x31 = 0x%08h (Esperado: 0x00001155)", shadow_regs[31]);
            total_errors = total_errors + 1;
        end

        // Verificação do teste de integridade de byte-enables: x21 deve ser 0xDDCCBBAA
        if (shadow_regs[21] == 32'hDDCCBBAA)
            $display("  [OK] Integridade de Byte-Enables comprovada! Palavra reconstruída = 0xDDCCBBAA");
        else begin
            $display("  [FALHA] Corrupção de bytes adjacentes na SRAM! x21 = 0x%08h (Esperado: 0xDDCCBBAA)", shadow_regs[21]);
            total_errors = total_errors + 1;
        end

        $display("\n================================================================================");
        if (total_errors == 0)
            $display(">>> [PASS] SUBSISTEMA DE MEMÓRIA E LSU VALIDADOS COM SUCESSO! CPI = %0.2f <<<", (1.0*cycle_count)/instr_count);
        else
            $display(">>> [FAIL] TESTE DE MEMÓRIA E LSU FALHOU! <<<");
        $display("================================================================================\n");

        $finish;
    end

endmodule
