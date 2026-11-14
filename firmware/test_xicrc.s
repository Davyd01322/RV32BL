# ==============================================================================
# ChampionCHIP eXperience - Equipe 1155_do_Ceará
# Processador RVBL-2 (RV32BL2) - Multi-Ciclo
# Firmware de Validação: test_xicrc.s
#
# Validação do Acelerador de Hardware CRC-16 (Extensão Xicrc):
#   1. crcb rd, rs1, rs2 (processa 1 byte  de rs1 com semente rs2)
#   2. crch rd, rs1, rs2 (processa 2 bytes de rs1 com semente rs2)
#   3. crcw rd, rs1, rs2 (processa 4 bytes de rs1 com semente rs2)
#
# Polinômio CRC-16-CCITT: 0x1021 (x^16 + x^12 + x^5 + 1)
#
# Registradores de monitoramento:
#   x30: Contador de erros (0 = 100% dos testes passaram)
#   x31: Assinatura de conclusão (0x00001155 se x30 == 0)
# ==============================================================================

.include "xicrc_macros.inc"

    .section .text.init
    .globl _start

_start:
    addi  x30, zero, 0          # x30 = contador de falhas
    addi  x31, zero, 0          # x31 = assinatura final

    # ==========================================================================
    # SEÇÃO 1: INSTRUÇÃO CRCB (Processamento de 1 Byte)
    # ==========================================================================

    # Teste 1.1: Byte = '1' (0x31), Semente = 0x0000 -> Esperado: 0x2672
    addi  x1, zero, 0x31
    addi  x2, zero, 0x0000
    crcb  x3, x1, x2
    lui   x4, 2                 # x4 = 0x2000
    addi  x4, x4, 0x672         # x4 = 0x2672
    beq   x3, x4, .L_crcb_1_ok
    addi  x30, x30, 1
.L_crcb_1_ok:

    # Teste 1.2: Byte = 'A' (0x41), Semente = 0xFFFF -> Esperado: 0xB915
    addi  x1, zero, 0x41
    addi  x2, zero, -1          # 0xFFFFFFFF (bits [15:0] = 0xFFFF)
    crcb  x3, x1, x2
    lui   x4, 0xC               # 0xC000
    addi  x4, x4, -1771         # 0xC000 - 1771 = 0xB915
    beq   x3, x4, .L_crcb_2_ok
    addi  x30, x30, 2
.L_crcb_2_ok:

    # ==========================================================================
    # SEÇÃO 2: INSTRUÇÃO CRCH (Processamento de 2 Bytes)
    # ==========================================================================

    # Teste 2.1: Halfword = 0x1234, Semente = 0x0000 -> Esperado: 0x13C6
    lui   x1, 1
    addi  x1, x1, 0x234         # x1 = 0x1234
    addi  x2, zero, 0
    crch  x3, x1, x2
    lui   x4, 1                 # 0x1000
    addi  x4, x4, 0x3C6         # 0x1000 + 0x3C6 = 0x13C6
    beq   x3, x4, .L_crch_1_ok
    addi  x30, x30, 3
.L_crch_1_ok:

    # ==========================================================================
    # SEÇÃO 3: INSTRUÇÃO CRCW (Processamento de 4 Bytes)
    # ==========================================================================

    # Teste 3.1: Word = 0x34333231 ("1234"), Semente = 0x0000 -> Esperado: 0x3F68
    lui   x1, 0x34333
    addi  x1, x1, 0x231         # x1 = 0x34333231
    addi  x2, zero, 0
    crcw  x3, x1, x2
    lui   x4, 4                 # 0x4000
    addi  x4, x4, -152          # 0x4000 - 152 = 0x3F68
    beq   x3, x4, .L_crcw_1_ok
    addi  x30, x30, 4
.L_crcw_1_ok:

    # Teste 3.2: Word = 0xA5A5A5A5, Semente = 0x1155 -> Esperado: 0xDFB6
    lui   x1, 0xA5A5A
    addi  x1, x1, 0x5A5         # x1 = 0xA5A5A5A5
    lui   x2, 1
    addi  x2, x2, 0x155         # x2 = 0x1155
    crcw  x3, x1, x2
    lui   x4, 0xE
    addi  x4, x4, -74           # 0xE000 - 74 = 0xDFB6
    beq   x3, x4, .L_crcw_2_ok
    addi  x30, x30, 5
.L_crcw_2_ok:

    # ==========================================================================
    # SEÇÃO 4: CONSISTÊNCIA MULTI-PASSO (4x CRCB == 2x CRCH == 1x CRCW)
    # ==========================================================================
    # Testamos a string "1155" (0x35353131 em Little-Endian)
    # Resultado teórico esperado: 0x345E

    # Método A: 4 passos com CRCB
    addi  x5, zero, 0           # CRC acumulado = 0
    addi  x6, zero, 0x31        # '1'
    crcb  x5, x6, x5            # byte 0
    crcb  x5, x6, x5            # byte 1
    addi  x6, zero, 0x35        # '5'
    crcb  x5, x6, x5            # byte 2
    crcb  x5, x6, x5            # byte 3 (x5 agora tem o CRC total via 4x CRCB)

    # Método B: 2 passos com CRCH
    addi  x7, zero, 0           # CRC acumulado = 0
    lui   x8, 3
    addi  x8, x8, 0x131         # x8 = 0x3131 ("11")
    crch  x7, x8, x7            # halfword 0
    lui   x8, 3
    addi  x8, x8, 0x535         # x8 = 0x3535 ("55")
    crch  x7, x8, x7            # halfword 1 (x7 agora tem o CRC total via 2x CRCH)

    # Método C: 1 passo com CRCW
    lui   x9, 0x31313
    addi  x9, x9, 0x535         # x9 = 0x31313535 ("1155" Big-Endian stream)
    crcw  x10, x9, zero         # x10 tem o CRC total via 1x CRCW

    # Verificação de equivalência: x5 == x7 == x10 == 0x345E
    lui   x11, 3
    addi  x11, x11, 0x45E       # x11 = 0x345E

    bne   x5, x11, .L_equiv_fail
    bne   x7, x11, .L_equiv_fail
    bne   x10, x11, .L_equiv_fail
    beq   zero, zero, .L_equiv_ok

.L_equiv_fail:
    addi  x30, x30, 6
.L_equiv_ok:

    # ==========================================================================
    # SEÇÃO 5: CONCLUSÃO E ASSINATURA FINAL
    # ==========================================================================
    bne   x30, zero, .L_halt
    lui   x31, 1               # x31 = 0x00001000
    addi  x31, x31, 0x155      # x31 = 0x00001155 (Equipe 1155_do_Ceará!)

.L_halt:
    jal   zero, .L_halt        # Fim da execução
