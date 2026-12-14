module RVLBL2_EXECUTION_UNIT (
  	input wire [31:0] a,
  	output wire [31:0] result,
  	input wire [31:0] b,
  	input wire [3:0] alu_op,
  	input wire [6:0] opcode,
  	input wire [6:0] funct7,
  	output wire zero,
  	output wire negative,
  	input wire [2:0] funct3
);

	//Internal Wires
 	wire [31:0] w_1;
 	wire [31:0] w_2;
 	wire [31:0] w_3;

	//Instances of Modules
	alu32 blkProj15522_39 (
         .a (a[31:0]),
         .b (b[31:0]),
         .opcode (alu_op[3:0]),
         .zero (zero),
         .negative (negative),
         .result (w_1)
     );

	internal_execution_mux blk4871_52 (
         .result (result[31:0]),
         .opcode (opcode[6:0]),
         .funct7 (funct7[6:0]),
         .alu_result (w_1),
         .xicrc_result (w_2),
         .zmmul_result (w_3)
     );

	crc_xicrc blk4863_53 (
         .a (a[31:0]),
         .b (b[31:0]),
         .crc_op (funct3[2:0]),
         .result (w_2)
     );

	multiplier_zmmul blk4868_54 (
         .a (a[31:0]),
         .b (b[31:0]),
         .mul_op (funct3[2:0]),
         .result (w_3)
     );
endmodule

`timescale 1ns/1ps

// =============================================================================
// Multiplicador Zmmul (RV32I + Zmmul) — 1 único multiplicador 33x33 (Sky130)
// Operações (mul_op[1:0] / funct3[1:0]):
//   2'b00 (MUL)    : (signed(a)   * signed(b))[31:0]
//   2'b01 (MULH)   : (signed(a)   * signed(b))[63:32]
//   2'b10 (MULHSU) : (signed(a)   * unsigned(b))[63:32]
//   2'b11 (MULHU)  : (unsigned(a) * unsigned(b))[63:32]
// =============================================================================

module multiplier_zmmul (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [2:0]  mul_op,
    output wire [31:0] result
);

    wire a_is_signed = (mul_op[1:0] != 2'b11);
    wire b_is_signed = (mul_op[1:0] == 2'b00) || (mul_op[1:0] == 2'b01);

    wire signed [32:0] op_a = {a_is_signed ? a[31] : 1'b0, a};
    wire signed [32:0] op_b = {b_is_signed ? b[31] : 1'b0, b};
    wire signed [65:0] complete_mul = op_a * op_b;

    assign result = (mul_op[1:0] == 2'b00) ? complete_mul[31:0] : complete_mul[63:32];

endmodule

module alu32 (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [3:0]  opcode,
    output reg  [31:0] result,
    output wire        zero,
    output wire        negative
);
    localparam PASS_B = 4'h0;
    localparam ADD    = 4'h1, SUB  = 4'h2, AND = 4'h3, OR  = 4'h4, XOR = 4'h5;
    localparam SLL    = 4'h6, SRL  = 4'h7, SRA = 4'h8, SLT = 4'h9, SLTU = 4'hA;

    always @(*) begin
        case (opcode)
            PASS_B:  result = b;
            ADD:     result = a + b;
            SUB:     result = a - b;
            AND:     result = a & b;
            OR:      result = a | b;
            XOR:     result = a ^ b;
            SLL:     result = a << b[4:0];
            SRL:     result = a >> b[4:0];
            SRA:     result = $signed(a) >>> b[4:0];
            SLT:     result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            SLTU:    result = {31'b0, (a < b)};
            default: result = 32'h00000000;
        endcase
    end

    assign zero     = (result == 32'h00000000);
    assign negative = result[31];
endmodule

module crc_xicrc (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [2:0]  crc_op,
    output reg  [31:0] result
);
    function [15:0] step_byte;
        input [15:0] crc_in;
        input [7:0]  data_in;
        reg   [15:0] c;
        integer i;
        begin
            c = crc_in;
            for (i = 7; i >= 0; i = i - 1) begin
                if (c[15] ^ data_in[i])
                    c = (c << 1) ^ 16'h1021;
                else
                    c = c << 1;
            end
            step_byte = c;
        end
    endfunction

    reg [15:0] crc_b;
    reg [15:0] crc_h1, crc_h0;
    reg [15:0] crc_w3, crc_w2, crc_w1, crc_w0;

    always @(*) begin
        crc_b  = step_byte(b[15:0], a[7:0]);

        crc_h1 = step_byte(b[15:0], a[15:8]);
        crc_h0 = step_byte(crc_h1,  a[7:0]);

        crc_w3 = step_byte(b[15:0], a[31:24]);
        crc_w2 = step_byte(crc_w3,  a[23:16]);
        crc_w1 = step_byte(crc_w2,  a[15:8]);
        crc_w0 = step_byte(crc_w1,  a[7:0]);

        case (crc_op[1:0])
            2'b00:   result = {16'h0000, crc_b};
            2'b01:   result = {16'h0000, crc_h0};
            2'b10:   result = {16'h0000, crc_w0};
            default: result = 32'h00000000;
        endcase
    end
endmodule

module internal_execution_mux (
    input  wire [31:0] alu_result,
    input  wire [31:0] xicrc_result,
    input  wire [31:0] zmmul_result,
    input  wire [6:0]  opcode,
    input  wire [6:0]  funct7,
    output reg  [31:0] result
);
    always @(*) begin
        if (opcode == 7'b0110011 && funct7 == 7'b0000001)
            result = zmmul_result;
        else if (opcode == 7'b0110011 && funct7 == 7'b1000000)
            result = xicrc_result;
        else
            result = alu_result;
    end
endmodule