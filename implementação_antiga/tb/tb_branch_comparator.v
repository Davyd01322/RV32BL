module testbench(); 
	reg [31:0] rs1;
	reg [31:0] rs2;
    reg [2:0] funct3;
	wire branch_taken;

	integer errors = 0;

  top ai45( .rs1(rs1), .rs2(rs2), .funct(funct3), .branch_taken(branch_taken)); 
	// Task de checagem padronizada
    task check(input exp_taken, input [8*45-1:0] test_name);
        begin
            #1; // Espera a propagação combinacional
            if (branch_taken !== exp_taken) begin
                $display("[FAIL] %0s | Obtido: %b, Esperado: %b (rs1=0x%h, rs2=0x%h, funct3=%b)",
                         test_name, branch_taken, exp_taken, rs1, rs2, funct3);
                errors = errors + 1;
            end else begin
                $display("[PASS] %0s | branch_taken = %b", test_name, branch_taken);
            end
        end
    endtask

    initial begin
        $display("========================================");
        $display("   TESTBENCH: COMPARADOR DE BRANCHES    ");
        $display("========================================");

        // -------------------------------------------------------------
        // 1. BEQ (funct3 = 3'b000) - Branch if Equal
        // -------------------------------------------------------------
        funct3 = 3'b000;
        // 1a. Verdadeiro: rs1 == rs2
        rs1 = 32'd100; rs2 = 32'd100;
        check(1'b1, "1a. BEQ Verdadeiro (100 == 100)");

        // 1b. Falso: rs1 != rs2
        rs1 = 32'd100; rs2 = 32'd200;
        check(1'b0, "1b. BEQ Falso (100 == 200)");


        // -------------------------------------------------------------
        // 2. BNE (funct3 = 3'b001) - Branch if Not Equal
        // -------------------------------------------------------------
        funct3 = 3'b001;
        // 2a. Verdadeiro: rs1 != rs2
        rs1 = 32'd50; rs2 = 32'd80;
        check(1'b1, "2a. BNE Verdadeiro (50 != 80)");

        // 2b. Falso: rs1 == rs2
        rs1 = 32'd50; rs2 = 32'd50;
        check(1'b0, "2b. BNE Falso (50 == 50)");


        // -------------------------------------------------------------
        // 3. BLT (funct3 = 3'b100) - Branch if Less Than (COM SINAL)
        // -------------------------------------------------------------
        funct3 = 3'b100;
        // 3a. Verdadeiro com positivos: 5 < 10
        rs1 = 32'd5; rs2 = 32'd10;
        check(1'b1, "3a. BLT Verdadeiro (5 < 10)");

        // 3b. Corner case com sinal: -1 < +1 (0xFFFFFFFF < 0x00000001)
        rs1 = 32'hFFFFFFFF; rs2 = 32'd1;
        check(1'b1, "3b. BLT Verdadeiro (-1 < 1)");

        // 3c. Falso com sinal: +1 < -1
        rs1 = 32'd1; rs2 = 32'hFFFFFFFF;
        check(1'b0, "3c. BLT Falso (1 < -1)");

        // 3d. Falso na igualdade: 15 < 15
        rs1 = 32'd15; rs2 = 32'd15;
        check(1'b0, "3d. BLT Falso Igualdade (15 < 15)");


        // -------------------------------------------------------------
        // 4. BGE (funct3 = 3'b101) - Branch if Greater/Equal (COM SINAL)
        // -------------------------------------------------------------
        funct3 = 3'b101;
        // 4a. Verdadeiro Maior com sinal: +1 >= -1
        rs1 = 32'd1; rs2 = 32'hFFFFFFFF;
        check(1'b1, "4a. BGE Verdadeiro Maior (1 >= -1)");

        // 4b. Verdadeiro Igual com negativos: -5 >= -5
        rs1 = -32'd5; rs2 = -32'd5;
        check(1'b1, "4b. BGE Verdadeiro Igual (-5 >= -5)");

        // 4c. Falso com sinal: -1 >= +1
        rs1 = 32'hFFFFFFFF; rs2 = 32'd1;
        check(1'b0, "4c. BGE Falso (-1 >= 1)");


        // -------------------------------------------------------------
        // 5. BLTU (funct3 = 3'b110) - Branch if Less Than (SEM SINAL)
        // -------------------------------------------------------------
        funct3 = 3'b110;
        // 5a. Verdadeiro: 5 < 10
        rs1 = 32'd5; rs2 = 32'd10;
        check(1'b1, "5a. BLTU Verdadeiro (5 < 10)");

        // 5b. Corner case sem sinal: 0xFFFFFFFF < 1 é FALSO (4.294.967.295 < 1)
        rs1 = 32'hFFFFFFFF; rs2 = 32'd1;
        check(1'b0, "5b. BLTU Falso (MAX_UNSIGNED < 1)");

        // 5c. Falso na igualdade: 20 < 20
        rs1 = 32'd20; rs2 = 32'd20;
        check(1'b0, "5c. BLTU Falso Igualdade (20 < 20)");


        // -------------------------------------------------------------
        // 6. BGEU (funct3 = 3'b111) - Branch if Greater/Equal (SEM SINAL)
        // -------------------------------------------------------------
        funct3 = 3'b111;
        // 6a. Corner case sem sinal: 0xFFFFFFFF >= 1 é VERDADEIRO
        rs1 = 32'hFFFFFFFF; rs2 = 32'd1;
        check(1'b1, "6a. BGEU Verdadeiro (MAX_UNSIGNED >= 1)");

        // 6b. Verdadeiro na igualdade: 30 >= 30
        rs1 = 32'd30; rs2 = 32'd30;
        check(1'b1, "6b. BGEU Verdadeiro Igual (30 >= 30)");

        // 6c. Falso: 5 >= 10
        rs1 = 32'd5; rs2 = 32'd10;
        check(1'b0, "6c. BGEU Falso (5 >= 10)");


        // -------------------------------------------------------------
        // 7. DEFAULT / funct3 Inválido (Prevenção de comportamento espúrio)
        // -------------------------------------------------------------
        funct3 = 3'b010; // Código funct3 reservado/inválido para branches
        rs1 = 32'd10; rs2 = 32'd10;
        check(1'b0, "7. Default (funct3 invalido -> 0)");

        #5;
        $display("========================================");
        if (errors == 0)
            $display(">>> TODOS OS TESTES PASSARAM COM SUCESSO! <<<");
        else
            $display(">>> TOTAL DE FALHAS ENCONTRADAS: %0d <<<", errors);
        $display("========================================");
        $finish;
    end

    // Geração das formas de onda para visualização no ChipInventor
    initial begin
        $dumpfile("testbench.vcd");
        $dumpvars(0, testbench);
    end

endmodule