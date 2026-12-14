`timescale 1ns/1ps

module register_file (
    input  wire        clk,
    input  wire        rst,
    input  wire        we,          // Write Enable
    input  wire [4:0]  ra1,         // Endereço de leitura 1 (rs1)
    input  wire [4:0]  ra2,         // Endereço de leitura 2 (rs2)
    input  wire [4:0]  wa,          // Endereço de escrita (rd)
    input  wire [31:0] wd,          // Dado para escrita
    output wire [31:0] rd1,         // Dado lido 1 (combinacional)
    output wire [31:0] rd2          // Dado lido 2 (combinacional)
);

    // Matriz de 32 registradores de 32 bits
    reg [31:0] regs [31:0];
    integer i;

    // -------------------------------------------------------------
    // 1. LEITURAS ASSÍNCRONAS / COMBINACIONAIS (Imediatas)
    // O registrador x0 é fixo em zero por hardware
    // -------------------------------------------------------------
    assign rd1 = (ra1 == 5'd0) ? 32'h00000000 : regs[ra1];
    assign rd2 = (ra2 == 5'd0) ? 32'h00000000 : regs[ra2];

    // -------------------------------------------------------------
    // 2. ESCRITA SÍNCRONA (Apenas na borda de subida do clock)
    // -------------------------------------------------------------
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