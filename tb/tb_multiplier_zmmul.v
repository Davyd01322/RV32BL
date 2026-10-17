`timescale 1ns/1ps

// =============================================================================
// Testbench Unitário: Multiplicador Zmmul (MUL, MULH, MULHSU, MULHU)
// Compatível com simulação individual no ChipInventor
// =============================================================================
module testbench();

    reg  [31:0] a = 0;
    reg  [31:0] b = 0;
    reg  [2:0]  mul_op = 0;
    wire [31:0] result;

    integer errors = 0;

    multiplier_zmmul uut (
        .a(a),
        .b(b),
        .mul_op(mul_op),
        .result(result)
    );

    // Task de checagem padronizada com relatório legível
    task check(input [31:0] exp_res, input [8*55-1:0] test_name);
        begin
            #1; // Propagação combinacional
            if (result !== exp_res) begin
                $display("[FAIL] %0s | Obtido: 0x%08h, Esperado: 0x%08h", test_name, result, exp_res);
                errors = errors + 1;
            end else begin
                $display("[PASS] %0s | result = 0x%08h (%0d)", test_name, result, $signed(result));
            end
        end
    endtask

    initial begin
        $dumpfile("tb_multiplier_zmmul.vcd");
        $dumpvars(0, testbench);

        $display("==================================================");
        $display("Iniciando Testbench do Multiplicador Zmmul");
        $display("==================================================");

        // -----------------------------------------------------------------
        // 1. MUL (signed * signed, lower 32 bits)
        // -----------------------------------------------------------------
        // 1.1 Multiplicação básica positiva: 2 * 4 = 8
        a = 32'd2; b = 32'd4; mul_op = 3'b000;
        #10;
        check(32'd8, "1.1 MUL (2 * 4)");

        // 1.2 Multiplicação com negativos: 1000 * (-5) = -5000
        a = 32'd1000; b = -32'd5; mul_op = 3'b000;
        #10;
        check(-32'd5000, "1.2 MUL (1000 * -5)");

        // 1.3 Multiplicação com wrap-around: 0xFFFFFFFF * 0xFFFFFFFF = 1
        a = 32'hFFFFFFFF; b = 32'hFFFFFFFF; mul_op = 3'b000;
        #10;
        check(32'd1, "1.3 MUL (-1 * -1 = 1)");

        // -----------------------------------------------------------------
        // 2. MULH (signed * signed, upper 32 bits)
        // -----------------------------------------------------------------
        // 2.1 Positivo x Negativo extremo: 2 * (-2^31) = -2^32 -> upper = 0xFFFFFFFF (-1)
        a = 32'd2; b = 32'h80000000; mul_op = 3'b001;
        #10;
        check(32'hFFFFFFFF, "2.1 MULH (2 * -2^31)");

        // 2.2 Dois números positivos pequenos: 2 * 4 = 8 -> upper = 0
        a = 32'd2; b = 32'd4; mul_op = 3'b001;
        #10;
        check(32'd0, "2.2 MULH (2 * 4)");

        // 2.3 Positivos grandes: (2^31-1)^2 -> upper = 0x3FFFFFFF
        a = 32'h7FFFFFFF; b = 32'h7FFFFFFF; mul_op = 3'b001;
        #10;
        check(32'h3FFFFFFF, "2.3 MULH (MAX_INT * MAX_INT)");

        // 2.4 Negativo x Negativo: (-2^31) * (-2^31) = 2^62 -> upper = 0x40000000
        a = 32'h80000000; b = 32'h80000000; mul_op = 3'b001;
        #10;
        check(32'h40000000, "2.4 MULH (MIN_INT * MIN_INT)");

        // -----------------------------------------------------------------
        // 3. MULHSU (signed * unsigned, upper 32 bits)
        // -----------------------------------------------------------------
        // 3.1 (-1) * 2 = -2 -> upper = 0xFFFFFFFF
        a = 32'hFFFFFFFF; b = 32'd2; mul_op = 3'b010;
        #10;
        check(32'hFFFFFFFF, "3.1 MULHSU (-1 * 2)");

        // 3.2 (+2) * 2^31 = 2^32 -> upper = 0x00000001
        a = 32'd2; b = 32'h80000000; mul_op = 3'b010;
        #10;
        check(32'd1, "3.2 MULHSU (2 * 2^31)");

        // 3.3 (-1) * 0xFFFFFFFF -> -1 * (2^32-1) = -2^32 + 1 -> upper = 0xFFFFFFFF
        a = 32'hFFFFFFFF; b = 32'hFFFFFFFF; mul_op = 3'b010;
        #10;
        check(32'hFFFFFFFF, "3.3 MULHSU (-1 * MAX_UINT)");

        // -----------------------------------------------------------------
        // 4. MULHU (unsigned * unsigned, upper 32 bits)
        // -----------------------------------------------------------------
        // 4.1 2 * 2^31 = 2^32 -> upper = 0x00000001
        a = 32'd2; b = 32'h80000000; mul_op = 3'b011;
        #10;
        check(32'd1, "4.1 MULHU (2 * 2^31)");

        // 4.2 MAX_UINT * MAX_UINT = (2^32-1)^2 -> upper = 0xFFFFFFFE
        a = 32'hFFFFFFFF; b = 32'hFFFFFFFF; mul_op = 3'b011;
        #10;
        check(32'hFFFFFFFE, "4.2 MULHU (MAX_UINT * MAX_UINT)");

        $display("==================================================");
        if (errors == 0)
            $display(">>> ALL TESTS PASSED (0 erros) <<<");
        else
            $display(">>> %0d TESTES FALHARAM <<<", errors);
        $display("==================================================");

        #10 $finish;
    end

endmodule
