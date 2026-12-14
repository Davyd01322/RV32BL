`timescale 1ns/1ps

module testbench();

    reg [31:0] a = 0;
    reg [31:0] b = 0;
    reg [3:0]  opcode = 0;
    wire [31:0] result;
    wire zero;
    wire negative;
  
    integer errors = 0;

    top ai45 (
        .a(a),
        .b(b),
        .opcode(opcode),
        .result(result),
        .zero(zero),
        .negative(negative)
    );
  
	// Task de checagem validando result, zero e negative
    task check(input [31:0] exp_res, input exp_zero, input exp_neg, input [127:0] test_name);
      begin
        #1;
        if (result !== exp_res || zero !== exp_zero || negative !== exp_neg) begin
          $display("[FAIL] %0s | Obtido: 0x%h (Z=%b, N=%b), Esperado: 0x%h (Z=%b, N=%b)",
                  test_name, result, zero, negative, exp_res, exp_zero, exp_neg);
          errors = errors + 1;
        end else begin
          $display("[PASS] %0s", test_name);
        end
      end
    endtask

    initial begin
        // 1. ADD com números positivos
        a = 32'd10; b = 32'd5; opcode = 4'h1;
        check(32'd15, 1'b0, 1'b0, "1. ADD");
        
        // 2. SUB resultando em Zero (valida resultado e flag zero)
        a = 32'd25; b = 32'd25; opcode = 4'h2;
        check(32'd0, 1'b1, 1'b0, "2. SUB ZERO");
        
        // 3. SLT com números com sinal (-1 < +1 -> verdadeiro)
        a = 32'hFFFFFFFF; b = 32'd1; opcode = 4'h9;
        check(32'd1, 1'b0, 1'b0, "3. SLT signed");
        
        // 4. SLTU sem sinal (0xFFFFFFFF < 1 -> falso)
        a = 32'hFFFFFFFF; b = 32'd1; opcode = 4'hA;
        check(32'd0, 1'b1, 1'b0, "4. SLTU unsigned");
        
        // 5. SLL Shift com valor de b > 31 (deve usar b[4:0] -> 33 mod 32 = 1)
        a = 32'h00000001; b = 32'd33; opcode = 4'h6; 
        check(32'h00000002, 1'b0, 1'b0, "5. SLL mascarado");
      
        // 6. XOR com números positivos
        a = 32'd10; b = 32'd5; opcode = 4'h5;
        check(32'd15, 1'b0, 1'b0, "6. XOR");
      
        // 7. AND (operacao bit a bit e ativacao de flag zero)
        a = 32'hF0F0F0F0; b = 32'h0F0F0F0F; opcode = 4'h3;
        check(32'h00000000, 1'b1, 1'b0, "7. AND resultando em ZERO");
        
        // 8. OR (combinacao de campos de bits)
        a = 32'hF0F00000; b = 32'h0F0FFFFF; opcode = 4'h4;
        check(32'hFFFFFFFF, 1'b0, 1'b0, "8. OR combinando bits");
      
        // 9. SRL (Shift Logico: preenche com zeros a esquerda)
        a = 32'h80000000; b = 32'd4; opcode = 4'h7;
        check(32'h08000000, 1'b0, 1'b0, "9. SRL logico (zeros a esquerda)");
      
        // 10. SRA (Shift Aritmetico: preserva o sinal negativo propagando uns)
        a = 32'h80000000; b = 32'd4; opcode = 4'h8;
      check(32'hF8000000, 1'b0, 1'b0, "10. SRA aritmetico (extensao de sinal)");
      
        // 11. PASS_B (usado na instrucao LUI: ignora entrada A e repassa B)
        a = 32'hAAAAAAAA; b = 32'h12345000; opcode = 4'h0;
      check(32'h12345000, 1'b0, 1'b0, "11. PASS_B repassando operando B");
		
        // SUB com resultado negativo (valida flag negative)
	    a = 32'd5; b = 32'd10; opcode = 4'h2;
	    check(32'hFFFFFFF7, 1'b0, 1'b1, "2b. SUB negativo (5 - 10 = -5)");
	
	    // SLT quando A >= B (deve retornar 0)
	    a = 32'd10; b = 32'd5; opcode = 4'h9;
	    check(32'd0, 1'b1, 1'b0, "3b. SLT falso (10 < 5 -> 0)");
	
	    // SLTU quando A < B (deve retornar 1)
	    a = 32'd5; b = 32'd10; opcode = 4'hA;
	    check(32'd1, 1'b0, 1'b0, "4b. SLTU verdadeiro (5 < 10 -> 1)");
	
	    // Shift SLL por 0 bits (borda inferior)
	    a = 32'h12345678; b = 32'd0; opcode = 4'h6;
	    check(32'h12345678, 1'b0, 1'b0, "5b. SLL por 0 posicoes");
        
        #5;
        $display("----------------------------------------");
        if (errors == 0) 
            $display(">>> TODOS OS TESTES PASSARAM COM SUCESSO! <<<");
        else 
            $display(">>> TOTAL DE FALHAS ENCONTRADAS: %0d <<<", errors);
        $display("----------------------------------------");
        $finish;
    end

    initial begin
        $dumpfile("testbench.vcd");
        $dumpvars(0, testbench);
    end

endmodule