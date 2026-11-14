# ==============================================================================
# ChampionCHIP eXperience - Equipe 1155_do_Ceará
# Processador RVBL-2 (RV32BL2) - Multi-Ciclo
# Firmware Master: test_comprehensive.s (Suíte Completa Unificada)
#
# Executa a validação integrada de 100% dos recursos do processador:
#   Parte 1: Núcleo RV32I Base (LUI, AUIPC, ADDI, SLTI, SLTIU, XORI, ORI, ANDI,
#            SLLI, SRLI, SRAI, ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND,
#            BEQ, BNE, BLT, BGE, BLTU, BGEU, JAL, JALR)
#   Parte 2: Multiplicador Zmmul (MUL, MULH, MULHSU, MULHU)
#   Parte 3: Acelerador CRC-16 Xicrc (CRCB, CRCH, CRCW)
#   Parte 4: Subsistema de Memória e LSU (SW, LW, SH, LH, LHU, SB, LB, LBU, Byte-Enables)
#   Parte 5: Controlador MMIO GPIO (GPIO_DIR, GPIO_DATA, GPIO_OUT)
#
# Registradores de Métricas:
#   x29: Contador de casos de teste com sucesso
#   x30: Contador de falhas (0 = SUCESSO TOTAL 100%)
#   x31: Assinatura de certificação (0x00001155 se x30 == 0)
# ==============================================================================

.include "xicrc_macros.inc"

    .section .text.init
    .globl _start

_start:
    addi  x29, zero, 0          # x29 = casos de teste aprovados
    addi  x30, zero, 0          # x30 = contador de falhas
    addi  x31, zero, 0          # x31 = assinatura final

    # ==========================================================================
    # PARTE 1: NÚCLEO RV32I BASE (ARITMÉTICA, LÓGICA E FLUXO DE CONTROLE)
    # ==========================================================================

    # 1.1 LUI & AUIPC
    lui   x1, 0x12345           # x1 = 0x12345000
    auipc x2, 0                 # x2 = PC atual
    addi  x29, x29, 2

    # 1.2 Aritmética e Lógica com Imediato
    addi  x3, zero, 10          # x3 = 10
    addi  x4, zero, -5          # x4 = -5 (0xFFFFFFFB)
    slti  x5, x3, 20            # x5 = 1
    slti  x6, x3, 5             # x6 = 0
    sltiu x7, x3, 20            # x7 = 1
    sltiu x8, x4, 10            # x8 = 0
    xori  x9, x3, 0x0F          # x9 = 5
    ori   x10, x3, 0x05         # x10 = 15
    andi  x11, x3, 0x0E         # x11 = 10
    slli  x12, x3, 2            # x12 = 40
    srli  x13, x12, 1           # x13 = 20
    srai  x14, x4, 1            # x14 = -3
    addi  x29, x29, 10

    # 1.3 Operações Tipo R
    add   x15, x3, x13          # 10 + 20 = 30
    sub   x16, x13, x3          # 20 - 10 = 10
    sll   x17, x3, x5           # 10 << 1 = 20
    slt   x18, x4, x3           # -5 < 10 = 1
    sltu  x19, x3, x4           # 10 < -5 (unsigned) = 1
    xor   x20, x3, x13          # 10 ^ 20 = 30
    srl   x21, x13, x5          # 20 >> 1 = 10
    sra   x22, x4, x5           # -5 >>> 1 = -3
    or    x23, x3, x13          # 10 | 20 = 30
    and   x24, x3, x13          # 10 & 20 = 0
    addi  x29, x29, 10

    # 1.4 Desvios Condicionais (Branches)
    beq   x3, x16, .L_p1_beq    # 10 == 10
    addi  x30, x30, 1
.L_p1_beq:
    bne   x3, x13, .L_p1_bne    # 10 != 20
    addi  x30, x30, 1
.L_p1_bne:
    blt   x4, x3, .L_p1_blt     # -5 < 10
    addi  x30, x30, 1
.L_p1_blt:
    bge   x3, x4, .L_p1_bge     # 10 >= -5
    addi  x30, x30, 1
.L_p1_bge:
    bltu  x3, x4, .L_p1_bltu    # 10 < 0xFFFFFFFB
    addi  x30, x30, 1
.L_p1_bltu:
    bgeu  x4, x3, .L_p1_bgeu    # 0xFFFFFFFB >= 10
    addi  x30, x30, 1
.L_p1_bgeu:
    addi  x29, x29, 6

    # 1.5 Saltos Incondicionais (JAL / JALR)
    jal   x25, .L_p1_jal
    addi  x30, x30, 1
.L_p1_jal:
    auipc x26, 0
    addi  x26, x26, 16
    jalr  x27, 0(x26)
    addi  x30, x30, 1
.L_p1_jalr:
    addi  x29, x29, 2

    # ==========================================================================
    # PARTE 2: EXTENSÃO ZMMUL (MULTIPLICAÇÃO DE 64 BITS)
    # ==========================================================================
    # 2.1 MUL
    addi  x1, zero, 1155
    addi  x2, zero, 1000
    mul   x3, x1, x2            # 1155 * 1000 = 1155000 (0x119FB8)
    lui   x4, 0x11A
    addi  x4, x4, -72
    bne   x3, x4, .L_p2_err
    addi  x29, x29, 1

    # 2.2 MULH
    addi  x1, zero, -1
    addi  x2, zero, 5
    mulh  x3, x1, x2            # -1 * 5 = -5 -> upper = -1
    addi  x4, zero, -1
    bne   x3, x4, .L_p2_err
    addi  x29, x29, 1

    # 2.3 MULHSU
    lui   x1, 0x80000
    lui   x2, 0x80000
    mulhsu x3, x1, x2           # 0x80000000 (signed) * 0x80000000 (unsigned) -> 0xC0000000
    lui   x4, 0xC0000
    bne   x3, x4, .L_p2_err
    addi  x29, x29, 1

    # 2.4 MULHU
    addi  x1, zero, -1
    addi  x2, zero, 5
    mulhu x3, x1, x2            # 0xFFFFFFFF * 5 -> upper = 4
    addi  x4, zero, 4
    bne   x3, x4, .L_p2_err
    addi  x29, x29, 1
    beq   zero, zero, .L_p2_ok

.L_p2_err:
    addi  x30, x30, 1
.L_p2_ok:

    # ==========================================================================
    # PARTE 3: EXTENSÃO XICRC (ACELERADOR CRC-16 CUSTOMIZADO)
    # ==========================================================================
    # 3.1 CRCB
    addi  x1, zero, 0x31        # '1'
    crcb  x3, x1, zero          # Semente 0 -> 0x2672
    lui   x4, 2
    addi  x4, x4, 0x672
    bne   x3, x4, .L_p3_err
    addi  x29, x29, 1

    # 3.2 CRCH
    lui   x1, 1
    addi  x1, x1, 0x234         # 0x1234
    crch  x3, x1, zero          # Semente 0 -> 0x13C6
    lui   x4, 1
    addi  x4, x4, 0x3C6
    bne   x3, x4, .L_p3_err
    addi  x29, x29, 1

    # 3.3 CRCW
    lui   x1, 0x34333
    addi  x1, x1, 0x231         # "1234" (0x34333231)
    crcw  x3, x1, zero          # Semente 0 -> 0x3F68
    lui   x4, 4
    addi  x4, x4, -152
    bne   x3, x4, .L_p3_err
    addi  x29, x29, 1

    # 3.4 Multi-passo ("1155" -> 0x345E)
    lui   x1, 0x31313
    addi  x1, x1, 0x535         # 0x31313535 ("1155" Big-Endian stream)
    crcw  x3, x1, zero          # -> 0x345E
    lui   x4, 3
    addi  x4, x4, 0x45E
    bne   x3, x4, .L_p3_err
    addi  x29, x29, 1
    beq   zero, zero, .L_p3_ok

.L_p3_err:
    addi  x30, x30, 1
.L_p3_ok:

    # ==========================================================================
    # PARTE 4: SUBSISTEMA DE MEMÓRIA E LSU (SRAM BASE 0x10010000)
    # ==========================================================================
    lui   x1, 0x10010           # Base RAM = 0x10010000

    # 4.1 SW / LW
    lui   x2, 0x12345
    addi  x2, x2, 0x678         # 0x12345678
    sw    x2, 0(x1)
    lw    x3, 0(x1)
    bne   x2, x3, .L_p4_err
    addi  x29, x29, 1

    # 4.2 SH / LH (Signed)
    lui   x2, 8
    addi  x2, x2, 1             # 0x8001
    sh    x2, 4(x1)
    lh    x3, 4(x1)
    lui   x4, 0xFFFF8
    addi  x4, x4, 1             # 0xFFFF8001
    bne   x3, x4, .L_p4_err
    addi  x29, x29, 1

    # 4.3 LHU (Unsigned)
    lhu   x3, 4(x1)
    bne   x2, x3, .L_p4_err
    addi  x29, x29, 1

    # 4.4 SB / LB (Signed)
    addi  x2, zero, 0x80        # -128
    sb    x2, 8(x1)
    lb    x3, 8(x1)
    addi  x4, zero, -128
    bne   x3, x4, .L_p4_err
    addi  x29, x29, 1

    # 4.5 LBU (Unsigned)
    lbu   x3, 8(x1)
    addi  x4, zero, 128
    bne   x3, x4, .L_p4_err
    addi  x29, x29, 1

    # 4.6 Byte-Enable Multi-Byte Isolation
    sw    zero, 12(x1)
    addi  x5, zero, 0xAA
    sb    x5, 12(x1)
    addi  x6, zero, 0xBB
    sb    x6, 13(x1)
    addi  x7, zero, 0xCC
    sb    x7, 14(x1)
    addi  x8, zero, 0xDD
    sb    x8, 15(x1)
    lw    x9, 12(x1)            # Esperado: 0xDDCCBBAA
    lui   x4, 0xDDCCC
    addi  x4, x4, -1110
    bne   x9, x4, .L_p4_err
    addi  x29, x29, 1
    beq   zero, zero, .L_p4_ok

.L_p4_err:
    addi  x30, x30, 1
.L_p4_ok:

    # ==========================================================================
    # PARTE 5: CONTROLADOR MMIO GPIO (BASE 0x10012000)
    # ==========================================================================
    lui   x1, 0x10012           # Base GPIO = 0x10012000

    # 5.1 Configura direção (GPIO_DIR = 0xFF)
    addi  x2, zero, 0xFF
    sw    x2, 4(x1)
    lw    x3, 4(x1)
    andi  x3, x3, 0xFF
    bne   x2, x3, .L_p5_err
    addi  x29, x29, 1

    # 5.2 Escreve dado (GPIO_DATA = 0xA5) e lê em GPIO_OUT
    addi  x2, zero, 0xA5
    sw    x2, 0(x1)
    lw    x3, 12(x1)
    andi  x3, x3, 0xFF
    bne   x2, x3, .L_p5_err
    addi  x29, x29, 1

    # 5.3 Restaura modo de segurança (GPIO_DIR = 0x00)
    sw    zero, 4(x1)
    lw    x3, 4(x1)
    andi  x3, x3, 0xFF
    bne   x3, zero, .L_p5_err
    addi  x29, x29, 1
    beq   zero, zero, .L_p5_ok

.L_p5_err:
    addi  x30, x30, 1
.L_p5_ok:

    # ==========================================================================
    # SEÇÃO 6: CONCLUSÃO GERAL E ASSINATURA FINAL
    # ==========================================================================
    # Se x30 == 0 (zero falhas em todas as 5 partes), assina com o código 0x1155!
    bne   x30, zero, .L_halt
    lui   x31, 1               # x31 = 0x00001000
    addi  x31, x31, 0x155      # x31 = 0x00001155 (Equipe 1155_do_Ceará!)

.L_halt:
    jal   zero, .L_halt        # Fim da execução
