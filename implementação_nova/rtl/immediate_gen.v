module immediate_gen (
    input  wire [31:0] i_instruction,
    output reg  [31:0] o_immediate
);
    localparam I_type = 7'b0010011, S_type = 7'b0100011, B_type = 7'b1100011;
    localparam U_type = 7'b0110111, J_type = 7'b1101111, LOAD   = 7'b0000011;
    localparam JALR   = 7'b1100111, AUIPC  = 7'b0010111;

    wire [6:0] opcode = i_instruction[6:0];

    always @(*) begin
        case (opcode)
            I_type, LOAD, JALR: o_immediate = {{20{i_instruction[31]}}, i_instruction[31:20]};
            S_type:             o_immediate = {{20{i_instruction[31]}}, i_instruction[31:25], i_instruction[11:7]};
            B_type:             o_immediate = {{20{i_instruction[31]}}, i_instruction[7], i_instruction[30:25], i_instruction[11:8], 1'b0};
            U_type, AUIPC:      o_immediate = {i_instruction[31:12], 12'b0};
            J_type:             o_immediate = {{12{i_instruction[31]}}, i_instruction[19:12], i_instruction[20], i_instruction[30:21], 1'b0};
            default:            o_immediate = 32'b0;
        endcase
    end
endmodule