`timescale 1ns/1ps

// =============================================================================
// Testbench Estímulo Xicrc (Padronizado com crc_xicrc)
// =============================================================================
module stimulus;
	wire [31:0] rd_tb;
	reg  [2:0]  funct3_tb;
	reg  [31:0] rs1_tb, rs2_tb;

	crc_xicrc uut (
		.a(rs1_tb),
		.b(rs2_tb),
		.crc_op(funct3_tb),
		.result(rd_tb)
	);

	initial
	begin
		$dumpfile("crc_xicrc.vcd");
		$dumpvars(0, stimulus);
		
		#0 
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
