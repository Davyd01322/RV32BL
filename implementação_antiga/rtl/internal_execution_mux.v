module internal_execution_mux (
    input  wire [31:0] alu_result,
    input  wire [31:0] xicrc_result,
    input  wire [31:0] zmmul_result,
    input  wire [6:0]  opcode,
    input  wire [6:0]  funct7,
    output reg  [31:0] result
);

    always @(*) begin
        // Extensões Zmmul e Xicrc (Tipo R: opcode 7'b0110011)
        if (opcode == 7'b0110011 && funct7 == 7'b0000001) begin
            result = zmmul_result; // Multiplicador
        end else if (opcode == 7'b0110011 && funct7 == 7'b1000000) begin
            result = xicrc_result; // CRC-16
        end else begin
            result = alu_result;   // ULA RV32I padrão
        end
    end

endmodule