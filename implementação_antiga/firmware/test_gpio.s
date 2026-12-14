# ==============================================================================
# ChampionCHIP eXperience - Equipe 1155_do_Ceará
# Processador RVBL-2 (RV32BL2) - Multi-Ciclo
# Firmware de Validação: test_gpio.s
#
# Validação do Controlador MMIO de Pinos de Entrada e Saída (GPIO):
#   Base: 0x10012000
#   Offsets:
#     - 0x0 (GPIO_DATA): Escrita atualiza gpio_out_reg; leitura amostra pinos
#     - 0x4 (GPIO_DIR) : Direção (1 = saída, 0 = entrada)
#     - 0x8 (GPIO_IN)  : Leitura direta do barramento de entrada física
#     - 0xC (GPIO_OUT) : Leitura/escrita direta do buffer de saída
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

    # Ponteiro base para o controlador MMIO GPIO: 0x10012000
    lui   x1, 0x10012           # x1 = 0x10012000

    # ==========================================================================
    # SEÇÃO 1: CONFIGURAÇÃO DE DIREÇÃO (GPIO_DIR - offset 0x4)
    # ==========================================================================

    # Teste 1.1: Configura todos os 8 pinos como saída (0xFF)
    addi  x2, zero, 0xFF
    sw    x2, 4(x1)             # Escreve 0xFF em GPIO_DIR
    lw    x3, 4(x1)             # Lê de volta
    andi  x3, x3, 0xFF          # Máscara de 8 bits
    beq   x2, x3, .L_dir_1_ok
    addi  x30, x30, 1
.L_dir_1_ok:

    # ==========================================================================
    # SEÇÃO 2: ESCRITA E LEITURA DE DADOS DE SAÍDA (GPIO_DATA - offset 0x0)
    # ==========================================================================

    # Teste 2.1: Escreve padrão 0xA5 (10100101) em GPIO_DATA
    addi  x4, zero, 0xA5
    sw    x4, 0(x1)             # Escreve em GPIO_DATA
    lw    x5, 12(x1)            # Lê diretamente do registrador de saída (GPIO_OUT - offset 0xC)
    andi  x5, x5, 0xFF
    beq   x4, x5, .L_data_1_ok
    addi  x30, x30, 2
.L_data_1_ok:

    # Teste 2.2: Escreve padrão 0x5A (01011010) em GPIO_OUT (offset 0xC)
    addi  x6, zero, 0x5A
    sw    x6, 12(x1)            # Escreve diretamente em GPIO_OUT
    lw    x7, 12(x1)            # Lê de volta
    andi  x7, x7, 0xFF
    beq   x6, x7, .L_data_2_ok
    addi  x30, x30, 3
.L_data_2_ok:

    # ==========================================================================
    # SEÇÃO 3: MÁSCARA PARCIAL DE DIREÇÃO (4 Saídas, 4 Entradas)
    # ==========================================================================

    # Teste 3.1: Configura pinos [3:0] como saída e [7:4] como entrada (0x0F)
    addi  x8, zero, 0x0F
    sw    x8, 4(x1)             # GPIO_DIR = 0x0F
    lw    x9, 4(x1)
    andi  x9, x9, 0xFF
    beq   x8, x9, .L_dir_2_ok
    addi  x30, x30, 4
.L_dir_2_ok:

    # ==========================================================================
    # SEÇÃO 4: RETORNO AO ESTADO DE SEGURANÇA (Todos como entrada: 0x00)
    # ==========================================================================

    # Teste 4.1: GPIO_DIR = 0x00
    sw    zero, 4(x1)
    lw    x10, 4(x1)
    andi  x10, x10, 0xFF
    beq   x10, zero, .L_dir_3_ok
    addi  x30, x30, 5
.L_dir_3_ok:

    # ==========================================================================
    # SEÇÃO 5: CONCLUSÃO E ASSINATURA FINAL
    # ==========================================================================
    bne   x30, zero, .L_halt
    lui   x31, 1               # x31 = 0x00001000
    addi  x31, x31, 0x155      # x31 = 0x00001155 (Equipe 1155_do_Ceará!)

.L_halt:
    jal   zero, .L_halt        # Fim da execução
