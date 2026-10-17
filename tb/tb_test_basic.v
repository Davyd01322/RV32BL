`timescale 1ns/1ps

// ==============================================================================
// ChampionCHIP eXperience - Fase 2
// Equipe: 1155_do_Ceará
// Integrantes: Francisco de Assis Barroso Sousa Filho & Davyd Pinheiro
// Processador: RVBL-2 (RV32BL2) - Arquitetura Multi-Ciclo RISC-V RV32I+Zmmul+Xicrc
//
// Testbench Oficial de Validação do Firmware: tb_test_basic.v
// Firmware Testado: firmware/test_basic.s (pré-carregado no imem_rom do chip)
//
// Para visualização de Waveforms limpas no ChipInventor / GTKWave, monitore:
//   1. top.clk_i, top.rst_i
//   2. blkProj15849_12.state_o     (FSM: FETCH, DECODE, EXECUTE, MEMORY, WRITEBACK)
//   3. blk4869_34.pc_o             (Program Counter atual)
//   4. blk4869_34.instr_o          (Instrução no registrador IR)
//   5. blkProj15847_11.we          (Write Enable do Banco de Registradores)
//   6. blkProj15847_11.wa          (Endereço de Escrita rd)
//   7. blkProj15847_11.wd          (Dado de Escrita em rd)
// ==============================================================================

module testbench();

    // Sinais da interface do chip top
    reg        clk_i   = 0;
    reg        rst_i   = 1; // Inicia em RESET ativo
    reg        rx_i    = 1; // UART Idle = nível alto
    wire       tx_o;
    wire [7:0] pins_io;

    // Gerador de Clock de 50 MHz (período de 20 ns: 10 ns baixo, 10 ns alto)
    always begin
        #10 clk_i = ~clk_i;
    end

    // Instância oficial do chip top gerado pelo ChipInventor
    top ai45 (
        .clk_i(clk_i),
        .rst_i(rst_i),
        .rx_i(rx_i),
        .tx_o(tx_o),
        .pins_io(pins_io)
    );

    // ==========================================================================
    // Variáveis de Controle, Rastreamento e Métricas
    // ==========================================================================
    integer cycle_count    = 0;
    integer instr_count    = 0;
    integer wb_count       = 0;
    integer total_errors   = 0;
    integer reg_errors     = 0;
    reg     program_halted = 0;
    integer i;

    // Banco de registradores sombra atualizado no Writeback
    reg [31:0] shadow_regs [0:31];

    // Tabela de valores esperados para cada registrador (x0 a x31)
    reg [31:0] exp_regs [0:31];

    // ==========================================================================
    // Decodificadores de Nomes ABI, Estados da FSM e Descrições de Teste
    // ==========================================================================
    function [8*6-1:0] get_abi_name;
        input [4:0] reg_idx;
        begin
            case (reg_idx)
                5'd0:  get_abi_name = "zero  ";
                5'd1:  get_abi_name = "ra    ";
                5'd2:  get_abi_name = "sp    ";
                5'd3:  get_abi_name = "gp    ";
                5'd4:  get_abi_name = "tp    ";
                5'd5:  get_abi_name = "t0    ";
                5'd6:  get_abi_name = "t1    ";
                5'd7:  get_abi_name = "t2    ";
                5'd8:  get_abi_name = "s0/fp ";
                5'd9:  get_abi_name = "s1    ";
                5'd10: get_abi_name = "a0    ";
                5'd11: get_abi_name = "a1    ";
                5'd12: get_abi_name = "a2    ";
                5'd13: get_abi_name = "a3    ";
                5'd14: get_abi_name = "a4    ";
                5'd15: get_abi_name = "a5    ";
                5'd16: get_abi_name = "a6    ";
                5'd17: get_abi_name = "a7    ";
                5'd18: get_abi_name = "s2    ";
                5'd19: get_abi_name = "s3    ";
                5'd20: get_abi_name = "s4    ";
                5'd21: get_abi_name = "s5    ";
                5'd22: get_abi_name = "s6    ";
                5'd23: get_abi_name = "s7    ";
                5'd24: get_abi_name = "s8    ";
                5'd25: get_abi_name = "s9    ";
                5'd26: get_abi_name = "s10   ";
                5'd27: get_abi_name = "s11   ";
                5'd28: get_abi_name = "t3    ";
                5'd29: get_abi_name = "t4    ";
                5'd30: get_abi_name = "t5/err";
                5'd31: get_abi_name = "t6/sig";
                default: get_abi_name = "unk   ";
            endcase
        end
    endfunction

    function [8*10-1:0] get_state_name;
        input [2:0] state;
        begin
            case (state)
                3'd0: get_state_name = "FETCH     ";
                3'd1: get_state_name = "DECODE    ";
                3'd2: get_state_name = "EXECUTE   ";
                3'd3: get_state_name = "MEMORY    ";
                3'd4: get_state_name = "WRITEBACK ";
                default: get_state_name = "UNKNOWN   ";
            endcase
        end
    endfunction

    function [8*28-1:0] get_test_desc;
        input [4:0] reg_idx;
        begin
            case (reg_idx)
                5'd1:  get_test_desc = "LUI (0x12345000)            ";
                5'd2:  get_test_desc = "AUIPC (0x0040000C)          ";
                5'd3:  get_test_desc = "ADDI (10)                   ";
                5'd4:  get_test_desc = "ADDI (-5)                   ";
                5'd5:  get_test_desc = "SLTI (10 < 20 -> 1)         ";
                5'd6:  get_test_desc = "SLTI (10 < 5 -> 0)          ";
                5'd7:  get_test_desc = "SLTIU (10 < 20 unsigned)    ";
                5'd8:  get_test_desc = "SLTIU (-5 < 10 unsigned)    ";
                5'd9:  get_test_desc = "XORI (10 ^ 15 -> 5)         ";
                5'd10: get_test_desc = "ORI (10 | 5 -> 15)          ";
                5'd11: get_test_desc = "ANDI (10 & 14 -> 10)        ";
                5'd12: get_test_desc = "SLLI (10 << 2 -> 40)        ";
                5'd13: get_test_desc = "SRLI (40 >> 1 -> 20)        ";
                5'd14: get_test_desc = "SRAI (-5 >>> 1 -> -3)       ";
                5'd15: get_test_desc = "ADD (10 + 20 -> 30)         ";
                5'd16: get_test_desc = "SUB (20 - 10 -> 10)         ";
                5'd17: get_test_desc = "SLL (10 << 1 -> 20)         ";
                5'd18: get_test_desc = "SLT (-5 < 10 signed -> 1)   ";
                5'd19: get_test_desc = "SLTU (10 < -5 unsigned -> 1)";
                5'd20: get_test_desc = "XOR (10 ^ 20 -> 30)         ";
                5'd21: get_test_desc = "SRL (20 >> 1 -> 10)         ";
                5'd22: get_test_desc = "SRA (-5 >>> 1 -> -3)        ";
                5'd23: get_test_desc = "OR (10 | 20 -> 30)          ";
                5'd24: get_test_desc = "AND (10 & 20 -> 0)          ";
                5'd25: get_test_desc = "JAL Retorno (0x0040009C)    ";
                5'd26: get_test_desc = "AUIPC+ADDI Alvo (0x004000B0)";
                5'd27: get_test_desc = "JALR Retorno (0x004000AC)   ";
                5'd28: get_test_desc = "ADDI Dado SW (1155)         ";
                5'd29: get_test_desc = "LW Lido da DMEM (1155)      ";
                5'd30: get_test_desc = "Contador de Erros (=0)      ";
                5'd31: get_test_desc = "Assinatura Equipe 1155      ";
                default: get_test_desc = "Registrador x0 (Zero)       ";
            endcase
        end
    endfunction

    // ==========================================================================
    // Inicialização da Tabela de Valores Esperados
    // ==========================================================================
    initial begin
        exp_regs[ 0] = 32'h00000000; // x0: Fixo em zero por hardware
        exp_regs[ 1] = 32'h12345000; // x1: LUI 0x12345
        exp_regs[ 2] = 32'h0040000C; // x2: AUIPC 0x0 (PC = 0x0040000C)
        exp_regs[ 3] = 32'h0000000A; // x3: ADDI 10
        exp_regs[ 4] = 32'hFFFFFFFB; // x4: ADDI -5
        exp_regs[ 5] = 32'h00000001; // x5: SLTI (10 < 20 -> 1)
        exp_regs[ 6] = 32'h00000000; // x6: SLTI (10 < 5 -> 0)
        exp_regs[ 7] = 32'h00000001; // x7: SLTIU (10 < 20 unsigned -> 1)
        exp_regs[ 8] = 32'h00000000; // x8: SLTIU (-5 < 10 unsigned -> 0)
        exp_regs[ 9] = 32'h00000005; // x9: XORI (10 ^ 15 -> 5)
        exp_regs[10] = 32'h0000000F; // x10: ORI (10 | 5 -> 15)
        exp_regs[11] = 32'h0000000A; // x11: ANDI (10 & 14 -> 10)
        exp_regs[12] = 32'h00000028; // x12: SLLI (10 << 2 -> 40)
        exp_regs[13] = 32'h00000014; // x13: SRLI (40 >> 1 -> 20)
        exp_regs[14] = 32'hFFFFFFFD; // x14: SRAI (-5 >>> 1 -> -3)
        exp_regs[15] = 32'h0000001E; // x15: ADD (10 + 20 -> 30)
        exp_regs[16] = 32'h0000000A; // x16: SUB (20 - 10 -> 10)
        exp_regs[17] = 32'h00000014; // x17: SLL (10 << 1 -> 20)
        exp_regs[18] = 32'h00000001; // x18: SLT (-5 < 10 signed -> 1)
        exp_regs[19] = 32'h00000001; // x19: SLTU (10 < -5 unsigned -> 1)
        exp_regs[20] = 32'h0000001E; // x20: XOR (10 ^ 20 -> 30)
        exp_regs[21] = 32'h0000000A; // x21: SRL (20 >> 1 -> 10)
        exp_regs[22] = 32'hFFFFFFFD; // x22: SRA (-5 >>> 1 -> -3)
        exp_regs[23] = 32'h0000001E; // x23: OR (10 | 20 -> 30)
        exp_regs[24] = 32'h00000000; // x24: AND (10 & 20 -> 0)
        exp_regs[25] = 32'h0040009C; // x25: JAL link (PC+4 = 0x0040009C)
        exp_regs[26] = 32'h004000B0; // x26: AUIPC+ADDI (0x004000A0 + 16 = 0x004000B0)
        exp_regs[27] = 32'h004000AC; // x27: JALR link (PC+4 = 0x004000AC)
        exp_regs[28] = 32'h00000483; // x28: ADDI (1155)
        exp_regs[29] = 32'h00000483; // x29: LW da DMEM (1155)
        exp_regs[30] = 32'h00000000; // x30: Contador de erros (ZERO)
        exp_regs[31] = 32'h00001155; // x31: Assinatura da Equipe 1155 (0x1155)

        for (i = 0; i < 32; i = i + 1) begin
            shadow_regs[i] = 32'h00000000;
        end
    end

    // ==========================================================================
    // Rastreamento Contínuo de Ciclos, Instruções e Writeback no Clock
    // ==========================================================================
    always @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            cycle_count <= 0;
            instr_count <= 0;
            wb_count    <= 0;
            for (i = 0; i < 32; i = i + 1) begin
                shadow_regs[i] <= 32'h00000000;
            end
        end else begin
            cycle_count <= cycle_count + 1;

            // Incrementa contagem de instruções sempre que entra em FETCH
            if (ai45.blkProj15849_12.state_o == 3'd0) begin
                instr_count <= instr_count + 1;
            end

            // Monitoramento e captura de escrita no Banco de Registradores
            if (ai45.blkProj15847_11.we && (ai45.blkProj15847_11.wa != 5'd0)) begin
                shadow_regs[ai45.blkProj15847_11.wa] <= ai45.blkProj15847_11.wd;
                wb_count <= wb_count + 1;
                $display("[CICLO %4d | %7t ns] [WB] x%02d (%s) <= 0x%08h (%0d)",
                         cycle_count, $time,
                         ai45.blkProj15847_11.wa,
                         get_abi_name(ai45.blkProj15847_11.wa),
                         ai45.blkProj15847_11.wd,
                         $signed(ai45.blkProj15847_11.wd));
            end
        end
    end

    // ==========================================================================
    // Sequência Principal do Teste
    // ==========================================================================
    initial begin
        $display("================================================================================");
        $display("  CHAMPIONCHIP 2026 - EQUIPE 1155_DO_CEARA");
        $display("  TESTBENCH DE VALIDAÇÃO: firmware/test_basic.s no Processador RVBL-2 (RV32BL2)");
        $display("================================================================================");

        // 1. Aplica Reset por 40 ns (2 ciclos completos de 50 MHz)
        rst_i = 1;
        #40;
        @(negedge clk_i);
        rst_i = 0;
        $display("[%7t ns] Reset liberado! Processador iniciando busca de instruções em 0x00400000...", $time);

        // 2. Aguarda até o firmware atingir o loop de término (.L_halt @ 0x004000D4)
        //    com limite de proteção de 600 ciclos (12.000 ns)
        while (!program_halted && (cycle_count < 600)) begin
            @(posedge clk_i);
            if (!rst_i && (ai45.blk4869_34.pc_o == 32'h004000D4)) begin
                // Chegou em .L_halt: jal zero, .L_halt
                // Aguarda 4 ciclos adicionais para estabilização total
                repeat (4) @(posedge clk_i);
                program_halted = 1;
            end
        end

        // 3. Verifica condição de término
        if (!program_halted) begin
            $display("\n[ERRO FATAL] TIMEOUT! O processador não atingiu o endereço 0x004000D4 em 600 ciclos.");
            $display("             PC atual = 0x%08h, Instrução = 0x%08h, Estado FSM = %0d (%s)",
                     ai45.blk4869_34.pc_o, ai45.blk4869_34.instr_o,
                     ai45.blkProj15849_12.state_o, get_state_name(ai45.blkProj15849_12.state_o));
            total_errors = total_errors + 1;
        end else begin
            $display("\n[%7t ns] Loop de finalização (.L_halt @ 0x004000D4) alcançado com sucesso!", $time);
        end

        // 4. Executa a bateria completa de checagem dos registradores e diagnóstico
        verify_results();

        $finish;
    end

    // ==========================================================================
    // Task de Verificação Automática dos Resultados
    // ==========================================================================
    task verify_results;
        integer r;
        reg [31:0] actual_val;
        reg [31:0] actual_x30;
        reg [31:0] actual_x31;
        reg [8*6-1:0] status_str;
        real cpi;
        begin
            actual_x30 = shadow_regs[30];
            actual_x31 = shadow_regs[31];

            $display("\n================================================================================");
            $display("                    AVALIAÇÃO DOS REGISTRADORES DE STATUS");
            $display("================================================================================");

            // Verificação do registrador de erros x30
            if (actual_x30 == 32'h00000000) begin
                $display("  [OK] x30 (Contador de Falhas) = 0x00000000 (Nenhum erro de execução reportado)");
            end else begin
                $display("  [FALHA] x30 = 0x%08h! Falhas detectadas nos testes de desvio/salto/memória:", actual_x30);
                if (actual_x30[0]) $display("    -> Bit 0 (+1)   : Falha no teste BEQ (Branch if Equal)");
                if (actual_x30[1]) $display("    -> Bit 1 (+2)   : Falha no teste BNE (Branch if Not Equal)");
                if (actual_x30[2]) $display("    -> Bit 2 (+4)   : Falha no teste BLT (Branch if Less Than signed)");
                if (actual_x30[3]) $display("    -> Bit 3 (+8)   : Falha no teste BGE (Branch if Greater or Equal signed)");
                if (actual_x30[4]) $display("    -> Bit 4 (+16)  : Falha no teste BLTU (Branch if Less Than unsigned)");
                if (actual_x30[5]) $display("    -> Bit 5 (+32)  : Falha no teste BGEU (Branch if Greater or Equal unsigned)");
                if (actual_x30[6]) $display("    -> Bit 6 (+64)  : Falha no teste JAL (Jump and Link)");
                if (actual_x30[7]) $display("    -> Bit 7 (+128) : Falha no teste JALR (Jump and Link Register)");
                if (actual_x30[8]) $display("    -> Bit 8 (+256) : Falha no acesso à Memória RAM (SW / LW)");
                total_errors = total_errors + 1;
            end

            // Verificação da assinatura final da equipe x31
            if (actual_x31 == 32'h00001155) begin
                $display("  [OK] x31 (Assinatura Equipe 1155_do_Ceará) = 0x00001155 (ASSINATURA CONFIRMADA!)");
            end else begin
                $display("  [FALHA] x31 = 0x%08h (Esperado: 0x00001155 - Assinatura ausente ou inválida!)", actual_x31);
                total_errors = total_errors + 1;
            end

            // Tabela detalhada de todos os registradores x1 a x31
            $display("\n--------------------------------------------------------------------------------");
            $display("                 RELATÓRIO COMPLETO DO BANCO DE REGISTRADORES");
            $display("--------------------------------------------------------------------------------");
            $display(" Reg | ABI   | Valor Obtido | Valor Esperado | Descrição do Teste           | Status ");
            $display("-----+-------+--------------+----------------+------------------------------+--------");

            for (r = 1; r < 32; r = r + 1) begin
                actual_val = shadow_regs[r];
                if (actual_val !== exp_regs[r]) begin
                    reg_errors = reg_errors + 1;
                    status_str = "[FAIL]";
                end else begin
                    status_str = "[ OK ]";
                end
                $display(" x%02d | %s |  0x%08h  |   0x%08h   | %-28s | %s",
                         r, get_abi_name(r), actual_val, exp_regs[r], get_test_desc(r), status_str);
            end
            $display("--------------------------------------------------------------------------------");

            // Cálculo do CPI (Cycles Per Instruction)
            if (instr_count > 0)
                cpi = (1.0 * cycle_count) / instr_count;
            else
                cpi = 0.0;

            // Banner Final de Resultado
            if (total_errors == 0 && reg_errors == 0) begin
                $display("\n================================================================================");
                $display(">>> [PASS] O PROCESSADOR RVBL-2 EXECUTOU O TEST_BASIC.S COM 100%% DE SUCESSO! <<<");
                $display("================================================================================");
                $display("  Processador:              RVBL-2 (RV32BL2) - Equipe 1155_do_Ceará");
                $display("  Instruções Validadas:     LUI, AUIPC, ADDI, SLTI, SLTIU, XORI, ORI, ANDI,");
                $display("                            SLLI, SRLI, SRAI, ADD, SUB, SLL, SLT, SLTU,");
                $display("                            XOR, SRL, SRA, OR, AND, BEQ, BNE, BLT, BGE,");
                $display("                            BLTU, BGEU, JAL, JALR, SW, LW");
                $display("  Ciclos de Clock Totais:   %0d ciclos (em 50 MHz = %0.1f ns)", cycle_count, cycle_count * 20.0);
                $display("  Instruções Executadas:    %0d instruções", instr_count);
                $display("  Operações de Writeback:   %0d gravações em registradores", wb_count);
                $display("  CPI Médio do Core:        %0.2f ciclos/instrução", cpi);
                $display("  Falhas nos Registradores: 0 falhas");
                $display("  Código de Erro (x30):     0x00000000 (PERFEITO)");
                $display("  Assinatura Final  (x31):  0x00001155 (EQUIPE 1155_DO_CEARA)");
                $display("================================================================================\n");
            end else begin
                $display("\n================================================================================");
                $display(">>> [FAIL] O TESTBENCH DETECTOU %0d ERRO(S) NA EXECUÇÃO DO TEST_BASIC.S! <<<", reg_errors + total_errors);
                $display("================================================================================\n");
            end
        end
    endtask

    // ==========================================================================
    // Dump de Waveforms (VCD) para inspeção visual no ChipInventor ou GTKWave
    // ==========================================================================
    initial begin
        $dumpfile("test_basic.vcd");
        $dumpvars(0, testbench);
    end

endmodule
