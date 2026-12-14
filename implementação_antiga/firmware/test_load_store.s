# ==============================================================================
# ChampionCHIP eXperience - Equipe 1155_do_Ceará
# Processador RVBL-2 (RV32BL2) - Multi-Ciclo
# Firmware de Validação: test_load_store.s
#
# Validação do Subsistema de Memória e LSU:
# 1. Operações em Palavra (Word - 32 bits): SW, LW
# 2. Operações em Meia-Palavra (Halfword - 16 bits): SH, LH, LHU
# 3. Operações em Byte (8 bits): SB, LB, LBU
# 4. Teste de Integridade de Byte-Enable (gravação seletiva de bytes adjacentes)
#
# Endereço base da SRAM de dados: 0x10010000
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

    # Ponteiro base da SRAM de dados: 0x10010000
    lui   x1, 0x10010           # x1 = 0x10010000

    # ==========================================================================
    # SEÇÃO 1: WORD OPERATIONS (SW / LW - 32 bits)
    # ==========================================================================

    # Teste 1.1: Grava 0x12345678 e lê de volta no offset 0x0
    lui   x2, 0x12345
    addi  x2, x2, 0x678         # x2 = 0x12345678
    sw    x2, 0(x1)
    lw    x3, 0(x1)
    beq   x2, x3, .L_word_1_ok
    addi  x30, x30, 1
.L_word_1_ok:

    # Teste 1.2: Grava 0xA5A5A5A5 e lê de volta no offset 0x4
    lui   x4, 0xA5A5A
    addi  x4, x4, 0x5A5         # x4 = 0xA5A5A5A5
    sw    x4, 4(x1)
    lw    x5, 4(x1)
    beq   x4, x5, .L_word_2_ok
    addi  x30, x30, 2
.L_word_2_ok:

    # ==========================================================================
    # SEÇÃO 2: HALFWORD OPERATIONS (SH / LH / LHU - 16 bits)
    # ==========================================================================

    # Teste 2.1: Meia-palavra negativa 0x8001 (-32767) no offset 0x8
    lui   x6, 8                 # 0x8000
    addi  x6, x6, 1             # 0x8001
    sh    x6, 8(x1)

    # Leitura com extensão de sinal: LH -> esperado 0xFFFF8001
    lh    x7, 8(x1)
    lui   x8, 0xFFFF8
    addi  x8, x8, 1             # x8 = 0xFFFF8001
    beq   x7, x8, .L_lh_ok
    addi  x30, x30, 3
.L_lh_ok:

    # Leitura sem sinal (zero-extension): LHU -> esperado 0x00008001
    lhu   x9, 8(x1)
    beq   x6, x9, .L_lhu_ok
    addi  x30, x30, 4
.L_lhu_ok:

    # Teste 2.2: Meia-palavra positiva 0x7FFF no offset 0xA (offset 2 da palavra)
    lui   x10, 8
    addi  x10, x10, -1          # x10 = 0x7FFF
    sh    x10, 10(x1)

    lh    x11, 10(x1)
    beq   x10, x11, .L_sh_ok
    addi  x30, x30, 5
.L_sh_ok:

    # ==========================================================================
    # SEÇÃO 3: BYTE OPERATIONS (SB / LB / LBU - 8 bits)
    # ==========================================================================

    # Teste 3.1: Byte negativo 0x80 (-128) no offset 0x10
    addi  x12, zero, 0x80       # x12 = 0x80 (128)
    sb    x12, 16(x1)

    # Leitura com sinal: LB -> esperado 0xFFFFFF80 (-128)
    lb    x13, 16(x1)
    addi  x14, zero, -128
    beq   x13, x14, .L_lb_ok
    addi  x30, x30, 6
.L_lb_ok:

    # Leitura sem sinal: LBU -> esperado 0x00000080 (+128)
    lbu   x15, 16(x1)
    addi  x16, zero, 128
    beq   x15, x16, .L_lbu_ok
    addi  x30, x30, 7
.L_lbu_ok:

    # ==========================================================================
    # SEÇÃO 4: TESTE DE INTEGRIDADE DE BYTE-ENABLES (SRAM Multi-Byte)
    # ==========================================================================
    # Limpa a palavra no offset 0x20 com zeros
    sw    zero, 32(x1)

    # Grava 4 bytes independentes em posições consecutivas (0, 1, 2, 3)
    addi  x17, zero, 0xAA
    sb    x17, 32(x1)           # Byte 0 = 0xAA

    addi  x18, zero, 0xBB
    sb    x18, 33(x1)           # Byte 1 = 0xBB

    addi  x19, zero, 0xCC
    sb    x19, 34(x1)           # Byte 2 = 0xCC

    addi  x20, zero, 0xDD
    sb    x20, 35(x1)           # Byte 3 = 0xDD

    # Leitura da palavra inteira de 32 bits via LW:
    # Em Little-Endian: Byte3=0xDD, Byte2=0xCC, Byte1=0xBB, Byte0=0xAA
    # Valor esperado: 0xDDCCBBAA
    lw    x21, 32(x1)
    lui   x22, 0xDDCCB
    addi  x22, x22, -1110       # 0xDDCCB000 - 1110 = 0xDDCCBBAA?
    # Calculando exato: 0xDDCCBBAA = 0xDDCCC000 - 0x456 (1110)
    lui   x22, 0xDDCCC
    addi  x22, x22, -1110       # 0xDDCCC000 - 1110 = 0xDDCCBBAA
    beq   x21, x22, .L_be_ok
    addi  x30, x30, 8
.L_be_ok:

    # ==========================================================================
    # SEÇÃO 5: CONCLUSÃO E ASSINATURA FINAL
    # ==========================================================================
    bne   x30, zero, .L_halt
    lui   x31, 1               # x31 = 0x00001000
    addi  x31, x31, 0x155      # x31 = 0x00001155 (Equipe 1155_do_Ceará!)

.L_halt:
    jal   zero, .L_halt        # Fim da execução
