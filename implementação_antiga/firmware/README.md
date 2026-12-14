# Suíte Completa de Firmwares de Validação RISC-V (RV32BL-2)

**Competição:** ChampionCHIP eXperience - Fase 2  
**Equipe:** 1155_do_Ceará  
**Arquitetura:** RV32BL-2 (RISC-V RV32I Multi-Ciclo + Extensão Zmmul + Extensão Xicrc)  
**Peso na Avaliação:** 50 pontos (Execução de firmware e verificação funcional)  

---

## 1. Visão Geral da Suíte de Firmwares

Esta pasta contém o conjunto oficial de programas em Assembly RISC-V desenvolvidos e otimizados para certificar 100% dos recursos do processador RV32BL-2. 

Cada firmware é autônomo, auto-verificável (*self-checking*), e utiliza uma convenção padronizada de registradores para monitoramento em tempo real nos bancos de teste e no visualizador de formas de onda (GTKWave).

### Convenção de Registradores de Métricas
| Registrador | Nome ABI | Função | Critério de Sucesso |
| :---: | :---: | :--- | :--- |
| **`x29`** | `t4` | Contador de testes individuais aprovados com sucesso. | Valor incrementa a cada asserção válida. |
| **`x30`** | `t5` | Contador de erros e falhas detectadas. | Deve ser exatamente **`0`** ao final da execução. |
| **`x31`** | `t6` | Assinatura oficial da equipe gravada no término do teste. | Recebe **`0x00001155`** se e somente se `x30 == 0`. |

Ao final de cada programa, o fluxo entra em um laço infinito (`jal zero, .L_halt`), mantendo o estado final de `x30` e `x31` estável para validação.

---

## 2. Programas da Suíte de Testes

| # | Arquivo Fonte | Instruções | Tamanho | Descrição e Escopo de Teste |
|---|---|:---:|:---:|---|
| 1 | **`test_basic.s`** | 54 | 216 B | **Núcleo RV32I Base:** LUI, AUIPC, imediatos (ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI), registradores (ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND), desvios condicionais (BEQ, BNE, BLT, BGE, BLTU, BGEU) e saltos (JAL, JALR). |
| 2 | **`test_zmmul.s`** | 85 | 340 B | **Extensão Aceleradora Zmmul (Multiplicação 64-bit):** Validação das 4 instruções (`mul`, `mulh`, `mulhsu`, `mulhu`) com números positivos, negativos, zero e casos extremos de overflow de 64 bits ($2^{31}-1 \times 2^{31}-1$, $-1 \times -1$, etc.). |
| 3 | **`test_xicrc.s`** | 69 | 276 B | **Extensão Aceleradora Xicrc (CRC-16 Customizado):** Validação das 3 instruções customizadas (`crcb`, `crch`, `crcw`) com polinômio 0x1021 (CCITT) e teste de equivalência multi-passo (4x `crcb` == 2x `crch` == 1x `crcw` = `0x345E` para a string `"1155"`). |
| 4 | **`test_load_store.s`** | 62 | 248 B | **Subsistema de Memória e LSU:** Acessos granulares de 32 bits (`sw`/`lw`), 16 bits (`sh`/`lh`/`lhu`) e 8 bits (`sb`/`lb`/`lbu`) com extensões de sinal/zeros, além de teste de isolamento de *Byte-Enables* (escrita de 4 bytes adjacentes preservando a integridade da palavra). |
| 5 | **`test_gpio.s`** | 36 | 144 B | **Controlador MMIO GPIO:** Leitura e escrita nos registradores `GPIO_DIR` (`0x10012004`), `GPIO_DATA` (`0x10012000`) e `GPIO_OUT` (`0x1001200C`), validando controle de direção e integridade dos buffers. |
| 6 | **`test_comprehensive.s`** | 174 | 696 B | **Benchmark Master Unificado:** Integra todos os testes anteriores em um único programa contínuo de alta densidade, executando 100% dos recursos do silício e registrando o total de asserções em `x29`. |

---

## 3. Como Compilar a Suíte

O pipeline de compilação utiliza o script automatizado [`compile_firmware.py`](file:///home/assis/Projetos/ChampionChip/RV32BL2/firmware/compile_firmware.py) integrado com o GNU Toolchain oficial para RISC-V (`riscv32-unknown-elf-gcc`).

### Compilar Todos os Firmwares de Uma Vez:
```bash
cd /home/assis/Projetos/ChampionChip/RV32BL2/firmware
./build.sh
```

### Compilar um Firmware Específico:
```bash
./build.sh test_zmmul.s
./build.sh test_xicrc.s
./build.sh test_comprehensive.s
```

---

## 4. Artefatos Gerados por Cada Programa

Para cada arquivo fonte `.s`, o pipeline gera automaticamente 5 saídas:
1. **`.elf`**: Executável RISC-V linkado na base de ROM `0x00400000` conforme [`linker.ld`](file:///home/assis/Projetos/ChampionChip/RV32BL2/firmware/linker.ld).
2. **`.bin`**: Binário bruto (*flat binary*) sem cabeçalhos ELF.
3. **`.hex`**: Arquivo em formato hexadecimal compatível com `$readmemh` em Verilog.
4. **`.dump`**: Disassembly completo instrução por instrução com opcodes e endereços para depuração.
5. **`_imem.v`**: Trecho de código Verilog com array `imem_rom[i] = 32'h...` pronto para inicialização estática da memória ROM do processador.

---

## 5. Instruções Customizadas de CRC-16 (Extensão Xicrc)

Para suportar as instruções do acelerador de hardware no montador GNU (`as`), o arquivo [`xicrc_macros.inc`](file:///home/assis/Projetos/ChampionChip/RV32BL2/firmware/xicrc_macros.inc) fornece as macros tipo R correspondentes:

```assembly
.include "xicrc_macros.inc"

# Exemplos de uso:
crcb rd, rs1, rs2    # Processa 1 byte  (rs1[7:0]) com semente em rs2
crch rd, rs1, rs2    # Processa 2 bytes (rs1[15:0]) com semente em rs2
crcw rd, rs1, rs2    # Processa 4 bytes (rs1[31:0]) com semente em rs2
```
