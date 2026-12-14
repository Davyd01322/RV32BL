`timescale 1ns/1ps

module testbench(); 
	// Para uma análise limpa, simples e sem excesso de linhas na tela, monitore estes 7 sinais nas waveforms:
  	// top.clk_i, top.rst_i, blkProj15849_12.state_o, blk4869_34.pc_o
  	// blk4869_34.instr_o, blkProj15847_11.wa, blkProj15847_11.wd
  	// blkProj15847_11.we
    reg clk_i = 0;
    reg rst_i = 1;      // Inicia em RESET
    reg rx_i = 1;       // Nível de repouso da linha serial (UART idle = 1)
    wire tx_o;
    wire [7:0] pins_io; // Barramento dos pinos de saída/entrada

    // Gerador de Clock de 50 MHz (período de 20 ns: 10 ns em 0, 10 ns em 1)
    always begin
        #10 clk_i = ~clk_i;
    end

    // Instância oficial do chip
    top ai45 (
        .clk_i(clk_i),
        .rst_i(rst_i),
        .rx_i(rx_i),
        .tx_o(tx_o),
        .pins_io(pins_io)
    );

    initial begin
        // 1. Mantém o chip em reset por 40 ns (2 ciclos completos)
        rst_i = 1;
        #40;
        
        // 2. Libera o processador para começar a buscar instruções na ROM!
        @(negedge clk_i);
        rst_i = 0;

        // 3. Deixa simular por 10000 ns para executar todo o programa de teste da ROM (54 instruções)
        #10000;
        $display("\n=======================================================");
        $display("[FIM DA SIMULAÇÃO] PC = 0x%08h | Instrução = 0x%08h", ai45.blk4869_34.pc_o, ai45.blk4869_34.instr_o);
        $display("  -> x30 (Contador de Erros): %0d (Esperado: 0)", ai45.blkProj15847_11.blk4841_35.regs[30]);
        $display("  -> x31 (Assinatura Equipe): 0x%08h (Esperado: 0x00001155)", ai45.blkProj15847_11.blk4841_35.regs[31]);
        if (ai45.blkProj15847_11.blk4841_35.regs[30] == 0 && ai45.blkProj15847_11.blk4841_35.regs[31] == 32'h00001155)
            $display(">>> [PASS] FIRMWARE TEST_BASIC EXECUTADO COM SUCESSO! <<<");
        else
            $display(">>> [FAIL] FALHAS DETECTADAS NA EXECUÇÃO DO FIRMWARE! <<<");
        $display("=======================================================\n");
        $finish;
    end

    initial begin
        $dumpfile("testbench.vcd");
        $dumpvars(0, testbench);
    end

endmodule