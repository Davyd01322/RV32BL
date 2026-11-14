`timescale 1ns/1ps

// ==============================================================================
// ChampionCHIP eXperience - Fase 5
// Equipe: 1155_do_Ceará
// Integrantes: Francisco de Assis Barroso Sousa Filho & Davyd Pinheiro
// Processador: RVBL-2 (RV32BL2) - Multi-Ciclo RISC-V RV32I+Zmmul+Xicrc
//
// Testbench Oficial de Validação: tb_test_zmmul.v
// Firmware Testado: firmware/test_zmmul.s (Extensão Aceleradora de Multiplicação Zmmul)
// Instruções Validadas: MUL, MULH, MULHSU, MULHU
// ==============================================================================

module testbench();

    // Sinais da interface do chip top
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
    integer cycle_count    = 0;
    integer instr_count    = 0;
    integer wb_count       = 0;
    integer total_errors   = 0;
    reg     program_halted = 0;
    integer i;

    // Banco de registradores sombra
    reg [31:0] shadow_regs [0:31];

    // ==========================================================================
    // Carga Autônoma do Firmware test_zmmul na ROM
    // ==========================================================================
    initial begin
        // Inicializa ROM com NOPs e carrega estaticamente as 85 instruções
        for (i = 0; i < 512; i = i + 1) begin
            ai45.blk4870_33.imem_rom[i] = 32'h00000013; // NOP
        end

        ai45.blk4870_33.imem_rom[  0] = 32'h00000F13; // [0x00400000] addi	x30,x0,0
        ai45.blk4870_33.imem_rom[  1] = 32'h00000F93; // [0x00400004] addi	x31,x0,0
        ai45.blk4870_33.imem_rom[  2] = 32'h00A00093; // [0x00400008] addi	x1,x0,10
        ai45.blk4870_33.imem_rom[  3] = 32'h01400113; // [0x0040000C] addi	x2,x0,20
        ai45.blk4870_33.imem_rom[  4] = 32'h022081B3; // [0x00400010] mul	x3,x1,x2
        ai45.blk4870_33.imem_rom[  5] = 32'h0C800213; // [0x00400014] addi	x4,x0,200
        ai45.blk4870_33.imem_rom[  6] = 32'h00418463; // [0x00400018] beq	x3,x4,400020 <_start+0x20>
        ai45.blk4870_33.imem_rom[  7] = 32'h001F0F13; // [0x0040001C] addi	x30,x30,1
        ai45.blk4870_33.imem_rom[  8] = 32'h48300093; // [0x00400020] addi	x1,x0,1155
        ai45.blk4870_33.imem_rom[  9] = 32'h3E800113; // [0x00400024] addi	x2,x0,1000
        ai45.blk4870_33.imem_rom[ 10] = 32'h022081B3; // [0x00400028] mul	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 11] = 32'h0011A237; // [0x0040002C] lui	x4,0x11a
        ai45.blk4870_33.imem_rom[ 12] = 32'hFB820213; // [0x00400030] addi	x4,x4,-72
        ai45.blk4870_33.imem_rom[ 13] = 32'h00418463; // [0x00400034] beq	x3,x4,40003c <_start+0x3c>
        ai45.blk4870_33.imem_rom[ 14] = 32'h002F0F13; // [0x00400038] addi	x30,x30,2
        ai45.blk4870_33.imem_rom[ 15] = 32'hFFF00093; // [0x0040003C] addi	x1,x0,-1
        ai45.blk4870_33.imem_rom[ 16] = 32'h00500113; // [0x00400040] addi	x2,x0,5
        ai45.blk4870_33.imem_rom[ 17] = 32'h022081B3; // [0x00400044] mul	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 18] = 32'hFFB00213; // [0x00400048] addi	x4,x0,-5
        ai45.blk4870_33.imem_rom[ 19] = 32'h00418463; // [0x0040004C] beq	x3,x4,400054 <_start+0x54>
        ai45.blk4870_33.imem_rom[ 20] = 32'h003F0F13; // [0x00400050] addi	x30,x30,3
        ai45.blk4870_33.imem_rom[ 21] = 32'hFFF00093; // [0x00400054] addi	x1,x0,-1
        ai45.blk4870_33.imem_rom[ 22] = 32'hFFF00113; // [0x00400058] addi	x2,x0,-1
        ai45.blk4870_33.imem_rom[ 23] = 32'h022081B3; // [0x0040005C] mul	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 24] = 32'h00100213; // [0x00400060] addi	x4,x0,1
        ai45.blk4870_33.imem_rom[ 25] = 32'h00418463; // [0x00400064] beq	x3,x4,40006c <_start+0x6c>
        ai45.blk4870_33.imem_rom[ 26] = 32'h004F0F13; // [0x00400068] addi	x30,x30,4
        ai45.blk4870_33.imem_rom[ 27] = 32'h800000B7; // [0x0040006C] lui	x1,0x80000
        ai45.blk4870_33.imem_rom[ 28] = 32'hFFF08093; // [0x00400070] addi	x1,x1,-1
        ai45.blk4870_33.imem_rom[ 29] = 32'h00200113; // [0x00400074] addi	x2,x0,2
        ai45.blk4870_33.imem_rom[ 30] = 32'h022081B3; // [0x00400078] mul	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 31] = 32'hFFE00213; // [0x0040007C] addi	x4,x0,-2
        ai45.blk4870_33.imem_rom[ 32] = 32'h00418463; // [0x00400080] beq	x3,x4,400088 <_start+0x88>
        ai45.blk4870_33.imem_rom[ 33] = 32'h005F0F13; // [0x00400084] addi	x30,x30,5
        ai45.blk4870_33.imem_rom[ 34] = 32'h00A00093; // [0x00400088] addi	x1,x0,10
        ai45.blk4870_33.imem_rom[ 35] = 32'h01400113; // [0x0040008C] addi	x2,x0,20
        ai45.blk4870_33.imem_rom[ 36] = 32'h022091B3; // [0x00400090] mulh	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 37] = 32'h00018463; // [0x00400094] beq	x3,x0,40009c <_start+0x9c>
        ai45.blk4870_33.imem_rom[ 38] = 32'h006F0F13; // [0x00400098] addi	x30,x30,6
        ai45.blk4870_33.imem_rom[ 39] = 32'hFFF00093; // [0x0040009C] addi	x1,x0,-1
        ai45.blk4870_33.imem_rom[ 40] = 32'h00500113; // [0x004000A0] addi	x2,x0,5
        ai45.blk4870_33.imem_rom[ 41] = 32'h022091B3; // [0x004000A4] mulh	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 42] = 32'hFFF00213; // [0x004000A8] addi	x4,x0,-1
        ai45.blk4870_33.imem_rom[ 43] = 32'h00418463; // [0x004000AC] beq	x3,x4,4000b4 <_start+0xb4>
        ai45.blk4870_33.imem_rom[ 44] = 32'h007F0F13; // [0x004000B0] addi	x30,x30,7
        ai45.blk4870_33.imem_rom[ 45] = 32'h800000B7; // [0x004000B4] lui	x1,0x80000
        ai45.blk4870_33.imem_rom[ 46] = 32'h80000137; // [0x004000B8] lui	x2,0x80000
        ai45.blk4870_33.imem_rom[ 47] = 32'h022091B3; // [0x004000BC] mulh	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 48] = 32'h40000237; // [0x004000C0] lui	x4,0x40000
        ai45.blk4870_33.imem_rom[ 49] = 32'h00418463; // [0x004000C4] beq	x3,x4,4000cc <_start+0xcc>
        ai45.blk4870_33.imem_rom[ 50] = 32'h008F0F13; // [0x004000C8] addi	x30,x30,8
        ai45.blk4870_33.imem_rom[ 51] = 32'hFFF00093; // [0x004000CC] addi	x1,x0,-1
        ai45.blk4870_33.imem_rom[ 52] = 32'h00500113; // [0x004000D0] addi	x2,x0,5
        ai45.blk4870_33.imem_rom[ 53] = 32'h0220A1B3; // [0x004000D4] mulhsu	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 54] = 32'hFFF00213; // [0x004000D8] addi	x4,x0,-1
        ai45.blk4870_33.imem_rom[ 55] = 32'h00418463; // [0x004000DC] beq	x3,x4,4000e4 <_start+0xe4>
        ai45.blk4870_33.imem_rom[ 56] = 32'h009F0F13; // [0x004000E0] addi	x30,x30,9
        ai45.blk4870_33.imem_rom[ 57] = 32'h800000B7; // [0x004000E4] lui	x1,0x80000
        ai45.blk4870_33.imem_rom[ 58] = 32'h80000137; // [0x004000E8] lui	x2,0x80000
        ai45.blk4870_33.imem_rom[ 59] = 32'h0220A1B3; // [0x004000EC] mulhsu	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 60] = 32'hC0000237; // [0x004000F0] lui	x4,0xc0000
        ai45.blk4870_33.imem_rom[ 61] = 32'h00418463; // [0x004000F4] beq	x3,x4,4000fc <_start+0xfc>
        ai45.blk4870_33.imem_rom[ 62] = 32'h00AF0F13; // [0x004000F8] addi	x30,x30,10
        ai45.blk4870_33.imem_rom[ 63] = 32'hFFF00093; // [0x004000FC] addi	x1,x0,-1
        ai45.blk4870_33.imem_rom[ 64] = 32'h00500113; // [0x00400100] addi	x2,x0,5
        ai45.blk4870_33.imem_rom[ 65] = 32'h0220B1B3; // [0x00400104] mulhu	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 66] = 32'h00400213; // [0x00400108] addi	x4,x0,4
        ai45.blk4870_33.imem_rom[ 67] = 32'h00418463; // [0x0040010C] beq	x3,x4,400114 <_start+0x114>
        ai45.blk4870_33.imem_rom[ 68] = 32'h00BF0F13; // [0x00400110] addi	x30,x30,11
        ai45.blk4870_33.imem_rom[ 69] = 32'hFFF00093; // [0x00400114] addi	x1,x0,-1
        ai45.blk4870_33.imem_rom[ 70] = 32'hFFF00113; // [0x00400118] addi	x2,x0,-1
        ai45.blk4870_33.imem_rom[ 71] = 32'h0220B1B3; // [0x0040011C] mulhu	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 72] = 32'hFFE00213; // [0x00400120] addi	x4,x0,-2
        ai45.blk4870_33.imem_rom[ 73] = 32'h00418463; // [0x00400124] beq	x3,x4,40012c <_start+0x12c>
        ai45.blk4870_33.imem_rom[ 74] = 32'h00CF0F13; // [0x00400128] addi	x30,x30,12
        ai45.blk4870_33.imem_rom[ 75] = 32'h800000B7; // [0x0040012C] lui	x1,0x80000
        ai45.blk4870_33.imem_rom[ 76] = 32'h80000137; // [0x00400130] lui	x2,0x80000
        ai45.blk4870_33.imem_rom[ 77] = 32'h0220B1B3; // [0x00400134] mulhu	x3,x1,x2
        ai45.blk4870_33.imem_rom[ 78] = 32'h40000237; // [0x00400138] lui	x4,0x40000
        ai45.blk4870_33.imem_rom[ 79] = 32'h00418463; // [0x0040013C] beq	x3,x4,400144 <_start+0x144>
        ai45.blk4870_33.imem_rom[ 80] = 32'h00DF0F13; // [0x00400140] addi	x30,x30,13
        ai45.blk4870_33.imem_rom[ 81] = 32'h000F1663; // [0x00400144] bne	x30,x0,400150 <_start+0x150>
        ai45.blk4870_33.imem_rom[ 82] = 32'h00001FB7; // [0x00400148] lui	x31,0x1
        ai45.blk4870_33.imem_rom[ 83] = 32'h155F8F93; // [0x0040014C] addi	x31,x31,341
        ai45.blk4870_33.imem_rom[ 84] = 32'h0000006F; // [0x00400150] jal	x0,400150 <_start+0x150>
    end

    // Monitoramento de clock e writeback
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

    // Sequência de teste
    initial begin
        $dumpfile("test_zmmul.vcd");
        $dumpvars(0, testbench);

        $display("================================================================================");
        $display("  TESTBENCH DE VALIDAÇÃO: firmware/test_zmmul.s (Extensão Multiplicador Zmmul)");
        $display("================================================================================");

        rst_i = 1;
        #40;
        @(negedge clk_i);
        rst_i = 0;
        $display("[%7t ns] Reset liberado! Processador iniciando execução em 0x00400000...", $time);

        // Aguarda término em .L_halt (0x00400150) ou timeout de 1000 ciclos
        while (!program_halted && (cycle_count < 1000)) begin
            @(posedge clk_i);
            if (!rst_i && (ai45.blk4869_34.pc_o == 32'h00400150)) begin
                repeat (4) @(posedge clk_i);
                program_halted = 1;
            end
        end

        if (!program_halted) begin
            $display("[ERRO FATAL] TIMEOUT! PC final = 0x%08h (esperado: 0x00400150)", ai45.blk4869_34.pc_o);
            total_errors = total_errors + 1;
        end else begin
            $display("[%7t ns] Loop de finalização (.L_halt @ 0x00400150) alcançado!", $time);
        end

        // Verificações
        if (shadow_regs[30] == 32'h0)
            $display("  [OK] x30 (Contador de Falhas) = 0x00000000 (100%% das multiplicações passaram)");
        else begin
            $display("  [FALHA] x30 = 0x%08h! Ocorreram falhas nas instruções Zmmul.", shadow_regs[30]);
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
            $display(">>> [PASS] EXTENSÃO ZMMUL VALIDADA COM SUCESSO! CPI = %0.2f <<<", (1.0*cycle_count)/instr_count);
        else
            $display(">>> [FAIL] TESTE DO MULTIPLICADOR ZMMUL FALHOU! <<<");
        $display("================================================================================\n");

        $finish;
    end

endmodule
