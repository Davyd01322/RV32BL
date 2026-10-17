`timescale 1ns/1ps

// =============================================================================
// Testbench Estímulo Xicrc (Baseado no teste original do Davyd)
// Corrigido para utilizar funct7=7'b1000000 e exibir resultados
// =============================================================================
module stimulus;
	wire [31:0] rd_tb;
	reg  [6:0]  op_tb, funct7_tb;
	reg  [2:0]  funct3_tb;
	reg  [31:0] rs1_tb, rs2_tb;

	xicrc xicrc_test(rd_tb, op_tb, funct3_tb, funct7_tb, rs1_tb, rs2_tb);

	initial
	begin
		$dumpfile("crc_xicrc.vcd");
		$dumpvars(0, stimulus);
		
		#0 
		funct7_tb = 7'b1000000; // Xicrc funct7 correto
		op_tb     = 7'b0110011; // R-type opcode
		
		// CRCB: 1 byte
		funct3_tb = 3'b000;
		rs1_tb    = 32'h0000_4142;
		rs2_tb    = 32'hffff_ffff;
		#1;
		$display("[CRCB] rs1=0x%08h, rs2=0x%08h -> rd=0x%08h (Esperado: 0x00008976)", rs1_tb, rs2_tb, rd_tb);
		
		// CRCH: 2 bytes
		#19;
		funct3_tb = 3'b001;
		#1;
		$display("[CRCH] rs1=0x%08h, rs2=0x%08h -> rd=0x%08h (Esperado: 0x00002e44)", rs1_tb, rs2_tb, rd_tb);

		// CRCW: 4 bytes
		#19;
		funct3_tb = 3'b010;
		#1;
		$display("[CRCW] rs1=0x%08h, rs2=0x%08h -> rd=0x%08h (Esperado: 0x00002da9)", rs1_tb, rs2_tb, rd_tb);
	
		#20;
		$finish;
	end
endmodule
