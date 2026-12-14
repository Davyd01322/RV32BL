`timescale 1ns/1ps

// =============================================================================
// Testbench Unitário: Unidade CRC-16 Customizada Xicrc
// Compatível com simulação individual no ChipInventor
// =============================================================================
module testbench();

    reg  [31:0] a = 0;
    reg  [31:0] b = 0;
    reg  [2:0]  crc_op = 0;
    wire [31:0] result;

    integer errors = 0;

    crc_xicrc uut (
        .a(a),
        .b(b),
        .crc_op(crc_op),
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
                $display("[PASS] %0s | result = 0x%08h", test_name, result);
            end
        end
    endtask

    initial begin
        $dumpfile("tb_crc_xicrc.vcd");
        $dumpvars(0, testbench);

        $display("==================================================");
        $display("Iniciando Testbench da Unidade CRC-16 (Xicrc)");
        $display("==================================================");

        // 1. CRCB (1 byte) com semente zero
        a = 32'h00000031; b = 32'h00000000; crc_op = 3'b000; // '1' = 0x31
        #10;
        check(32'h00002672, "1. CRCB byte 0x31 (seed 0x0000)");

        // 2. CRCB (1 byte) com semente 0xFFFF (estímulo Davyd: byte 0 = 0x42)
        a = 32'h00004142; b = 32'hFFFFFFFF; crc_op = 3'b000;
        #10;
        check(32'h00008976, "2. CRCB byte 0x42 (seed 0xFFFF)");

        // 3. CRCH (2 bytes) com semente 0xFFFF (estímulo Davyd: 0x42 depois 0x41)
        a = 32'h00004142; b = 32'hFFFFFFFF; crc_op = 3'b001;
        #10;
        check(32'h00002E44, "3. CRCH halfword 0x4142 (seed 0xFFFF)");

        // 4. CRCW (4 bytes) com semente 0xFFFF (estímulo Davyd: 0x42, 0x41, 0x00, 0x00)
        a = 32'h00004142; b = 32'hFFFFFFFF; crc_op = 3'b010;
        #10;
        check(32'h00002DA9, "4. CRCW word 0x00004142 (seed 0xFFFF)");

        // 5. Teste de consistência incremental / Little-Endian:
        // Processar 2 bytes (0x42 depois 0x41) com seed 0x0000 de duas formas:
        // Forma A: Uma instrução CRCH
        a = 32'h00004142; b = 32'h00000000; crc_op = 3'b001;
        #10;
        check(32'h0000334B, "5. CRCH 0x4142 (seed 0x0000)");

        // Forma B: Dois passos de CRCB sequenciais acumulados:
        // Passo 1: CRCB byte 0 (0x42) com seed 0x0000
        a = 32'h00000042; b = 32'h00000000; crc_op = 3'b000;
        #10;
        check(32'h00006886, "6. CRCB Passo 1: byte 0x42");

        // Passo 2: CRCB byte 1 (0x41) com seed acumulado anterior (0x6886)
        a = 32'h00000041; b = 32'h00006886; crc_op = 3'b000;
        #10;
        check(32'h0000334B, "7. CRCB Passo 2: byte 0x41 (deve bater com CRCH)");

        // 8. CRCW palavra completa 32 bits: '1234' (0x34333231) com seed 0x0000
        // Ordem Little-Endian: 0x31 -> 0x32 -> 0x33 -> 0x34
        a = 32'h34333231; b = 32'h00000000; crc_op = 3'b010;
        #10;
        check(32'h0000D789, "8. CRCW palavra '1234' (seed 0x0000)");

        // 9. Operação default/inválida
        crc_op = 3'b011;
        #10;
        check(32'h00000000, "9. Operação default (result zero)");

        $display("==================================================");
        if (errors == 0)
            $display(">>> ALL TESTS PASSED (0 erros) <<<");
        else
            $display(">>> %0d TESTES FALHARAM <<<", errors);
        $display("==================================================");

        #10 $finish;
    end

endmodule
