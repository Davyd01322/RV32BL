`timescale 1ns/1ps

// =============================================================================
// CONTRATO DE INTERFACE: Multiplicador Zmmul (Fase 3)
// Natureza: Puramente Combinacional (executa em 1 ciclo no estágio EXECUTE)
// =============================================================================
module multiplier_zmmul (
    input  wire [31:0] a,       // Operando rs1 vindo do Register File (rd1)
    input  wire [31:0] b,       // Operando rs2 vindo do Register File (rd2)
    input  wire [1:0]  mul_op,  // Conectado a funct3[1:0] da instrução (IR[13:12])
    output reg  [31:0] result   // Resultado de 32 bits para o MUX de Writeback
);

    // -------------------------------------------------------------------------
    // Especificação (Tabela 7 e Tabela 10 do Block Guide):
    // Opcode = 7'b0110011 | funct7 = 7'b0000001
    //
    // mul_op (funct3[1:0]):
    //   2'b00 (MUL)    : result = (signed(a)   * signed(b))[31:0]
    //   2'b01 (MULH)   : result = (signed(a)   * signed(b))[63:32]
    //   2'b10 (MULHSU) : result = (signed(a)   * unsigned(b))[63:32]
    //   2'b11 (MULHU)  : result = (unsigned(a) * unsigned(b))[63:32]
    //
    // ATENÇÃO: Cuidado com o sinal em MULH e MULHSU! 
    // Dica: Estender 'a' e 'b' para 64 bits (com ou sem sinal conforme mul_op)
    // antes de multiplicar, para que o produto de 64 bits tenha o sinal correto
    // nos bits [63:32].
    // -------------------------------------------------------------------------

    always @(*) begin
        result = 32'h00000000; // STUB temporário: substituir pela lógica Zmmul
    end

endmodule