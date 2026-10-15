# Plano Detalhado da Fase 2 - ChampionChip RVBL-2

**Competição:** ChampionCHIP eXperience - Fase 2  
**Equipe:** 1155_do_Ceará  
**Integrantes:**
- Francisco de Assis Barroso Sousa Filho
- Davyd Pinheiro

**Data Limite de Submissão:** 31 de outubro de 2026 (23h59)  
**Tecnologia Alvo:** SkyWater Sky130 (130 nm)  

---

## 📑 Índice

1. [Visão Geral e Contexto](#1-visão-geral-e-contexto)
2. [Ambiente de Desenvolvimento: ChipInventor vs. Local](#2-ambiente-de-desenvolvimento-chipinventor-vs-local)
3. [Arquitetura do Processador RVBL-2](#3-arquitetura-do-processador-rvbl-2)
4. [Tabela de Cobertura da ISA (47 Instruções)](#4-tabela-de-cobertura-da-isa-47-instruções)
5. [Módulos do Datapath e Controle](#5-módulos-do-datapath-e-controle)
6. [Subsistema de Memória e MMIO](#6-subsistema-de-memória-e-mmio)
7. [Fases de Execução do Projeto](#7-fases-de-execução-do-projeto)
8. [Verificação, Testbenches e Firmware](#8-verificação-testbenches-e-firmware)
9. [Implementação Física OpenLane (ChipInventor)](#9-implementação-física-openlane-chipinventor)
10. [Entregáveis e Critérios de Submissão](#10-entregáveis-e-critérios-de-submissão)

---

## 1. Visão Geral e Contexto

O objetivo principal da Fase 2 é projetar, validar e implementar fisicamente o processador **RVBL-2 (RV32BL2)**:
- Núcleo RISC-V de 32 bits em arquitetura **multi-ciclo** (5 estágios).
- Conjunto base **RV32I** completo (aritmética, lógica, shifts, desvios, jumps, load/store e controle de sistema).
- Extensão padrão **Zmmul** para multiplicação de 64 bits em hardware.
- Extensão customizada **Xicrc** para cálculo de CRC-16 (polinômio 0x1021 CCITT).
- Síntese física e implementação física completas com **OpenLane** para a tecnologia Sky130.

### Decisão Arquitetural: Multi-Ciclo

A arquitetura multi-ciclo divide a execução de cada instrução em múltiplos passos discretos de clock compartilhando recursos de hardware (como a ALU e barramentos):
- **Menor Área de Silício:** Minimiza o número de instâncias de operadores lógicos e somadores redundantes.
- **Caminho Crítico Curto:** Estágios desacoplados facilitam o timing closure na frequência alvo (25–50 MHz).
- **FSM Determinística:** Máquina de estados clara e robusta para controlar o datapath sem riscos de hazards de pipeline (estruturais, de dados ou de controle).

---

## 2. Ambiente de Desenvolvimento: ChipInventor vs. Local

Diferentemente de ambientes acadêmicos tradicionais que exigem a instalação manual de múltiplas ferramentas locais (como Icarus Verilog, GTKWave, Docker e imagens pesadas do OpenLane), o fluxo do projeto está estruturado em torno da plataforma em nuvem oficial:

### Plataforma ChipInventor (Nuvem / Web)
Toda a infraestrutura de EDA é fornecida e executada na nuvem pelo **ChipInventor**:
- **Editor Esquemático e RTL:** Criação dos símbolos dos blocos e ligação dos fios do processador.
- **Simulação RTL & Testbenches:** Compilação dos módulos Verilog e testbenches individuais/integrados, além de visualização direta dos diagramas de ondas (waveforms).
- **Síntese Lógica e Backend OpenLane:** Execução de todo o fluxo RTL-to-GDSII (Yosys, OpenROAD, Floorplanning, Placement, Clock Tree Synthesis, Detailed Routing, STA e DRC/LVS).
- **Extração de Artefatos:** Geração dos relatórios de PPA (Power, Performance, Area), netlist gate-level pós-síntese (`rvbl2_gl.v`) e do arquivo de layout físico final (`rvbl2.gds`).

### Ambiente Local (Estação de Trabalho)
No ambiente do desenvolvedor, mantêm-se apenas duas ferramentas essenciais:
1. **Git:** Controle de versões dos códigos Verilog (`rtl/`), testbenches (`tb/`), documentação (`docs/`) e firmwares de validação.
2. **Toolchain RISC-V (`riscv32-unknown-elf-gcc`):** Compilação dos programas de teste em Assembly e C para geração de binários/hexadecimais (`.bin` e `.hex`) usados nas memórias do simulador.

---

## 3. Arquitetura do Processador RVBL-2

```text
┌────────────────────────────────────────────────────────────────────────┐
│                          RVBL-2 Processor                              │
│                      Multi-Cycle Architecture                          │
├────────────────────────────────────────────────────────────────────────┤
│                                                                        │
│   [FETCH]  ───►  [DECODE]  ───►  [EXECUTE]  ───►  [MEMORY]  ───►  [WB] │
│      ▲                                                              │  │
│      └────────────────────────── Feedback ──────────────────────────┘  │
│                                                                        │
│  Unidade de Controle (FSM):                                            │
│  ├─ Estado atual e próximo                                             │
│  └─ Decodificação de sinais para MUXes, ALU, RegFile e Memória         │
│                                                                        │
│  Datapath:                                                             │
│  ├─ ALU 32-bit (10 operações aritméticas e lógicas)                    │
│  ├─ Banco de Registradores (32 x 32-bit, x0 fixo em 0)                 │
│  ├─ Gerador de Imediatos (formatos I, S, B, U, J)                      │
│  ├─ Comparador de Branch dedicado (BEQ, BNE, BLT, BGE, BLTU, BGEU)    │
│  ├─ Load/Store Unit (Byte, Halfword, Word com alinhamento)             │
│  ├─ Multiplicador Zmmul (64-bit: MUL, MULH, MULHSU, MULHU)            │
│  └─ Acelerador CRC Xicrc (CRC-16 polinômio 0x1021)                     │
│                                                                        │
│  Memória:                                                              │
│  ├─ IMEM (ROM de Instruções): 0x00400000                               │
│  └─ DMEM (SRAM de Dados):    0x10010000                               │
└────────────────────────────────────────────────────────────────────────┘
```

### Estágios da Máquina de Estados (FSM)

1. **FETCH (Busca):**
   - Endereço do PC é enviado à IMEM.
   - Instrução lida é armazenada no registrador de instrução (`IR`).
2. **DECODE (Decodificação):**
   - Decodificação de `opcode`, `funct3` e `funct7`.
   - Leitura assíncrona dos operandos `rs1` e `rs2` no Banco de Registradores.
   - Expansão de sinal do imediato conforme o tipo da instrução.
3. **EXECUTE (Execução):**
   - Execução da operação na ALU, Zmmul ou Xicrc.
   - Para instruções de memória (Load/Store), calcula o endereço efetivo (`rs1 + imm`).
   - Para branches, avalia a condição e atualiza o PC se a condição for satisfeita.
4. **MEMORY (Acesso à Memória):**
   - Operações de `LW/LH/LB` lêem dados da DMEM aplicando máscara e extensão de sinal/zero.
   - Operações de `SW/SH/SB` escrevem dados na DMEM utilizando os sinais de `byte_enable`.
5. **WRITEBACK (Escrita no Banco):**
   - O resultado da ALU, do multiplicador, do CRC ou do dado carregado da memória é escrito no registrador `rd`.
   - PC avança para a próxima instrução sequencial (`PC + 4`).

---

## 4. Tabela de Cobertura da ISA

Conforme os critérios do **Guia de Submissão da Fase 2 da ChampionCHIP**, o processador apresenta a seguinte cobertura de instruções:

| Categoria | Instruções Esperadas | Instruções Implementadas | Cobertura (%) | Instruções |
|---|:---:|:---:|:---:|---|
| **Arithmetic and Logic (Register)** | 10 | 10 | 100% | `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND` |
| **Arithmetic and Logic (Immediate)** | 9 | 9 | 100% | `ADDI`, `SLTI`, `SLTIU`, `XORI`, `ORI`, `ANDI`, `SLLI`, `SRLI`, `SRAI` |
| **Load** | 5 | 5 | 100% | `LB`, `LH`, `LW`, `LBU`, `LHU` |
| **Store** | 3 | 3 | 100% | `SB`, `SH`, `SW` |
| **Branch** | 6 | 6 | 100% | `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU` |
| **Jump** | 2 | 2 | 100% | `JAL`, `JALR` |
| **Upper Immediate** | 2 | 2 | 100% | `LUI`, `AUIPC` |
| **Sistema e Sincronização** | 3 | 0 | 0% (0/3) | `ECALL`, `EBREAK`, `FENCE` (Mapeadas como NOP) |
| **Multiplication (Zmmul)** | 4 | 4 | 100% | `MUL`, `MULH`, `MULHSU`, `MULHU` |
| **CRC (Xicrc)** | 3 | 3 | 100% | `CRCB`, `CRCH`, `CRCW` |
| **TOTAL** | **47** | **44** | **93,6%** | **44 de 47 instruções ativas** |

### Justificativa da Decisão de Engenharia (Sistema e Sincronização)

As instruções de sincronização (FENCE) e ambiente (ECALL, EBREAK) foram intencionalmente mapeadas como NOP na Unidade de Controle, com descarte no estágio de DECODE. Devido ao núcleo RVBL-2 ser operado no nível de abstração bare-metal em pipeline multi-ciclo restrito, sem MMU, caches ou sistema operacional, a infraestrutura de tratamento de exceções (CSRs e Traps) exigiria aumento substancial e desnecessário na área do silício (Area Penalty) que violaria o orçamento PPA estabelecido para a tecnologia Sky130 nesta fase do projeto.

### Mapeamento de Opcodes e Codificação

| Instrução | Opcode | Funct3 | Funct7 | Tipo | Operação / Descrição |
|---|:---:|:---:|:---:|:---:|---|
| `ADD` | `0110011` | `000` | `0000000` | R | `rd = rs1 + rs2` |
| `SUB` | `0110011` | `000` | `0100000` | R | `rd = rs1 - rs2` |
| `SLL` | `0110011` | `001` | `0000000` | R | `rd = rs1 << rs2[4:0]` |
| `SLT` | `0110011` | `010` | `0000000` | R | `rd = (rs1 < rs2) ? 1 : 0` (com sinal) |
| `SLTU` | `0110011` | `011` | `0000000` | R | `rd = (rs1 < rs2) ? 1 : 0` (sem sinal) |
| `XOR` | `0110011` | `100` | `0000000` | R | `rd = rs1 ^ rs2` |
| `SRL` | `0110011` | `101` | `0000000` | R | `rd = rs1 >> rs2[4:0]` (lógico) |
| `SRA` | `0110011` | `101` | `0100000` | R | `rd = rs1 >>> rs2[4:0]` (aritmético) |
| `OR` | `0110011` | `110` | `0000000` | R | `rd = rs1 | rs2` |
| `AND` | `0110011` | `111` | `0000000` | R | `rd = rs1 & rs2` |
| `ADDI` | `0010011` | `000` | — | I | `rd = rs1 + imm` |
| `SLTI` | `0010011` | `010` | — | I | `rd = (rs1 < imm) ? 1 : 0` (com sinal) |
| `SLTIU` | `0010011` | `011` | — | I | `rd = (rs1 < imm) ? 1 : 0` (sem sinal) |
| `XORI` | `0010011` | `100` | — | I | `rd = rs1 ^ imm` |
| `ORI` | `0010011` | `110` | — | I | `rd = rs1 | imm` |
| `ANDI` | `0010011` | `111` | — | I | `rd = rs1 & imm` |
| `SLLI` | `0010011` | `001` | `0000000` | I | `rd = rs1 << imm[4:0]` |
| `SRLI` | `0010011` | `101` | `0000000` | I | `rd = rs1 >> imm[4:0]` (lógico) |
| `SRAI` | `0010011` | `101` | `0100000` | I | `rd = rs1 >>> imm[4:0]` (aritmético) |
| `LB` | `0000011` | `000` | — | I | Carrega byte com sinal |
| `LH` | `0000011` | `001` | — | I | Carrega halfword com sinal |
| `LW` | `0000011` | `010` | — | I | Carrega word |
| `LBU` | `0000011` | `100` | — | I | Carrega byte sem sinal |
| `LHU` | `0000011` | `101` | — | I | Carrega halfword sem sinal |
| `SB` | `0100011` | `000` | — | S | Armazena byte |
| `SH` | `0100011` | `001` | — | S | Armazena halfword |
| `SW` | `0100011` | `010` | — | S | Armazena word |
| `BEQ` | `1100011` | `000` | — | B | Salta se `rs1 == rs2` |
| `BNE` | `1100011` | `001` | — | B | Salta se `rs1 != rs2` |
| `BLT` | `1100011` | `100` | — | B | Salta se `rs1 < rs2` (com sinal) |
| `BGE` | `1100011` | `101` | — | B | Salta se `rs1 >= rs2` (com sinal) |
| `BLTU` | `1100011` | `110` | — | B | Salta se `rs1 < rs2` (sem sinal) |
| `BGEU` | `1100011` | `111` | — | B | Salta se `rs1 >= rs2` (sem sinal) |
| `JAL` | `1101111` | — | — | J | `rd = PC + 4; PC += imm` |
| `JALR` | `1100111` | `000` | — | I | `rd = PC + 4; PC = (rs1 + imm) & ~1` |
| `LUI` | `0110111` | — | — | U | `rd = imm << 12` |
| `AUIPC` | `0010111` | — | — | U | `rd = PC + (imm << 12)` |
| `ECALL` | `1110011` | `000` | `0000000` | I | Chamada de sistema de ambiente (Mapeada como NOP) |
| `EBREAK`| `1110011` | `000` | `0000001` | I | Ponto de interrupção / depuração (Mapeada como NOP) |
| `FENCE` | `0001111` | `000` | — | I | Sincronização de memória (Mapeada como NOP) |
| `MUL` | `0110011` | `000` | `0000001` | R | `rd = (rs1 * rs2)[31:0]` |
| `MULH` | `0110011` | `001` | `0000001` | R | `rd = (signed(rs1) * signed(rs2))[63:32]` |
| `MULHSU`| `0110011` | `010` | `0000001` | R | `rd = (signed(rs1) * unsigned(rs2))[63:32]`|
| `MULHU` | `0110011` | `011` | `0000001` | R | `rd = (unsigned(rs1) * unsigned(rs2))[63:32]`|
| `CRCB` | `0110011` | `000` | `1000000` | R | Cálculo de CRC em 8 bits |
| `CRCH` | `0110011` | `001` | `1000000` | R | Cálculo de CRC em 16 bits |
| `CRCW` | `0110011` | `010` | `1000000` | R | Cálculo de CRC em 32 bits |

---

## 5. Módulos do Datapath e Controle

### 5.1 Unidade Lógica e Aritmética (`alu32.v`)
- Operações de 32 bits selecionadas por código de controle.
- Flags de saída: `zero` (resultado igual a zero) e `negative` (bit 31 do resultado).
- Suporte a operações aritméticas (`ADD`, `SUB`), lógicas (`AND`, `OR`, `XOR`), deslocamentos (`SLL`, `SRL`, `SRA`) e comparações (`SLT`, `SLTU`).

### 5.2 Banco de Registradores (`register_file.v`)
- 32 registradores de uso geral (`x0` até `x31`).
- `x0` travado em zero por hardware (`assign rd1 = (ra1 == 0) ? 0 : regs[ra1]`).
- Duas portas de leitura assíncronas (`ra1`, `ra2`).
- Uma porta de escrita síncrona acionada por `we` na borda de subida do `clk`.

### 5.3 Gerador de Imediatos (`immediate_gen.v`)
- Extrai e estende o sinal de imediatos para todos os formatos RISC-V:
  - Formato I (Loads, Aritmética com Imediato, JALR).
  - Formato S (Stores).
  - Formato B (Desvios condicionais com bit 0 zerado).
  - Formato U (LUI, AUIPC com bits 11:0 zerados).
  - Formato J (JAL com bit 0 zerado).

### 5.4 Comparador de Branches (`branch_comparator.v`)
- Bloco combinacional dedicado que avalia os registradores `rs1` e `rs2` em relação ao `funct3`.
- Produz o sinal `branch_taken` de forma direta para o controle do PC.

### 5.5 Unidade Load/Store (`load_store_unit.v`)
- Gerencia o alinhamento de bytes e gera a máscara `byte_enable[3:0]`:
  - `LB` / `LBU`: Lê byte em `addr[1:0]` (máscara 0001, 0010, 0100 ou 1000).
  - `LH` / `LHU`: Lê halfword em `addr[1]` (máscara 0011 ou 1100).
  - `LW`: Lê palavra de 32 bits alinhada (máscara 1111).
  - `SB` / `SH` / `SW`: Posiciona os dados de escrita nos bytes correspondentes.

### 5.6 Multiplicador Zmmul (`multiplier_zmmul.v`)
- Produto de 64 bits a partir de operandos de 32 bits.
- Suporta sinais mistos (`signed × signed`, `signed × unsigned`, `unsigned × unsigned`).

### 5.7 Acelerador Xicrc (`crc_xicrc.v`)
- Implementa o algoritmo CRC-16 com polinômio padrão `0x1021` (CRC-CCITT).
- Processamento combinacional desdobrado para entradas de 8, 16 e 32 bits.

### 5.8 Unidade de Controle (`control_unit.v`)
- Máquina de estados finita (FSM de 5 estágios: `S_FETCH`, `S_DECODE`, `S_EXECUTE`, `S_MEMORY`, `S_WRITEBACK`) com saída de observabilidade `state_o[2:0]`.
- Entradas: `clk`, `rst`, `opcode[6:0]`, `funct3[2:0]`, `funct7[6:0]` e `branch_taken` (vindo de `branch_comparator.v`).
- Sinais de controle orquestrados para o datapath:
  - `pc_we`: habilitação de escrita no Program Counter.
  - `pc_src`: seleção da fonte do PC (0: `PC + 4`, 1: alvo de salto calculado na ALU/Target).
  - `ir_we`: habilitação do registrador de instrução no estágio FETCH.
  - `reg_we`: habilitação de escrita no banco de registradores no estágio WRITEBACK.
  - `mem_read` e `mem_write`: controle do barramento de dados no estágio MEMORY.
  - `alu_src_a` (0: `rs1`, 1: `PC`) e `alu_src_b[1:0]` (0: `rs2`, 1: imediato, 2: constante 4).
  - `alu_op[3:0]`: seletor de operação da ULA conforme tabela de operações da competição.
  - `wb_sel[2:0]`: multiplexador de writeback (0: `ALUOut`, 1: `MemData` da LSU, 2: `PC+4`, 3: `Zmmul`, 4: `Xicrc`).

---

## 6. Subsistema de Memória e MMIO

O processador define um mapa de memória claro e compatível com as especificações da competição:

```text
0x00400000 ┌──────────────────────────────────────┐
           │ IMEM (Memória de Instruções - ROM)   │ (Tamanho: 4 MB)
0x007FFFFF └──────────────────────────────────────┘
           │ ... Espaço Reservado ...             │
0x10010000 ┌──────────────────────────────────────┐
           │ DMEM (Memória de Dados - SRAM)       │ (Tamanho: 8 KB)
0x10011FFF └──────────────────────────────────────┘
```

---

## 7. Fases de Execução do Projeto

| Fase | Descrição | Principais Entregáveis |
|:---:|---|---|
| **1** | Módulos Básicos e Testbenches Unitários | `alu32.v`, `branch_comparator.v`, `immediate_gen.v`, `register_file.v` e respectivos TBs |
| **2** | Datapath, FSM de Controle e Integração Parcial | `control_unit.v`, MUXes de Datapath, conexão dos blocos fundamentais |
| **3** | Extensões Zmmul e Xicrc | `multiplier_zmmul.v`, `crc_xicrc.v` e testbenches dedicados |
| **4** | Unidade de Memória (LSU) e Top-Level Integrado | `load_store_unit.v`, `memory_decoder.v`, montagem de `rvbl2_top.v` no ChipInventor |
| **5** | Validação com Firmware e Cobertura da ISA | Montagem e compilação do firmware oficial via toolchain RISC-V local, simulação no ChipInventor |
| **6** | Síntese Física com OpenLane (ChipInventor) | Floorplan, P&R, Timing Closure, STA limpo, geração do GDSII e Netlist Gate-Level |
| **7** | Documentação Final, Vídeo e Submissão | Relatório em PDF (máx 20 páginas), gravação do vídeo no YouTube (5-7 min) e upload na plataforma |

---

## 8. Verificação, Testbenches e Firmware

### 8.1 Simulação no ChipInventor
- Cada módulo RTL possui seu testbench correspondente em `tb/`.
- Nos esquemáticos gerados pela plataforma ChipInventor, a entidade principal gerada para o bloco é instanciada conforme padrão (compatível com `top` ou pelo nome do módulo).
- Os testbenches utilizam mensagens padronizadas `[PASS]` e `[FAIL]` e contabilizam erros, facilitando a validação nos logs de execução.

### 8.2 Firmware de Validação
- O firmware oficial de teste disponibilizado pela organização será compilado localmente com:
  ```bash
  riscv32-unknown-elf-gcc -march=rv32i_zmmul -mabi=ilp32 -nostdlib -T linker.ld test.s -o test.elf
  riscv32-unknown-elf-objcopy -O binary test.elf test.bin
  ```
- O código de teste exercita progressivamente:
  1. Operações aritméticas e lógicas básicas.
  2. Operações de desvio condicional e jumps.
  3. Acessos à memória (Loads/Stores em múltiplos alinhamentos).
  4. Instruções de multiplicação do Zmmul.
  5. Instruções do acelerador customizado Xicrc.
- A simulação no ChipInventor deve comprovar a execução do firmware até o final sem travas ou erros.

---

## 9. Implementação Física OpenLane (ChipInventor)

O fluxo de implementação física é executado via OpenLane no ChipInventor para o PDK Sky130:
1. **Síntese Lógica (Yosys):** Mapeamento do RTL para a biblioteca de células padrão `sky130_fd_sc_hd`.
2. **Floorplan & Power Distribution Network (PDN):** Definição da área do die, anéis de alimentação e trilhas de VDD/VSS.
3. **Placement:** Posicionamento global e detalhado das células lógicas, minimizando comprimentos de interconexão.
4. **Clock Tree Synthesis (CTS):** Construção da árvore de distribuição de clock com baixo skew.
5. **Routing:** Roteamento global e detalhado em múltiplas camadas metálicas.
6. **Static Timing Analysis (STA):** Verificação rigorosa de tempos de setup e hold com `slack >= 0`.
7. **Signoff Físico:** DRC (Design Rule Checking), LVS (Layout vs Schematic) e geração do GDSII.

---

## 10. Entregáveis e Critérios de Submissão

Conforme estipulado no Guia de Submissão da Fase 2:

1. **Relatório Técnico (PDF):**
   - Máximo de 20 páginas.
   - Deve conter: Visão Geral, Instruções Suportadas e tabela de cobertura, Datapath e FSM, Explicação dos Módulos com diagramas de blocos do ChipInventor, Resultados OpenLane (área, densidade e imagem do GDSII) e Demonstração do Firmware com waveforms.
2. **Vídeo de Demonstração (YouTube):**
   - Duração entre 5 e 7 minutos.
   - Apresentação da arquitetura, funcionamento do processador, simulação do sistema, execução do firmware, resultados do OpenLane e layout final do chip.
3. **Arquivo GDSII:** Layout físico final gerado pelo OpenLane.
4. **Gate-Level Netlist:** Arquivo Verilog sintetizado (`results/final/verilog/gl/rvbl2_gl.v`).
5. **Configuração de Síntese:** Arquivo `config.json` utilizado no OpenLane.
6. **Código Fonte e Testbenches:** Todos os arquivos de RTL (`rtl/*.v`) e testbenches (`tb/*.v`).
