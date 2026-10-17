`timescale 1ns/1ps

// =============================================================================
// Testbench Estímulo Zmul (Baseado no teste original do Davyd)
// Corrigido para exibir resultados de cada operação no console
// =============================================================================
module stimulus;
	wire [31:0] rd_tb;
	reg  [31:0] r1_tb, r2_tb;
	reg  [2:0]  op_tb;

	zmul test_zmul(rd_tb, r1_tb, r2_tb, op_tb);

	initial
	begin
		$dumpfile("multiplier_zmul.vcd");
		$dumpvars(0, stimulus);
		
		#0 
		r1_tb = 32'h0000_0002;
		r2_tb = 32'h0000_0004;
		op_tb = 3'b000;
		#1;
		$display("[MUL]    r1=%0d, r2=%0d -> rd=%0d (Esperado: 8)", r1_tb, r2_tb, rd_tb);

		#9;
		r2_tb = 32'h8000_0000;
		op_tb = 3'b001;
		#1;
		$display("[MULH]   r1=%0d, r2=0x%08h -> rd=0x%08h (Esperado: 0xFFFFFFFF)", r1_tb, r2_tb, rd_tb);

		#9;
		op_tb = 3'b010;
		#1;
		$display("[MULHSU] r1=%0d, r2=0x%08h -> rd=0x%08h (Esperado: 0x00000001)", r1_tb, r2_tb, rd_tb);

		#9;
		op_tb = 3'b011;
		#1;
		$display("[MULHU]  r1=%0d, r2=0x%08h -> rd=0x%08h (Esperado: 0x00000001)", r1_tb, r2_tb, rd_tb);

		#10;
		$finish;
	end
endmodule
