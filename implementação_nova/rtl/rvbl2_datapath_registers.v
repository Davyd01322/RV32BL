module rvbl2_datapath_registers (
    input  wire        clk,
    input  wire        rst,
    input  wire        pc_we,
    input  wire        pc_src,
    input  wire [31:0] imm_i,
    input  wire [31:0] rs1_data_i,
    output reg  [31:0] pc_o,
    output wire [31:0] pc_plus_4_o,
    input  wire        ir_we,
    input  wire [31:0] instr_i,
    output wire [31:0] instr_o,
    output wire [6:0]  opcode_o,
    output wire [2:0]  funct3_o,
    output wire [6:0]  funct7_o,
    output wire [4:0]  rs1_o,
    output wire [4:0]  rs2_o,
    output wire [4:0]  rd_o,
    input  wire [31:0] alu_result_i,
    output reg  [31:0] alu_out_o
);
    reg [31:0] ir_reg;

    always @(posedge clk or posedge rst) begin
        if (rst)
            ir_reg <= 32'h00000013;
        else if (ir_we)
            ir_reg <= instr_i;
    end

    assign instr_o  = ir_reg;
    assign opcode_o = ir_reg[6:0];
    assign rd_o     = ir_reg[11:7];
    assign funct3_o = ir_reg[14:12];
    assign rs1_o    = ir_reg[19:15];
    assign rs2_o    = ir_reg[24:20];
    assign funct7_o = ir_reg[31:25];

    assign pc_plus_4_o = pc_o + 32'd4;

    wire [31:0] pc_target = (opcode_o == 7'b1100111) ?
                            ((rs1_data_i + imm_i) & ~32'd1) :
                            (pc_o + imm_i);

    wire [31:0] pc_next = (pc_src) ? pc_target : pc_plus_4_o;

    always @(posedge clk or posedge rst) begin
        if (rst)
            pc_o <= 32'h00400000;
        else if (pc_we)
            pc_o <= pc_next;
    end

    always @(posedge clk or posedge rst) begin
        if (rst)
            alu_out_o <= 32'h00000000;
        else
            alu_out_o <= alu_result_i;
    end
endmodule