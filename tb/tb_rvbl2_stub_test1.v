`timescale 1ns/1ps

module testbench(); 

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

        // 3. Deixa simular por 2000 ns para executar todo o programa de teste da ROM
        #2000;
        $finish;
    end

    initial begin
        $dumpfile("testbench.vcd");
        $dumpvars(0, testbench);
    end

endmodule