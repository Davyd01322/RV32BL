`timescale 1ns/1ps

module testbench(); 

    reg clk = 0;
    reg rst = 0;
    reg [6:0] opcode = 0;
    reg [2:0] funct3 = 0;
    reg [6:0] funct7 = 0;
    reg branch_taken = 0;

    wire pc_we;
    wire pc_src;
    wire ir_we;
    wire reg_we;
    wire mem_read;
    wire mem_write;
    wire alu_src_a;
    wire [1:0] alu_src_b;
    wire [3:0] alu_op;
    wire [2:0] wb_sel;
    wire [2:0] state_o;

    integer errors = 0;

    // Estados da FSM
    localparam S_FETCH     = 3'd0;
    localparam S_DECODE    = 3'd1;
    localparam S_EXECUTE   = 3'd2;
    localparam S_MEMORY    = 3'd3;
    localparam S_WRITEBACK = 3'd4;

    // Opcodes RV32I
    localparam OPC_R_TYPE  = 7'b0110011;
    localparam OPC_I_TYPE  = 7'b0010011;
    localparam OPC_LOAD    = 7'b0000011;
    localparam OPC_STORE   = 7'b0100011;
    localparam OPC_BRANCH  = 7'b1100011;
    localparam OPC_JAL     = 7'b1101111;
    localparam OPC_JALR    = 7'b1100111;
    localparam OPC_LUI     = 7'b0110111;
    localparam OPC_AUIPC   = 7'b0010111;

    // Códigos da ULA (Tabela 9 do Block Guide)
    localparam ALU_PASS_B  = 4'h0;
    localparam ALU_ADD     = 4'h1;
    localparam ALU_SUB     = 4'h2;
    localparam ALU_AND     = 4'h3;
    localparam ALU_OR      = 4'h4;
    localparam ALU_XOR     = 4'h5;
    localparam ALU_SLL     = 4'h6;
    localparam ALU_SRL     = 4'h7;
    localparam ALU_SRA     = 4'h8;
    localparam ALU_SLT     = 4'h9;
    localparam ALU_SLTU    = 4'hA;

    // Clock de 10ns de período (100 MHz) para visualização limpa no Waveform
    always #5 clk = ~clk;

    // Instância original gerada pelo ChipInventor
    top ai45(
        .clk(clk),
        .rst(rst),
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .branch_taken(branch_taken),
        .pc_we(pc_we),
        .pc_src(pc_src),
        .ir_we(ir_we),
        .reg_we(reg_we),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .alu_src_a(alu_src_a),
        .alu_src_b(alu_src_b),
        .alu_op(alu_op),
        .wb_sel(wb_sel),
        .state_o(state_o)
    );

    // -------------------------------------------------------------------------
    // Task de verificação completa lendo diretamente os fios da FSM
    // -------------------------------------------------------------------------
    task check_ctrl(
        input [2:0] exp_state,
        input       exp_pc_we,
        input       exp_pc_src,
        input       exp_ir_we,
        input       exp_reg_we,
        input       exp_mem_read,
        input       exp_mem_write,
        input       exp_alu_a,
        input [1:0] exp_alu_b,
        input [3:0] exp_alu_op,
        input [2:0] exp_wb_sel,
        input [8*50-1:0] test_name
    );
        begin
            #1; // Aguarda estabilização combinacional após a borda de clock
            if (state_o   !== exp_state     ||
                pc_we     !== exp_pc_we     ||
                pc_src    !== exp_pc_src    ||
                ir_we     !== exp_ir_we     ||
                reg_we    !== exp_reg_we    ||
                mem_read  !== exp_mem_read  ||
                mem_write !== exp_mem_write ||
                alu_src_a !== exp_alu_a     ||
                alu_src_b !== exp_alu_b     ||
                alu_op    !== exp_alu_op    ||
                wb_sel    !== exp_wb_sel) begin
                
                $display("[FAIL] %0s", test_name);
                $display("       Obtido  -> state=%0d | pc_we=%b pc_src=%b ir_we=%b reg_we=%b mem_r=%b mem_w=%b | alu_a=%b alu_b=%0d alu_op=%h wb_sel=%0d",
                         state_o, pc_we, pc_src, ir_we, reg_we, mem_read, mem_write, alu_src_a, alu_src_b, alu_op, wb_sel);
                $display("       Esperado-> state=%0d | pc_we=%b pc_src=%b ir_we=%b reg_we=%b mem_r=%b mem_w=%b | alu_a=%b alu_b=%0d alu_op=%h wb_sel=%0d",
                         exp_state, exp_pc_we, exp_pc_src, exp_ir_we, exp_reg_we, exp_mem_read, exp_mem_write, exp_alu_a, exp_alu_b, exp_alu_op, exp_wb_sel);
                errors = errors + 1;
            end else begin
                $display("[PASS] %0s (state=%0d)", test_name, state_o);
            end
        end
    endtask

    initial begin
        $display("==================================================");
        $display("     TESTBENCH: UNIDADE DE CONTROLE (FSM 5 EST.)  ");
        $display("==================================================");

        // ---------------------------------------------------------------------
        // 1. TESTE DE RESET ASSÍNCRONO -> Estado S_FETCH
        // ---------------------------------------------------------------------
        rst = 1;
        #12;
        check_ctrl(S_FETCH, 0, 0, 1, 0, 1, 0, 0, 2'd0, ALU_ADD, 2'd0, "1. Reset -> S_FETCH (mem_read=1, ir_we=1)");
        
        @(negedge clk);
        rst = 0;

        // ---------------------------------------------------------------------
        // 2. INSTRUÇÃO TIPO R: SUB (4 ciclos: FETCH -> DECODE -> EXEC -> WB)
        // ---------------------------------------------------------------------
        opcode = OPC_R_TYPE; funct3 = 3'b000; funct7 = 7'b0100000; // SUB
        
        @(posedge clk); // Vai para DECODE
        check_ctrl(S_DECODE, 0, 0, 0, 0, 0, 0, 0, 2'd0, ALU_ADD, 2'd0, "2a. SUB: S_DECODE");

        @(posedge clk); // Vai para EXECUTE
        check_ctrl(S_EXECUTE, 0, 0, 0, 0, 0, 0, 0, 2'd0, ALU_SUB, 2'd0, "2b. SUB: S_EXECUTE (alu_op=SUB, src_a=rs1, src_b=rs2)");

        @(posedge clk); // Pula MEMORY e vai para WRITEBACK
        check_ctrl(S_WRITEBACK, 1, 0, 0, 1, 0, 0, 0, 2'd0, ALU_ADD, 2'd0, "2c. SUB: S_WRITEBACK (reg_we=1, pc_we=1, wb_sel=ALU)");

        @(posedge clk); // Retorna ao FETCH
        check_ctrl(S_FETCH, 0, 0, 1, 0, 1, 0, 0, 2'd0, ALU_ADD, 2'd0, "2d. SUB: Retorno ao S_FETCH");

        // ---------------------------------------------------------------------
        // 3. INSTRUÇÃO TIPO I: SRAI (4 ciclos: FETCH -> DECODE -> EXEC -> WB)
        // ---------------------------------------------------------------------
        opcode = OPC_I_TYPE; funct3 = 3'b101; funct7 = 7'b0100000; // SRAI

        @(posedge clk); // DECODE
        check_ctrl(S_DECODE, 0, 0, 0, 0, 0, 0, 0, 2'd0, ALU_ADD, 2'd0, "3a. SRAI: S_DECODE");

        @(posedge clk); // EXECUTE
        check_ctrl(S_EXECUTE, 0, 0, 0, 0, 0, 0, 0, 2'd1, ALU_SRA, 2'd0, "3b. SRAI: S_EXECUTE (alu_op=SRA, src_b=Imm)");

        @(posedge clk); // WRITEBACK
        check_ctrl(S_WRITEBACK, 1, 0, 0, 1, 0, 0, 0, 2'd0, ALU_ADD, 2'd0, "3c. SRAI: S_WRITEBACK");

        @(posedge clk); // FETCH
        check_ctrl(S_FETCH, 0, 0, 1, 0, 1, 0, 0, 2'd0, ALU_ADD, 2'd0, "3d. SRAI: Retorno ao S_FETCH");

        // ---------------------------------------------------------------------
        // 4. INSTRUÇÃO LOAD: LW (5 ciclos: FETCH -> DEC -> EXEC -> MEM -> WB)
        // ---------------------------------------------------------------------
        opcode = OPC_LOAD; funct3 = 3'b010; funct7 = 7'b0000000; // LW

        @(posedge clk); // DECODE
        check_ctrl(S_DECODE, 0, 0, 0, 0, 0, 0, 0, 2'd0, ALU_ADD, 2'd0, "4a. LW: S_DECODE");

        @(posedge clk); // EXECUTE (Calcula endereço rs1 + imm)
        check_ctrl(S_EXECUTE, 0, 0, 0, 0, 0, 0, 0, 2'd1, ALU_ADD, 2'd0, "4b. LW: S_EXECUTE (Calc Endereco: rs1 + Imm)");

        @(posedge clk); // MEMORY (Lê da DMEM)
        check_ctrl(S_MEMORY, 0, 0, 0, 0, 1, 0, 0, 2'd0, ALU_ADD, 2'd0, "4c. LW: S_MEMORY (mem_read=1)");

        @(posedge clk); // WRITEBACK (Grava dado da memória no RegFile)
        check_ctrl(S_WRITEBACK, 1, 0, 0, 1, 0, 0, 0, 2'd0, ALU_ADD, 2'd1, "4d. LW: S_WRITEBACK (reg_we=1, wb_sel=MemData)");

        @(posedge clk); // FETCH
        check_ctrl(S_FETCH, 0, 0, 1, 0, 1, 0, 0, 2'd0, ALU_ADD, 2'd0, "4e. LW: Retorno ao S_FETCH");

        // ---------------------------------------------------------------------
        // 5. INSTRUÇÃO STORE: SW (4 ciclos: FETCH -> DEC -> EXEC -> MEM)
        // ---------------------------------------------------------------------
        opcode = OPC_STORE; funct3 = 3'b010;

        @(posedge clk); // DECODE
        check_ctrl(S_DECODE, 0, 0, 0, 0, 0, 0, 0, 2'd0, ALU_ADD, 2'd0, "5a. SW: S_DECODE");

        @(posedge clk); // EXECUTE (Calcula endereço rs1 + imm)
        check_ctrl(S_EXECUTE, 0, 0, 0, 0, 0, 0, 0, 2'd1, ALU_ADD, 2'd0, "5b. SW: S_EXECUTE (Calc Endereco: rs1 + Imm)");

        @(posedge clk); // MEMORY (Escreve na DMEM e já atualiza PC+4)
        check_ctrl(S_MEMORY, 1, 0, 0, 0, 0, 1, 0, 2'd0, ALU_ADD, 2'd0, "5c. SW: S_MEMORY (mem_write=1, pc_we=1, reg_we=0)");

        @(posedge clk); // Volta direto para FETCH (Store não tem Writeback)
        check_ctrl(S_FETCH, 0, 0, 1, 0, 1, 0, 0, 2'd0, ALU_ADD, 2'd0, "5d. SW: Retorno direto ao S_FETCH");

        // ---------------------------------------------------------------------
        // 6. INSTRUÇÃO BRANCH: BEQ (Tomado vs Não Tomado - 3 ciclos)
        // ---------------------------------------------------------------------
        // 6A: Branch Tomado (branch_taken = 1)
        opcode = OPC_BRANCH; funct3 = 3'b000; branch_taken = 1;

        @(posedge clk); // DECODE
        check_ctrl(S_DECODE, 0, 0, 0, 0, 0, 0, 0, 2'd0, ALU_ADD, 2'd0, "6a. BEQ (Tomado): S_DECODE");

        @(posedge clk); // EXECUTE (Atualiza PC com alvo do salto: pc_src=1)
        check_ctrl(S_EXECUTE, 1, 1, 0, 0, 0, 0, 0, 2'd0, ALU_ADD, 2'd0, "6b. BEQ (Tomado): S_EXECUTE (pc_we=1, pc_src=1)");

        @(posedge clk); // Volta direto para FETCH
        check_ctrl(S_FETCH, 0, 0, 1, 0, 1, 0, 0, 2'd0, ALU_ADD, 2'd0, "6c. BEQ (Tomado): Retorno ao S_FETCH");

        // 6B: Branch Não Tomado (branch_taken = 0)
        branch_taken = 0;
        @(posedge clk); // DECODE
        @(posedge clk); // EXECUTE (Atualiza PC com PC+4: pc_src=0)
        check_ctrl(S_EXECUTE, 1, 0, 0, 0, 0, 0, 0, 2'd0, ALU_ADD, 2'd0, "6d. BEQ (Nao Tomado): S_EXECUTE (pc_we=1, pc_src=0)");

        @(posedge clk); // FETCH
        check_ctrl(S_FETCH, 0, 0, 1, 0, 1, 0, 0, 2'd0, ALU_ADD, 2'd0, "6e. BEQ (Nao Tomado): Retorno ao S_FETCH");

        // ---------------------------------------------------------------------
        // 7. INSTRUÇÕES UPPER IMMEDIATE: LUI e AUIPC
        // ---------------------------------------------------------------------
        // 7A: LUI (Usa ALU_PASS_B)
        opcode = OPC_LUI;
        @(posedge clk); // DECODE
        @(posedge clk); // EXECUTE
        check_ctrl(S_EXECUTE, 0, 0, 0, 0, 0, 0, 0, 2'd1, ALU_PASS_B, 2'd0, "7a. LUI: S_EXECUTE (alu_op=PASS_B, src_b=Imm)");
        @(posedge clk); // WRITEBACK
        @(posedge clk); // FETCH

        // 7B: AUIPC (Soma PC + Imediato: alu_src_a=1, alu_src_b=1)
        opcode = OPC_AUIPC;
        @(posedge clk); // DECODE
        @(posedge clk); // EXECUTE
        check_ctrl(S_EXECUTE, 0, 0, 0, 0, 0, 0, 1, 2'd1, ALU_ADD, 2'd0, "7b. AUIPC: S_EXECUTE (alu_op=ADD, src_a=PC, src_b=Imm)");
        @(posedge clk); // WRITEBACK
        @(posedge clk); // FETCH

        // ---------------------------------------------------------------------
        // 8. INSTRUÇÃO JUMP: JAL (Salta no EXECUTE e salva PC+4 no WRITEBACK)
        // ---------------------------------------------------------------------
        opcode = OPC_JAL;
        @(posedge clk); // DECODE
        @(posedge clk); // EXECUTE
        check_ctrl(S_EXECUTE, 1, 1, 0, 0, 0, 0, 0, 2'd0, ALU_ADD, 2'd0, "8a. JAL: S_EXECUTE (pc_we=1, pc_src=1)");

        @(posedge clk); // WRITEBACK (Salva link PC+4: wb_sel=2)
        check_ctrl(S_WRITEBACK, 1, 0, 0, 1, 0, 0, 0, 2'd0, ALU_ADD, 2'd2, "8b. JAL: S_WRITEBACK (reg_we=1, wb_sel=PC+4)");

        @(posedge clk); // FETCH
        check_ctrl(S_FETCH, 0, 0, 1, 0, 1, 0, 0, 2'd0, ALU_ADD, 2'd0, "8c. JAL: Retorno ao S_FETCH");

        // ---------------------------------------------------------------------
        // 9. PROTEÇÃO CONTRA OPCODE INVÁLIDO (Aborta no DECODE -> FETCH)
        // ---------------------------------------------------------------------
        opcode = 7'b1111111; // Opcode inexistente
        @(posedge clk); // DECODE
        check_ctrl(S_DECODE, 0, 0, 0, 0, 0, 0, 0, 2'd0, ALU_ADD, 2'd0, "9a. Opcode Invalido: S_DECODE");

        @(posedge clk); // Deve abortar e voltar direto para S_FETCH
        check_ctrl(S_FETCH, 0, 0, 1, 0, 1, 0, 0, 2'd0, ALU_ADD, 2'd0, "9b. Opcode Invalido: Abortou para S_FETCH");

        #10;
        $display("==================================================");
        if (errors == 0)
            $display(">>> TODOS OS TESTES DA FSM PASSARAM COM SUCESSO! <<<");
        else
            $display(">>> TOTAL DE FALHAS ENCONTRADAS: %0d <<<", errors);
        $display("==================================================");
        $finish; 
    end 

    initial begin 
        $dumpfile("testbench.vcd");
        $dumpvars(0, testbench);
    end 

endmodule