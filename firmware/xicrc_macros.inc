# ==============================================================================
# ChampionCHIP eXperience - Equipe 1155_do_Ceará
# Processador RVBL-2 (RV32BL2)
# Macros GNU Assembler para Instruções Customizadas de CRC-16 (Extensão Xicrc)
#
# Formato Tipo R:
#   Opcode: 7'b0110011 (0x33 - OP)
#   Funct7: 7'b1000000 (0x40)
#
# Instruções:
#   1. crcb rd, rs1, rs2 (funct3 = 0x0): Processa 1 byte  de rs1 com semente rs2
#   2. crch rd, rs1, rs2 (funct3 = 0x1): Processa 2 bytes de rs1 com semente rs2
#   3. crcw rd, rs1, rs2 (funct3 = 0x2): Processa 4 bytes de rs1 com semente rs2
#
# Polinômio CRC-16-CCITT: 0x1021 (x^16 + x^12 + x^5 + 1)
# Saída em rd: {16'h0000, crc_result[15:0]}
# ==============================================================================

.macro crcb rd, rs1, rs2
    .insn r 0x33, 0x0, 0x40, \rd, \rs1, \rs2
.endm

.macro crch rd, rs1, rs2
    .insn r 0x33, 0x1, 0x40, \rd, \rs1, \rs2
.endm

.macro crcw rd, rs1, rs2
    .insn r 0x33, 0x2, 0x40, \rd, \rs1, \rs2
.endm
