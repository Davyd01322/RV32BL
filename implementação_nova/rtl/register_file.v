module register_file (
    input  wire        clk,
    input  wire        rst,
    input  wire        we,
    input  wire [4:0]  ra1,
    input  wire [4:0]  ra2,
    input  wire [4:0]  wa,
    input  wire [31:0] wd,
    output wire [31:0] rd1,
    output wire [31:0] rd2
);
    reg [31:0] regs [31:0];
    integer i;

    assign rd1 = (ra1 == 5'd0) ? 32'h00000000 : regs[ra1];
    assign rd2 = (ra2 == 5'd0) ? 32'h00000000 : regs[ra2];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1) begin
                regs[i] <= 32'h00000000;
            end
        end else if (we && (wa != 5'd0)) begin
            regs[wa] <= wd;
        end
    end
endmodule