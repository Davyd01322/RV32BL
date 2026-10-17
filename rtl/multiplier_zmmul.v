`timescale 1ns/1ps

// =============================================================================
// CONTRATO DE INTERFACE: Multiplicador Zmmul (Fase 3)
// Natureza: Puramente Combinacional (executa no estágio EXECUTE)
// Operações (mul_op / funct3[1:0]):
//   2'b00 (MUL)    : (signed(a)   * signed(b))[31:0]
//   2'b01 (MULH)   : (signed(a)   * signed(b))[63:32]
//   2'b10 (MULHSU) : (signed(a)   * unsigned(b))[63:32]
//   2'b11 (MULHU)  : (unsigned(a) * unsigned(b))[63:32]
// =============================================================================

module multiplier_zmmul (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [2:0]  mul_op,
    output reg  [31:0] result
);

    reg [63:0] complete_mul;

    always @(*) begin
        case (mul_op[1:0])
            2'b00: begin // MUL (signed * signed, lower 32)
                complete_mul = $signed({{32{a[31]}}, a}) * $signed({{32{b[31]}}, b});
                result = complete_mul[31:0];
            end
            2'b01: begin // MULH (signed * signed, upper 32)
                complete_mul = $signed({{32{a[31]}}, a}) * $signed({{32{b[31]}}, b});
                result = complete_mul[63:32];
            end
            2'b10: begin // MULHSU (signed * unsigned, upper 32)
                complete_mul = $signed({{32{a[31]}}, a}) * $signed({32'b0, b});
                result = complete_mul[63:32];
            end
            2'b11: begin // MULHU (unsigned * unsigned, upper 32)
                complete_mul = $signed({32'b0, a}) * $signed({32'b0, b});
                result = complete_mul[63:32];
            end
            default: begin
                result = 32'b0;
            end
        endcase
    end

endmodule

// Wrapper de compatibilidade com a assinatura zmul
module zmul (
    output wire [31:0] rd,
    input  wire [31:0] r1,
    input  wire [31:0] r2,
    input  wire [2:0]  op
);
    multiplier_zmmul u_zmmul (
        .a(r1),
        .b(r2),
        .mul_op(op),
        .result(rd)
    );
endmodule
