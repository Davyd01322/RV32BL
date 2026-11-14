`timescale 1ns/1ps

// ==============================================================================
// ChampionCHIP eXperience - Fase 5
// Equipe: 1155_do_Ceará
// Integrantes: Francisco de Assis Barroso Sousa Filho & Davyd Pinheiro
// Processador: RVBL-2 (RV32BL2) - Multi-Ciclo RISC-V RV32I+Zmmul+Xicrc
//
// Testbench Oficial de Validação: tb_test_gpio.v
// Firmware Testado: firmware/test_gpio.s (Controlador MMIO GPIO nos pinos externos)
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
        ai45.blk4870_33.imem_rom[  2] = 32'h100120B7; // lui x1,0x10012
        ai45.blk4870_33.imem_rom[  3] = 32'h0FF00113; // addi x2,x0,255
        ai45.blk4870_33.imem_rom[  4] = 32'h0020A223; // sw x2,4(x1)
        ai45.blk4870_33.imem_rom[  5] = 32'h0040A183; // lw x3,4(x1)
        ai45.blk4870_33.imem_rom[  6] = 32'h0FF1F193; // andi x3,x3,255
        ai45.blk4870_33.imem_rom[  7] = 32'h00310463; // beq x2,x3,400024
        ai45.blk4870_33.imem_rom[  8] = 32'h001F0F13; // addi x30,x30,1
        ai45.blk4870_33.imem_rom[  9] = 32'h0A500213; // addi x4,x0,165
        ai45.blk4870_33.imem_rom[ 10] = 32'h0040A023; // sw x4,0(x1)
        ai45.blk4870_33.imem_rom[ 11] = 32'h00C0A283; // lw x5,12(x1)
        ai45.blk4870_33.imem_rom[ 12] = 32'h0FF2F293; // andi x5,x5,255
        ai45.blk4870_33.imem_rom[ 13] = 32'h00520463; // beq x4,x5,40003c
        ai45.blk4870_33.imem_rom[ 14] = 32'h002F0F13; // addi x30,x30,2
        ai45.blk4870_33.imem_rom[ 15] = 32'h05A00313; // addi x6,x0,90
        ai45.blk4870_33.imem_rom[ 16] = 32'h0060A623; // sw x6,12(x1)
        ai45.blk4870_33.imem_rom[ 17] = 32'h00C0A383; // lw x7,12(x1)
        ai45.blk4870_33.imem_rom[ 18] = 32'h0FF3F393; // andi x7,x7,255
        ai45.blk4870_33.imem_rom[ 19] = 32'h00730463; // beq x6,x7,400054
        ai45.blk4870_33.imem_rom[ 20] = 32'h003F0F13; // addi x30,x30,3
        ai45.blk4870_33.imem_rom[ 21] = 32'h00F00413; // addi x8,x0,15
        ai45.blk4870_33.imem_rom[ 22] = 32'h0080A223; // sw x8,4(x1)
        ai45.blk4870_33.imem_rom[ 23] = 32'h0040A483; // lw x9,4(x1)
        ai45.blk4870_33.imem_rom[ 24] = 32'h0FF4F493; // andi x9,x9,255
        ai45.blk4870_33.imem_rom[ 25] = 32'h00940463; // beq x8,x9,40006c
        ai45.blk4870_33.imem_rom[ 26] = 32'h004F0F13; // addi x30,x30,4
        ai45.blk4870_33.imem_rom[ 27] = 32'h0000A223; // sw x0,4(x1)
        ai45.blk4870_33.imem_rom[ 28] = 32'h0040A503; // lw x10,4(x1)
        ai45.blk4870_33.imem_rom[ 29] = 32'h0FF57513; // andi x10,x10,255
        ai45.blk4870_33.imem_rom[ 30] = 32'h00050463; // beq x10,x0,400080
        ai45.blk4870_33.imem_rom[ 31] = 32'h005F0F13; // addi x30,x30,5
        ai45.blk4870_33.imem_rom[ 32] = 32'h000F1663; // bne x30,x0,40008c
        ai45.blk4870_33.imem_rom[ 33] = 32'h00001FB7; // lui x31,0x1
        ai45.blk4870_33.imem_rom[ 34] = 32'h155F8F93; // addi x31,x31,341
        ai45.blk4870_33.imem_rom[ 35] = 32'h0000006F; // jal x0,40008c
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
        $dumpfile("test_gpio.vcd");
        $dumpvars(0, testbench);

        $display("================================================================================");
        $display("  TESTBENCH DE VALIDAÇÃO: firmware/test_gpio.s (Controlador MMIO GPIO)");
        $display("================================================================================");

        rst_i = 1;
        #40;
        @(negedge clk_i);
        rst_i = 0;
        $display("[%7t ns] Reset liberado! Processador iniciando execução em 0x00400000...", $time);

        while (!program_halted && (cycle_count < 800)) begin
            @(posedge clk_i);
            if (!rst_i && (ai45.blk4869_34.pc_o == 32'h0040008C)) begin
                repeat (4) @(posedge clk_i);
                program_halted = 1;
            end
        end

        if (!program_halted) begin
            $display("[ERRO FATAL] TIMEOUT! PC final = 0x%08h (esperado: 0x0040008C)", ai45.blk4869_34.pc_o);
            total_errors = total_errors + 1;
        end else begin
            $display("[%7t ns] Loop de finalização (.L_halt @ 0x0040008C) alcançado!", $time);
        end

        // Verificações
        if (shadow_regs[30] == 32'h0)
            $display("  [OK] x30 (Contador de Falhas) = 0x00000000 (100%% das operações GPIO passaram)");
        else begin
            $display("  [FALHA] x30 = 0x%08h! Ocorreram falhas nas operações MMIO GPIO.", shadow_regs[30]);
            total_errors = total_errors + 1;
        end

        if (shadow_regs[31] == 32'h00001155)
            $display("  [OK] x31 (Assinatura Equipe 1155_do_Ceará) = 0x00001155 (CONFIRMADA!)");
        else begin
            $display("  [FALHA] x31 = 0x%08h (Esperado: 0x00001155)", shadow_regs[31]);
            total_errors = total_errors + 1;
        end

        $display("\n================================================================================");
        if (total_errors == 0)
            $display(">>> [PASS] CONTROLADOR MMIO GPIO VALIDADO COM SUCESSO! CPI = %0.2f <<<", (1.0*cycle_count)/instr_count);
        else
            $display(">>> [FAIL] TESTE DO CONTROLADOR MMIO GPIO FALHOU! <<<");
        $display("================================================================================\n");

        $finish;
    end

endmodule
