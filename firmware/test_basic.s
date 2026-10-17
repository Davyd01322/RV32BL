# ==============================================================================
# ChampionCHIP - Equipe 1155_do_Ceará
# Processador RVBL-2 (RV32BL2) - Multi-Ciclo
# Firmware de Validação: test_basic.s
#
# Cobre todas as instruções ativas do núcleo:
# 1. Upper Immediate: LUI, AUIPC
# 2. Aritmética e Lógica com Imediato: ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI
# 3. Aritmética e Lógica Registrador-Registrador: ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND
# 4. Desvios Condicionais: BEQ, BNE, BLT, BGE, BLTU, BGEU
# 5. Saltos Incondicionais: JAL, JALR
# 6. Acesso à Memória: SW, LW
#
# Registradores especiais de monitoramento de teste:
#   x30: Contador de falhas (0 = sucesso total)
#   x31: Assinatura de sucesso final (0x00001155)
# ==============================================================================

    .section .text.init
    .globl _start

_start:
    # --------------------------------------------------------------------------
    # Inicialização dos registradores de teste
    # --------------------------------------------------------------------------
    addi x30, zero, 0          # x30 = contador de erros (0 = nenhum erro)
    addi x31, zero, 0          # x31 = assinatura final (será 0x1155 ao concluir)

    # ==========================================================================
    # SEÇÃO 1: UPPER IMMEDIATE (LUI, AUIPC)
    # ==========================================================================
    lui   x1, 0x12345          # x1 = 0x12345000
    auipc x2, 0                # x2 = PC atual (0x0040000C)

    # ==========================================================================
    # SEÇÃO 2: ARITMÉTICA E LÓGICA COM IMEDIATO (TIPO I)
    # ==========================================================================
    addi  x3, zero, 10         # x3 = 10
    addi  x4, zero, -5         # x4 = -5 (0xFFFFFFFB)
    slti  x5, x3, 20           # x5 = (10 < 20) ? 1 : 0 -> 1
    slti  x6, x3, 5            # x6 = (10 < 5) ? 1 : 0  -> 0
    sltiu x7, x3, 20           # x7 = (10 < 20 unsigned) ? 1 : 0 -> 1
    sltiu x8, x4, 10           # x8 = (-5 < 10 unsigned) ? 1 : 0 -> 0 (0xFFFFFFFB > 10)

    xori  x9, x3, 0x0F         # x9 = 10 ^ 15 = 5
    ori   x10, x3, 0x05        # x10 = 10 | 5 = 15
    andi  x11, x3, 0x0E        # x11 = 10 & 14 = 10

    # Deslocamentos com Imediato
    slli  x12, x3, 2           # x12 = 10 << 2 = 40
    srli  x13, x12, 1          # x13 = 40 >> 1 = 20
    srai  x14, x4, 1           # x14 = -5 >>> 1 = -3 (0xFFFFFFFD)

    # ==========================================================================
    # SEÇÃO 3: ARITMÉTICA E LÓGICA TIPO R
    # ==========================================================================
    add   x15, x3, x13         # x15 = 10 + 20 = 30
    sub   x16, x13, x3         # x16 = 20 - 10 = 10
    sll   x17, x3, x5          # x17 = 10 << 1 = 20
    slt   x18, x4, x3          # x18 = (-5 < 10) ? 1 : 0 -> 1
    sltu  x19, x3, x4          # x19 = (10 < -5 unsigned) ? 1 : 0 -> 1
    xor   x20, x3, x13         # x20 = 10 ^ 20 = 30
    srl   x21, x13, x5         # x21 = 20 >> 1 = 10
    sra   x22, x4, x5          # x22 = -5 >>> 1 = -3
    or    x23, x3, x13         # x23 = 10 | 20 = 30
    and   x24, x3, x13         # x24 = 10 & 20 = 0

    # ==========================================================================
    # SEÇÃO 4: DESVIOS CONDICIONAIS (BRANCHES)
    # ==========================================================================
    # Teste 4.1: BEQ (deve saltar se iguais)
    beq   x3, x16, .L_pass_beq # 10 == 10 ? Salta
    addi  x30, x30, 1          # ERRO BEQ
.L_pass_beq:

    # Teste 4.2: BNE (deve saltar se diferentes)
    bne   x3, x13, .L_pass_bne # 10 != 20 ? Salta
    addi  x30, x30, 2          # ERRO BNE
.L_pass_bne:

    # Teste 4.3: BLT (com sinal: -5 < 10)
    blt   x4, x3, .L_pass_blt  # -5 < 10 ? Salta
    addi  x30, x30, 4          # ERRO BLT
.L_pass_blt:

    # Teste 4.4: BGE (com sinal: 10 >= -5)
    bge   x3, x4, .L_pass_bge  # 10 >= -5 ? Salta
    addi  x30, x30, 8          # ERRO BGE
.L_pass_bge:

    # Teste 4.5: BLTU (sem sinal: 10 < 0xFFFFFFFB)
    bltu  x3, x4, .L_pass_bltu # 10 < -5 unsigned ? Salta
    addi  x30, x30, 16         # ERRO BLTU
.L_pass_bltu:

    # Teste 4.6: BGEU (sem sinal: 0xFFFFFFFB >= 10)
    bgeu  x4, x3, .L_pass_bgeu # -5 unsigned >= 10 ? Salta
    addi  x30, x30, 32         # ERRO BGEU
.L_pass_bgeu:

    # ==========================================================================
    # SEÇÃO 5: SALTOS INCONDICIONAIS (JAL, JALR)
    # ==========================================================================
    # Teste 5.1: JAL
    jal   x25, .L_target_jal   # Salva retorno em x25 e pula
    addi  x30, x30, 64         # ERRO JAL (não deveria executar)
.L_target_jal:

    # Teste 5.2: JALR
    # Calcula endereço alvo via AUIPC/ADDI e pula
    auipc x26, 0
    addi  x26, x26, 16         # Aponta para .L_target_jalr
    jalr  x27, 0(x26)          # Pula para .L_target_jalr salvando retorno em x27
    addi  x30, x30, 128        # ERRO JALR (não deveria executar)
.L_target_jalr:

    # ==========================================================================
    # SEÇÃO 6: ACESSO À MEMÓRIA BÁSICA (SW, LW)
    # ==========================================================================
    addi  x28, zero, 1155      # Valor de teste 1155
    sw    x28, 0(zero)         # Escreve 1155 no endereço 0x0 da DMEM
    lw    x29, 0(zero)         # Lê de volta para x29
    bne   x28, x29, .L_mem_err # Se x28 != x29, registra erro
    beq   zero, zero, .L_mem_ok
.L_mem_err:
    addi  x30, x30, 256        # ERRO MEMÓRIA
.L_mem_ok:

    # ==========================================================================
    # SEÇÃO 7: CONCLUSÃO E ASSINATURA FINAL
    # ==========================================================================
    # Se x30 == 0 (zero erros), grava a assinatura da equipe 1155 em x31!
    bne   x30, zero, .L_halt
    lui   x31, 1               # x31 = 0x00001000
    addi  x31, x31, 0x155      # x31 = 0x00001155 (Assinatura Equipe 1155_do_Ceará!)

.L_halt:
    jal   zero, .L_halt        # Loop infinito (Halt)
