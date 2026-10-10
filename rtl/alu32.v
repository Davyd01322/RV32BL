module alu32 (
    input [31:0] a, b,
    input [3:0] opcode,
  	output reg [31:0] result,
    output zero, negative
);
  	localparam PASS_B=4'h0;
    localparam ADD=4'h1, SUB=4'h2, AND=4'h3, OR=4'h4, XOR=4'h5; 
  	localparam SLL=4'h6, SRL=4'h7, SRA=4'h8, SLT=4'h9, SLTU=4'hA;
    
    always @(*) begin
        case(opcode)
          	PASS_B: result = b;
            ADD: result = a + b;
            SUB: result = a - b;
            AND: result = a & b;
            OR:  result = a | b;
            XOR: result = a ^ b;
          	SLL: result = a << b[4:0];
          	SRL: result = a >> b[4:0];
          	SRA: result = $signed(a) >>> b[4:0];
          	SLT: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
          	SLTU: result = {31'b0, (a < b)};
            default: result = 32'h0;
        endcase
    end
    
    assign zero = (result == 0);
  	assign negative = result[31];
endmodule