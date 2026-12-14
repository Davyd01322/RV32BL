 entrou module top ( ---( 
 module 
  --- 
  
   input wire clk_i, ---inputwireclk_i, 
 clk_i 
   input wire rst_i, ---inputwirerst_i, 
 rst_i 
   inout wire [7:0] pins_io, ---inoutwire[7:0] 
 pins_io 
   input wire rx_i, ---inputwirerx_i, 
 rx_i 
   output wire tx_o ---outputwiretx_o 
 tx_o 
  --- 
  
 ); --- 
 ); 
  --- 
  
 //Internal Wires --- 
 //Internal 
  wire [31:0] w_1; ---[31:0]w_1; 
  
  wire [31:0] w_2; ---[31:0]w_2; 
  
  wire [31:0] w_3; ---[31:0]w_3; 
  
  wire [1:0] w_4; ---[1:0]w_4; 
  
  wire [31:0] w_5; ---[31:0]w_5; 
  
  wire [31:0] w_6; ---[31:0]w_6; 
  
  wire [31:0] w_7; ---[31:0]w_7; 
  
  wire w_8; ---w_8; 
  
  wire [31:0] w_9; ---[31:0]w_9; 
  
  wire [31:0] w_10; ---[31:0]w_10; 
  
  wire [31:0] w_11; ---[31:0]w_11; 
  
  wire w_12; ---w_12; 
  
  wire [31:0] w_13; ---[31:0]w_13; 
  
  wire [6:0] w_14; ---[6:0]w_14; 
  
  wire [2:0] w_15; ---[2:0]w_15; 
  
  wire [6:0] w_16; ---[6:0]w_16; 
  
  wire w_17; ---w_17; 
  
  wire w_18; ---w_18; 
  
  wire w_19; ---w_19; 
  
  wire w_20; ---w_20; 
  
  wire w_21; ---w_21; 
  
  wire w_22; ---w_22; 
  
  wire w_23; ---w_23; 
  
  wire [3:0] w_24; ---[3:0]w_24; 
  
  wire [2:0] w_25; ---[2:0]w_25; 
  
  wire [31:0] w_26; ---[31:0]w_26; 
  
  wire [4:0] w_31; ---[4:0]w_31; 
  
  wire [4:0] w_32; ---[4:0]w_32; 
  
  wire [4:0] w_33; ---[4:0]w_33; 
  
  wire [31:0] w_36; ---[31:0]w_36; 
  
  wire [31:0] w_37; ---[31:0]w_37; 
  
  --- 
  
 	 --- 
 	 
 	// fios do padframe ---dopadframe 
 	// 
 	wire [7:0] memsys_pins_i; ---memsys_pins_i; 
 	wire 
 	wire [7:0] memsys_pins_o; ---memsys_pins_o; 
 	wire 
 	wire [7:0] memsys_pins_oe; ---memsys_pins_oe; 
 	wire 
  --- 
  
 //Interface Assigns --- 
 //Interface 
 	assign tx_o = rx_i; ---=rx_i; 
 	assign 
  --- 
  
 //Instances of Modules ---Modules 
 //Instances 
 MUX4_32 blk1778_1 ( ---( 
 MUX4_32 
          .D (32'b0), --- 
  
          .A (w_1), --- 
  
          .B (w_2), --- 
  
          .C (w_3), --- 
  
          .S (w_4), --- 
  
          .Z (w_5) --- 
  
      ); --- 
  
  --- 
  
 MUX2_32 blk1779_2 ( ---( 
 MUX2_32 
          .A (w_6), --- 
  
          .B (w_7), --- 
  
          .S (w_8), --- 
  
          .Z (w_9) --- 
  
      ); --- 
  
  --- 
  
 MUX2_32 blk1779_23 ( ---( 
 MUX2_32 
          .A (w_10), --- 
  
          .B (w_11), --- 
  
          .S (w_12), --- 
  
          .Z (w_13) --- 
  
      ); --- 
  
  --- 
  
 control_unit blk4995_44 ( ---( 
 control_unit 
          .clk (clk_i), --- 
  
          .rst (rst_i), --- 
  
          .wb_sel (w_4), --- 
  
          .alu_src_a (w_8), --- 
  
          .alu_src_b (w_12), --- 
  
          .opcode (w_14), --- 
  
          .funct3 (w_15), --- 
  
          .funct7 (w_16), --- 
  
          .branch_taken (w_17), --- 
  
          .pc_we (w_18), --- 
  
          .pc_src (w_19), --- 
  
          .ir_we (w_20), --- 
  
          .reg_we (w_21), --- 
  
          .mem_read (w_22), --- 
  
          .mem_write (w_23), --- 
  
          .alu_op (w_24), --- 
  
          .state_o (w_25) --- 
  
      ); --- 
  
  --- 
  
 immediate_gen blk4999_52 ( ---( 
 immediate_gen 
          .o_immediate (w_11), --- 
  
          .i_instruction (w_26) --- 
  
      ); --- 
  
  --- 
  
 branch_comparator blk4993_53 ( ---( 
 branch_comparator 
          .branch_taken (w_17), --- 
  
          .rs1 (w_6), --- 
  
          .rs2 (w_10), --- 
  
          .funct3 (w_15) --- 
  
      ); --- 
  
  --- 
  
 register_file blk5006_54 ( ---( 
 register_file 
          .clk (clk_i), --- 
  
          .rst (rst_i), --- 
  
          .wd (w_5), --- 
  
          .rd1 (w_6), --- 
  
          .rd2 (w_10), --- 
  
          .we (w_21), --- 
  
          .ra1 (w_31), --- 
  
          .ra2 (w_32), --- 
  
          .wa (w_33) --- 
  
      ); --- 
  
  --- 
  
 rvbl2_datapath_registers blk5007_57 ( ---( 
 rvbl2_datapath_registers 
          .clk (clk_i), --- 
  
          .rst (rst_i), --- 
  
          .alu_out_o (w_1), --- 
  
          .pc_plus_4_o (w_3), --- 
  
          .pc_o (w_7), --- 
  
          .opcode_o (w_14), --- 
  
          .funct3_o (w_15), --- 
  
          .funct7_o (w_16), --- 
  
          .pc_we (w_18), --- 
  
          .pc_src (w_19), --- 
  
          .ir_we (w_20), --- 
  
          .instr_o (w_26), --- 
  
          .imm_i (w_11), --- 
  
          .rs1_o (w_31), --- 
  
          .rs2_o (w_32), --- 
  
          .rd_o (w_33), --- 
  
          .rs1_data_i (w_6), --- 
  
          .instr_i (w_36), --- 
  
          .alu_result_i (w_37) --- 
  
      ); --- 
  
  --- 
  
 rvbl2_memory_subsystem #(.ROM_WORDS(512), .RAM_WORDS(64)) blk4932_62 ( ---.RAM_WORDS(64))blk4932_62( 
 (rvbl2_memory_subsystem 
          .clk (clk_i), --- 
  
          .rst (rst_i), --- 
  
          .load_result_o (w_2), --- 
  
          .mem_read_i (w_22), --- 
  
          .mem_write_i (w_23), --- 
  
          .state_i (w_25), --- 
  
          .store_data_i (w_10), --- 
  
          .instr_o (w_36), --- 
  
          .pc_i (w_7), --- 
  
          .funct3_i (w_15), --- 
  
          .alu_addr_i (w_1), --- 
  
          .pins_i(memsys_pins_i), --- 
  
          .pins_o(memsys_pins_o), --- 
  
          .pins_oe(memsys_pins_oe)); --- 
  
  --- 
  
 RVLBL2_EXECUTION_UNIT blk5009_64 ( ---( 
 RVLBL2_EXECUTION_UNIT 
          .a (w_9), --- 
  
          .b (w_13), --- 
  
          .alu_op (w_24), --- 
  
          .result (w_37), --- 
  
          .opcode (w_14), --- 
  
          .funct3 (w_15), --- 
  
          .funct7 (w_16) --- 
  
      ); --- 
  
 		 --- 
 		 
 		 --- 
 		 
 	genvar p; --- 
 	genvar 
 	generate  --- 
 	generate 
 		for (p = 0; p < 8; p = p + 1) begin : gen_gpio_pads ---=0;p 
 p		for 
 			// Se pins_oe == 1: conduz dado do registrador GPIO_OUT ---pins_oe==1: 
 1:			// 
 			// Se pins_oe == 0: alta impedância (1'bz), permitindo leitura externa ---pins_oe==0: 
 0:			// 
 			assign pins_io[p] = memsys_pins_oe[p] ? memsys_pins_o[p] : 1'bz; ---=memsys_pins_oe[p]? 
 ?			assign 
 			assign memsys_pins_i[p] = pins_io[p]; ---=pins_io[p]; 
 			assign 
 		end --- 
 		end 
 	endgenerate --- 
 	endgenerate 
 endmodule --- 
 endmodule 
