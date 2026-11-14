# ==============================================================================
# ChampionCHIP eXperience - Equipe 1155_do_Ceará
# Processador RVBL-2 (RV32BL2) - Multi-Ciclo
# Firmware de Validação: test_zmmul.s
#
# Validação exaustiva da Extensão Zmmul (Multiplicação de 64 bits):
# 1. mul    rd, rs1, rs2 (parte baixa de 32 bits de signed * signed)
# 2. mulh   rd, rs1, rs2 (parte alta de 32 bits de signed * signed)
# 3. mulhsu rd, rs1, rs2 (parte alta de 32 bits de signed * unsigned)
# 4. mulhu  rd, rs1, rs2 (parte alta de 32 bits de unsigned * unsigned)
#
# Registradores de monitoramento:
#   x30: Contador de erros (0 = 100% dos testes passaram)
#   x31: Assinatura de conclusão (0x00001155 se x30 == 0)
# ==============================================================================

    .section .text.init
    .globl _start

_start:
    addi  x30, zero, 0          # x30 = contador de falhas
    addi  x31, zero, 0          # x31 = assinatura final

    # ==========================================================================
    # SEÇÃO 1: INSTRUÇÃO MUL (Lower 32-bits)
    # ==========================================================================

    # Teste 1.1: 10 * 20 = 200 (0xC8)
    addi  x1, zero, 10
    addi  x2, zero, 20
    mul   x3, x1, x2
    addi  x4, zero, 200
    beq   x3, x4, .L_mul_1_ok
    addi  x30, x30, 1
.L_mul_1_ok:

    # Teste 1.2: 1155 * 1000 = 1155000 (0x00119FB8)
    addi  x1, zero, 1155
    addi  x2, zero, 1000
    mul   x3, x1, x2
    lui   x4, 0x11A
    addi  x4, x4, -72           # 0x11A000 - 72 = 0x119FB8 (1155000)
    beq   x3, x4, .L_mul_2_ok
    addi  x30, x30, 2
.L_mul_2_ok:

    # Teste 1.3: -1 * 5 = -5 (0xFFFFFFFB)
    addi  x1, zero, -1
    addi  x2, zero, 5
    mul   x3, x1, x2
    addi  x4, zero, -5
    beq   x3, x4, .L_mul_3_ok
    addi  x30, x30, 3
.L_mul_3_ok:

    # Teste 1.4: -1 * -1 = 1
    addi  x1, zero, -1
    addi  x2, zero, -1
    mul   x3, x1, x2
    addi  x4, zero, 1
    beq   x3, x4, .L_mul_4_ok
    addi  x30, x30, 4
.L_mul_4_ok:

    # Teste 1.5: 0x7FFFFFFF * 2 = 0xFFFFFFFE (-2 em signed)
    lui   x1, 0x80000
    addi  x1, x1, -1            # x1 = 0x7FFFFFFF
    addi  x2, zero, 2
    mul   x3, x1, x2
    addi  x4, zero, -2           # 0xFFFFFFFE
    beq   x3, x4, .L_mul_5_ok
    addi  x30, x30, 5
.L_mul_5_ok:

    # ==========================================================================
    # SEÇÃO 2: INSTRUÇÃO MULH (Upper 32-bits Signed * Signed)
    # ==========================================================================

    # Teste 2.1: 10 * 20 = 200 -> Upper 32 bits = 0
    addi  x1, zero, 10
    addi  x2, zero, 20
    mulh  x3, x1, x2
    beq   x3, zero, .L_mulh_1_ok
    addi  x30, x30, 6
.L_mulh_1_ok:

    # Teste 2.2: -1 * 5 = -5 -> Upper 32 bits = -1 (0xFFFFFFFF)
    addi  x1, zero, -1
    addi  x2, zero, 5
    mulh  x3, x1, x2
    addi  x4, zero, -1
    beq   x3, x4, .L_mulh_2_ok
    addi  x30, x30, 7
.L_mulh_2_ok:

    # Teste 2.3: 0x80000000 * 0x80000000 -> Upper 32 bits = 0x40000000
    lui   x1, 0x80000           # x1 = 0x80000000 (-2147483648)
    lui   x2, 0x80000           # x2 = 0x80000000
    mulh  x3, x1, x2
    lui   x4, 0x40000           # x4 = 0x40000000
    beq   x3, x4, .L_mulh_3_ok
    addi  x30, x30, 8
.L_mulh_3_ok:

    # ==========================================================================
    # SEÇÃO 3: INSTRUÇÃO MULHSU (Upper 32-bits Signed * Unsigned)
    # ==========================================================================

    # Teste 3.1: -1 (signed) * 5 (unsigned) -> Upper 32 bits = -1 (0xFFFFFFFF)
    addi  x1, zero, -1
    addi  x2, zero, 5
    mulhsu x3, x1, x2
    addi  x4, zero, -1
    beq   x3, x4, .L_mulhsu_1_ok
    addi  x30, x30, 9
.L_mulhsu_1_ok:

    # Teste 3.2: 0x80000000 (signed) * 0x80000000 (unsigned) -> Upper = 0xC0000000
    lui   x1, 0x80000           # -2147483648
    lui   x2, 0x80000           # +2147483648 unsigned
    mulhsu x3, x1, x2
    lui   x4, 0xC0000           # 0xC0000000
    beq   x3, x4, .L_mulhsu_2_ok
    addi  x30, x30, 10
.L_mulhsu_2_ok:

    # ==========================================================================
    # SEÇÃO 4: INSTRUÇÃO MULHU (Upper 32-bits Unsigned * Unsigned)
    # ==========================================================================

    # Teste 4.1: 0xFFFFFFFF * 5 -> Upper 32 bits = 4
    addi  x1, zero, -1          # 0xFFFFFFFF unsigned
    addi  x2, zero, 5
    mulhu x3, x1, x2
    addi  x4, zero, 4
    beq   x3, x4, .L_mulhu_1_ok
    addi  x30, x30, 11
.L_mulhu_1_ok:

    # Teste 4.2: 0xFFFFFFFF * 0xFFFFFFFF -> Upper 32 bits = 0xFFFFFFFE (-2)
    addi  x1, zero, -1
    addi  x2, zero, -1
    mulhu x3, x1, x2
    addi  x4, zero, -2          # 0xFFFFFFFE
    beq   x3, x4, .L_mulhu_2_ok
    addi  x30, x30, 12
.L_mulhu_2_ok:

    # Teste 4.3: 0x80000000 * 0x80000000 -> Upper 32 bits = 0x40000000
    lui   x1, 0x80000
    lui   x2, 0x80000
    mulhu x3, x1, x2
    lui   x4, 0x40000
    beq   x3, x4, .L_mulhu_3_ok
    addi  x30, x30, 13
.L_mulhu_3_ok:

    # ==========================================================================
    # SEÇÃO 5: CONCLUSÃO E ASSINATURA FINAL
    # ==========================================================================
    bne   x30, zero, .L_halt
    lui   x31, 1               # x31 = 0x00001000
    addi  x31, x31, 0x155      # x31 = 0x00001155 (Equipe 1155_do_Ceará!)

.L_halt:
    jal   zero, .L_halt        # Fim da execução
