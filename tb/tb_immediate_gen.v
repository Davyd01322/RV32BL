`timescale 1ns/1ps

module testbench();

    reg  [31:0] i_instruction;
    wire [31:0] o_immediate;

    integer errors = 0;

    // Se no seu esquemático do ChipInventor o bloco gerou com nome 'top',
    // altere 'immediate_gen' para 'top'
    immediate_gen ai45 (
        .i_instruction(i_instruction),
        .o_immediate(o_immediate)
    );
// Task de verificação padronizada
    task check(input [31:0] exp_imm, input [8*45-1:0] test_name);
        begin
            #1;
            if (o_immediate !== exp_imm) begin
                $display("[FAIL] %0s | Obtido: 0x%08h, Esperado: 0x%08h", 
                         test_name, o_immediate, exp_imm);
                errors = errors + 1;
            end else begin
                $display("[PASS] %0s | 0x%08h", test_name, o_immediate);
            end
        end
    endtask

    initial begin
        $display("========================================");
        $display("   TESTBENCH: GERADOR DE IMEDIATOS      ");
        $display("========================================");

        // -------------------------------------------------------------
        // 1. TIPO I - Positivo: addi x1, x0, 100
        // imm = 12'd100 (0x064), opcode = 7'b0010011
        // -------------------------------------------------------------
        i_instruction = 32'h06400093;
        check(32'h00000064, "1. Tipo I (Positivo: +100)");

        // -------------------------------------------------------------
        // 2. TIPO I - Negativo: addi x2, x0, -4 (CORRIGIDO: 0xFFFFFFFC)
        // imm = 12'hFFC (-4 com extensão de sinal para 32 bits)
        // -------------------------------------------------------------
        i_instruction = 32'hFFC00113;
        check(32'hFFFFFFFC, "2. Tipo I (Negativo: -4)");

        // -------------------------------------------------------------
        // 3. TIPO S - Store: sw x1, 8(x2) (CORRIGIDO: opcode 0x23)
        // imm[11:5]=0, rs2=x1, rs1=x2, funct3=010, imm[4:0]=8, op=7'b0100011
        // -------------------------------------------------------------
        i_instruction = 32'h00112423; 
        check(32'h00000008, "3. Tipo S (Store Offset +8)");

        // -------------------------------------------------------------
        // 4. TIPO B - Branch: beq x1, x2, +16
        // Salto condicional de +16 bytes (imm[0] = 0)
        // -------------------------------------------------------------
        i_instruction = 32'h00208863;
        check(32'h00000010, "4. Tipo B (Branch Offset +16)");

        // -------------------------------------------------------------
        // 5. TIPO U - LUI: lui x1, 0x12345
        // imm[31:12] = 20'h12345, rd = x1, opcode = 7'b0110111
        // -------------------------------------------------------------
        i_instruction = 32'h123450B7;
        check(32'h12345000, "5. Tipo U (LUI 0x12345000)");

        // -------------------------------------------------------------
        // 6. TIPO J - JAL: jal ra, +40 (CORRIGIDO: offset par alinhado)
        // imm = 40 (0x00000028), rd = x1, opcode = 7'b1101111
        // -------------------------------------------------------------
        i_instruction = 32'h028000EF;
        check(32'h00000028, "6. Tipo J (JAL Offset +40)");

        // -------------------------------------------------------------
        // 7. DEFAULT - Tipo R (sem imediato): add x3, x1, x2
        // opcode = 7'b0110011 (deve retornar zero)
        // -------------------------------------------------------------
        i_instruction = 32'h002081B3;
        check(32'h00000000, "7. Default (Tipo R -> Zero)");

        #5;
        $display("========================================");
        if (errors == 0)
            $display(">>> TODOS OS TESTES PASSARAM COM SUCESSO! <<<");
        else
            $display(">>> %0d TESTE(S) FALHARAM! INVESTIGUE OS BUGS. <<<", errors);
        $display("========================================");
        $finish;
    end

    initial begin
        $dumpfile("testbench.vcd");
        $dumpvars(0, testbench);
    end

endmodule