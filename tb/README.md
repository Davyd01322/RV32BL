# Guia dos Testbenches de Validação — RVBL-2 (ChampionCHIP Fase 5)

Este diretório contém os testbenches Verilog desenvolvidos pela **Equipe 1155_do_Ceará** (*Francisco de Assis Barroso Sousa Filho & Davyd Pinheiro*) para validação funcional completa do processador **RVBL-2** (RISC-V Multi-Ciclo RV32I + Zmmul + Xicrc).

---

## 1. Mapeamento de Testbenches e Firmwares

Cada testbench de sistema é projetado para instanciar o módulo [`top`](file:///home/assis/Projetos/ChampionChip/RV32BL2/rtl/top.v) (`ai45`), carregar o firmware correspondente na memória ROM interna (`imem_rom`) e monitorar os sinais de execução, banco de registradores sombra, contador de falhas e assinatura de conclusão.

| Testbench | Firmware Alvo | Foco de Validação | Instruções | Endereço de Halt | VCD Gerado |
| :--- | :--- | :--- | :---: | :---: | :--- |
| [`tb_test_basic.v`](file:///home/assis/Projetos/ChampionChip/RV32BL2/tb/tb_test_basic.v) | `test_basic.s` | Base RV32I (ALU, Saltos, Branches, I-Type) | 54 inst | `0x004000D4` | `tb_test_basic.vcd` |
| [`tb_test_zmmul.v`](file:///home/assis/Projetos/ChampionChip/RV32BL2/tb/tb_test_zmmul.v) | `test_zmmul.s` | Extensão Zmmul (`mul`, `mulh`, `mulhsu`, `mulhu`) | 85 inst | `0x00400150` | `test_zmmul.vcd` |
| [`tb_test_xicrc.v`](file:///home/assis/Projetos/ChampionChip/RV32BL2/tb/tb_test_xicrc.v) | `test_xicrc.s` | Hardware Xicrc (`crcb`, `crch`, `crcw` pol 0x1021) | 69 inst | `0x00400110` | `test_xicrc.vcd` |
| [`tb_test_load_store.v`](file:///home/assis/Projetos/ChampionChip/RV32BL2/tb/tb_test_load_store.v) | `test_load_store.s` | Subsistema de Memória & Byte-Enables (`sw`/`sh`/`sb`) | 62 inst | `0x004000F4` | `test_load_store.vcd` |
| [`tb_test_gpio.v`](file:///home/assis/Projetos/ChampionChip/RV32BL2/tb/tb_test_gpio.v) | `test_gpio.s` | Controlador MMIO GPIO em `0x10012000` (`pins_io`) | 36 inst | `0x0040008C` | `test_gpio.vcd` |
| [`tb_test_comprehensive.v`](file:///home/assis/Projetos/ChampionChip/RV32BL2/tb/tb_test_comprehensive.v) | `test_comprehensive.s` | Suíte Master Integrada (Todas as 5 seções) | 174 inst | `0x004002B4` | `test_comprehensive.vcd` |

---

## 2. Arquitetura Autônoma dos Testbenches

Para garantir portabilidade total (tanto no ambiente ChipInventor quanto em simuladores locais como Icarus Verilog ou ModelSim), cada testbench utiliza **Carga Estática Embutida**:

A memória ROM interna (`imem_rom`) é pré-inicializada estaticamente instrução a instrução via Verilog procedural (`ai45.blk4870_33.imem_rom[...] = 32'h...;`), tornando cada testbench **100% autossuficiente, determinístico e livre de dependências externas de arquivos `.hex` ou do sistema de arquivos**.

---

## 3. Convenções de Registradores e Diagnóstico

Durante a execução dos firmwares e testbenches, os seguintes registradores são reservados para validação automática:

- **`x29`**: Contador de casos de teste aprovados.
- **`x30`**: Contador de falhas (deve ser estritamente `0x00000000` ao final).
- **`x31`**: Assinatura final da equipe (`0x00001155`), escrita apenas se `x30 == 0`.

Ao final da simulação, o testbench exibe métricas no console (Ciclos de Clock, CPI médio, Total de escritas no banco de registradores) e reporta `[PASS]` ou `[FAIL]`.
