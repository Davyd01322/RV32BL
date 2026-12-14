# RVBL-2 (RV32BL2) - Processador RISC-V 32-bit Multi-Ciclo

Repositório do processador **RVBL-2 (RV32BL2)** desenvolvido para a **Fase 2 da ChampionCHIP eXperience**.

---

## 👥 Identificação da Equipe

- **Nome da Equipe:** 1155_do_Ceará
- **Integrantes:**
  - Francisco de Assis Barroso Sousa Filho
  - Davyd Pinheiro Jacinto

---

## 🎯 Visão Geral do Projeto

O **RVBL-2** é um microcontrolador com núcleo RISC-V de 32 bits projetado para a tecnologia **SkyWater Sky130 (130 nm)**. O processador adota uma arquitetura **multi-ciclo** dividida em 5 estágios principais:

1. **FETCH:** Busca da instrução na memória de instruções (IMEM) para o Registrador de Instrução (IR).
2. **DECODE:** Decodificação de opcode/campos, leitura síncrona/assíncrona do banco de registradores e geração de imediatos.
3. **EXECUTE:** Operações na ALU, multiplicador (Zmmul), cálculo de CRC (Xicrc) ou cálculo de endereço efetivo.
4. **MEMORY:** Acesso à memória de dados (DMEM) com controle de byte enable para operações de Load/Store.
5. **WRITEBACK:** Atualização do registrador de destino no Banco de Registradores e incremento do Program Counter (PC).

A arquitetura multi-ciclo foi selecionada por otimizar a área de silício e simplificar a máquina de estados (FSM) de controle, mantendo um caminho crítico equilibrado para a tecnologia Sky130.

---

## 📋 Cobertura da ISA

O processador implementa um total de **44 instruções ativas** de 47 previstas pelo edital (**93,6% de cobertura**), tratando instruções de sistema como NOP:

| Categoria | Instruções | Qtd | Cobertura |
|---|---|:---:|:---:|
| **Arithmetic & Logic (Register)** | `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND` | 10/10 | 100% |
| **Arithmetic & Logic (Immediate)** | `ADDI`, `SLTI`, `SLTIU`, `XORI`, `ORI`, `ANDI`, `SLLI`, `SRLI`, `SRAI` | 9/9 | 100% |
| **Load** | `LB`, `LH`, `LW`, `LBU`, `LHU` | 5/5 | 100% |
| **Store** | `SB`, `SH`, `SW` | 3/3 | 100% |
| **Branch** | `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU` | 6/6 | 100% |
| **Jump** | `JAL`, `JALR` | 2/2 | 100% |
| **Upper Immediate** | `LUI`, `AUIPC` | 2/2 | 100% |
| **Sistema & Sincronização** | `ECALL`, `EBREAK`, `FENCE` (Mapeadas como NOP) | 0/3 | 0% (0/3) |
| **Multiplication (Zmmul)** | `MUL`, `MULH`, `MULHSU`, `MULHU` | 4/4 | 100% |
| **CRC (Xicrc)** | `CRCB`, `CRCH`, `CRCW` | 3/3 | 100% |
| **Total** | | **44/47** | **93,6%** |

> **Decisão de Engenharia (Sistema & Sincronização):**  
> As instruções de sincronização (FENCE) e ambiente (ECALL, EBREAK) foram intencionalmente mapeadas como NOP na Unidade de Controle, com descarte no estágio de DECODE. Devido ao núcleo RVBL-2 ser operado no nível de abstração bare-metal em pipeline multi-ciclo restrito, sem MMU, caches ou sistema operacional, a infraestrutura de tratamento de exceções (CSRs e Traps) exigiria aumento substancial e desnecessário na área do silício (Area Penalty) que violaria o orçamento PPA estabelecido para a tecnologia Sky130 nesta fase do projeto.

---

## 🛠️ Ambiente de Desenvolvimento e Ferramentas

O desenvolvimento do RVBL-2 segue uma divisão clara entre a plataforma em nuvem oficial e o ambiente local:

### 1. Plataforma ChipInventor (Nuvem / Web)
Toda a suíte de EDA e backend é executada diretamente na plataforma **ChipInventor**:
- **Design & Esquemáticos:** Criação e interconexão de blocos/módulos do processador.
- **RTL & Simulação:** Edição do código Verilog e execução dos testbenches com visualização de ondas (waveforms).
- **Implementação Física (OpenLane):** Síntese lógica (Yosys), Floorplan, Placement, Síntese de Árvore de Clock (CTS), Roteamento e STA.
- **Verificação Física & Tapeout:** DRC, LVS e geração dos artefatos finais de submissão (GDSII e Netlist Gate-Level).

### 2. Ambiente Local (Workstation)
No ambiente local, são utilizadas exclusivamente:
- **Git:** Controle de versão e sincronização do repositório do projeto.
- **Toolchain RISC-V (`riscv32-unknown-elf-gcc`):** Compilação, montagem e geração de binários/hexadecimais dos firmwares de teste em Assembly e C para validação do núcleo.
- **Pipeline de Firmware (`firmware/compile_firmware.py` / `build.sh`):** Compila e converte automaticamente programas assembly em binários brutos, disassembly (`.dump`), formato hexadecimal (`.hex`) e arrays Verilog (`.v`) para carga direta no subsistema de memória (`rvbl2_memory_subsystem.v`).

---

## 📁 Estrutura do Repositório

```text
RV32BL2/
├── docs/                   # Documentação do projeto e planejamento da Fase 2
│   └── fase2.md            # Plano detalhado e especificações da Fase 2
├── rtl/                    # Código-fonte Verilog dos módulos de hardware
│   ├── alu32.v             # Unidade Lógica e Aritmética
│   ├── branch_comparator.v # Comparador de desvios condicionais
│   ├── control_unit.v      # Unidade de Controle (FSM 5 estágios com Zmmul/Xicrc)
│   ├── crc_xicrc.v         # Unidade CRC-16 Customizada Xicrc (Stub Fase 3)
│   ├── data_memory.v       # Memória de Dados - SRAM (Stub Fase 4)
│   ├── immediate_gen.v     # Gerador de imediatos (I, S, B, U, J)
│   ├── instruction_memory.v# Memória de Instruções - ROM (Stub Fase 4)
│   ├── internal_execution_mux.v # Mux de seleção da Unidade de Execução
│   ├── load_store_unit.v   # Load/Store Unit - LSU (Stub Fase 4)
│   ├── memory_decoder.v    # Decodificador de Endereços MMIO (Stub Fase 4)
│   ├── multiplier_zmmul.v  # Multiplicador Zmmul 64-bit (Stub Fase 3)
│   ├── MUX2_32.v           # Multiplexador 2:1 de 32 bits
│   ├── MUX4_32.v           # Multiplexador 4:1 de 32 bits
│   ├── register_file.v     # Banco de 32 registradores
│   ├── rvbl2_datapath_registers.v # Registradores de Datapath (PC, IR, ALUOut)
│   ├── rvbl2_memory_subsystem.v # Subsistema de Memória (ROM 512 words e RAM 64 words)
│   ├── RVBL2_ALU.v         # Wrapper IP da ULA
│   ├── RVBL2_BRANCH_COMPARATOR.v # Wrapper IP do Comparador de Branches
│   ├── RVBL2_CONTROL_UNIT.v # Wrapper IP da Unidade de Controle
│   ├── RVBL2_IMMEDIATE_GEN.v # Wrapper IP do Gerador de Imediatos
│   ├── RVBL2_REGISTER_FILE.v # Wrapper IP do Banco de Registradores
│   ├── RVLBL2_EXECUTION_UNIT.v # Wrapper IP da Unidade de Execução Integrada
│   └── top.v               # Top-Level integrado gerado no ChipInventor
├── tb/                     # Testbenches Verilog para validação individual e integrada
│   ├── crc_xicrc_tb.v      # Testbench de estímulo Xicrc (compatível com Davyd)
│   ├── multiplier_zmul_tb.v# Testbench de estímulo Zmul (compatível com Davyd)
│   ├── tb_alu32.v
│   ├── tb_branch_comparator.v
│   ├── tb_control_unit.v
│   ├── tb_crc_xicrc.v      # Testbench unitário com verificação e assertions do CRC-16
│   ├── tb_immediate_gen.v
│   ├── tb_multiplier_zmmul.v# Testbench unitário com verificação do multiplicador 64-bit
│   ├── tb_register_file.v
│   ├── tb_rvbl2_stub_test1.v# Testbench de integração para visualização de waveforms
│   └── tb_test_basic.v     # Testbench oficial completo de validação do firmware test_basic.s
├── sim/                    # Diretório local para geração e inspeção de waveforms (.vcd)
├── firmware/               # Firmwares de teste em Assembly e scripts de compilação
│   ├── build.sh            # Script shell auxiliar de montagem e conversão
│   ├── compile_firmware.py # Script de compilação RISC-V e geração de Verilog/Hex
│   ├── linker.ld           # Linker script bare-metal (ROM @ 0x00400000, RAM @ 0x10010000)
│   ├── test_basic.s        # Suíte de teste assembly (ALU, Branches, Jumps, Memória)
│   ├── test_basic.dump     # Disassembly anotado do binário compilado
│   └── test_basic_imem.v   # Bloco Verilog gerado para carregar o programa no ROM
├── .gitignore              # Regras de exclusão do Git
└── README.md               # Este arquivo
```

---

## 📖 Documentação Adicional

Para detalhes completos sobre o cronograma, arquitetura do datapath, FSM de controle, especificações das extensões Zmmul e Xicrc, consulte:
- [implementação_antiga/docs/fase2.md](implementação_antiga/docs/fase2.md)
