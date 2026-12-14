`timescale 1ns/1ps

module testbench();

    reg        clk = 0;
    reg        rst = 0;
    reg        we  = 0;
    reg  [4:0] ra1 = 0;
    reg  [4:0] ra2 = 0;
    reg  [4:0] wa  = 0;
    reg  [31:0] wd = 0;

    wire [31:0] rd1;
    wire [31:0] rd2;

    integer errors = 0;

    // Se o esquemático do ChipInventor gerou o módulo como 'top',
    // altere 'register_file' para 'top'
    register_file dut (
        .clk(clk),
        .rst(rst),
        .we(we),
        .ra1(ra1),
        .ra2(ra2),
        .wa(wa),
        .wd(wd),
        .rd1(rd1),
        .rd2(rd2)
    );

    // Geração do Clock (período de 10ns = 100 MHz)
    always #5 clk = ~clk;

    // Task de checagem padronizada com nome do teste
    task check(input [31:0] val_rd1, input [31:0] exp_rd1,
               input [31:0] val_rd2, input [31:0] exp_rd2,
               input [8*45-1:0] test_name);
        begin
            #1; // Delay combinacional para estabilização da leitura
            if (val_rd1 !== exp_rd1 || val_rd2 !== exp_rd2) begin
                $display("[FAIL] %0s | rd1=0x%08h (exp 0x%08h), rd2=0x%08h (exp 0x%08h)",
                         test_name, val_rd1, exp_rd1, val_rd2, exp_rd2);
                errors = errors + 1;
            end else begin
                $display("[PASS] %0s", test_name);
            end
        end
    endtask

    initial begin
        $display("========================================");
        $display("   TESTBENCH: BANCO DE REGISTRADORES    ");
        $display("========================================");

        // -------------------------------------------------------------
        // 1. Reset Global do Sistema
        // -------------------------------------------------------------
        rst = 1;
        we  = 0;
        ra1 = 5'd0;
        ra2 = 5'd1;
        #12;
        rst = 0;
        @(negedge clk);
        check(rd1, 32'h0, rd2, 32'h0, "1. Reset limpa registradores");

        // -------------------------------------------------------------
        // 2. Escrita Síncrona em x1 e Leitura Assíncrona
        // -------------------------------------------------------------
        @(negedge clk);
        we = 1; wa = 5'd1; wd = 32'hA5A5A5A5;
        @(posedge clk); // Borda onde ocorre a escrita

        @(negedge clk);
        we  = 0;
        ra1 = 5'd1;
        ra2 = 5'd0;
        check(rd1, 32'hA5A5A5A5, rd2, 32'h00000000, "2. Escrita e Leitura em x1");

        // -------------------------------------------------------------
        // 3. Imutabilidade de x0 (Hardwired Zero)
        // Tentativa deliberada de escrever dado não-nulo em x0
        // -------------------------------------------------------------
        @(negedge clk);
        we = 1; wa = 5'd0; wd = 32'hDEADBEEF;
        @(posedge clk);

        @(negedge clk);
        we  = 0;
        ra1 = 5'd0;
        ra2 = 5'd0;
        check(rd1, 32'h00000000, rd2, 32'h00000000, "3. x0 permanece ZERO apos escrita");

        // -------------------------------------------------------------
        // 4. Leitura Dupla Simultânea (Dual Read de registradores distintos)
        // Escreve em x2 e x3 sucessivamente e lê ambos ao mesmo tempo
        // -------------------------------------------------------------
        @(negedge clk);
        we = 1; wa = 5'd2; wd = 32'h11112222;
        @(posedge clk);

        @(negedge clk);
        we = 1; wa = 5'd3; wd = 32'h33334444;
        @(posedge clk);

        @(negedge clk);
        we  = 0;
        ra1 = 5'd2;
        ra2 = 5'd3;
        check(rd1, 32'h11112222, rd2, 32'h33334444, "4. Leitura simultanea x2 e x3");

        // -------------------------------------------------------------
        // 5. Leitura Simultânea do Mesmo Registrador
        // -------------------------------------------------------------
        @(negedge clk);
        ra1 = 5'd2;
        ra2 = 5'd2;
        check(rd1, 32'h11112222, rd2, 32'h11112222, "5. Portas ra1 e ra2 lendo mesmo reg");

        // -------------------------------------------------------------
        // 6. Respeito ao Write Enable (we = 0)
        // Tentar escrever em x2 com we desativado não deve alterar o dado
        // -------------------------------------------------------------
        @(negedge clk);
        we = 0; wa = 5'd2; wd = 32'hFFFFFFFF;
        @(posedge clk);

        @(negedge clk);
        ra1 = 5'd2;
        ra2 = 5'd0;
        check(rd1, 32'h11112222, rd2, 32'h00000000, "6. Sem escrita quando we = 0");

        // -------------------------------------------------------------
        // 7. Limite Superior do Banco (x31)
        // -------------------------------------------------------------
        @(negedge clk);
        we = 1; wa = 5'd31; wd = 32'hCAFECAFE;
        @(posedge clk);

        @(negedge clk);
        we  = 0;
        ra1 = 5'd31;
        ra2 = 5'd3;
        check(rd1, 32'hCAFECAFE, rd2, 32'h33334444, "7. Escrita e Leitura em x31");

        #10;
        $display("========================================");
        if (errors == 0)
            $display(">>> TODOS OS TESTES PASSARAM COM SUCESSO! <<<");
        else
            $display(">>> TOTAL DE FALHAS ENCONTRADAS: %0d <<<", errors);
        $display("========================================");
        $finish;
    end

    // Geração do arquivo VCD para visualização no ChipInventor
    initial begin
        $dumpfile("testbench.vcd");
        $dumpvars(0, testbench);
    end

endmodule