#!/usr/bin/env python3
"""
compile_firmware.py
Compila assembly RISC-V para RV32I e gera código Verilog para a memória IMEM (rvbl2_memory_subsystem).

Uso:
    python3 compile_firmware.py [arquivo.s] [--inject]
Exemplo:
    python3 compile_firmware.py test_basic.s
    python3 compile_firmware.py test_basic.s --inject
"""

import sys
import os
import subprocess
import re
import argparse

def main():
    parser = argparse.ArgumentParser(description="Compila assembly RISC-V e gera código Verilog para o memory_subsystem.")
    parser.add_argument("source", nargs="?", default="test_basic.s", help="Arquivo assembly de entrada (.s)")
    parser.add_argument("--inject", action="store_true", help="Atualiza automaticamente o imem_rom em rtl/rvbl2_memory_subsystem.v e rtl/top.v")
    parser.add_argument("--words", type=int, default=256, help="Tamanho da ROM em palavras de 32 bits (padrão: 256)")
    args = parser.parse_args()

    firmware_dir = os.path.dirname(os.path.abspath(__file__))
    repo_dir = os.path.dirname(firmware_dir)
    
    src_file = os.path.abspath(args.source)
    if not os.path.exists(src_file):
        # Tenta dentro de firmware/
        src_file = os.path.join(firmware_dir, os.path.basename(args.source))
        if not os.path.exists(src_file):
            print(f"Erro: Arquivo {args.source} não encontrado.")
            sys.exit(1)

    base_name = os.path.splitext(os.path.basename(src_file))[0]
    elf_file = os.path.join(firmware_dir, f"{base_name}.elf")
    bin_file = os.path.join(firmware_dir, f"{base_name}.bin")
    dump_file = os.path.join(firmware_dir, f"{base_name}.dump")
    hex_file = os.path.join(firmware_dir, f"{base_name}.hex")
    verilog_out = os.path.join(firmware_dir, f"{base_name}_imem.v")
    linker_file = os.path.join(firmware_dir, "linker.ld")

    print(f"[*] Compilando {src_file} com toolchain RISC-V...")

    # 1. Compilação ELF
    gcc_cmd = [
        "riscv32-unknown-elf-gcc",
        "-march=rv32i",
        "-mabi=ilp32",
        "-nostdlib",
        "-T", linker_file,
        src_file,
        "-o", elf_file
    ]
    res = subprocess.run(gcc_cmd, capture_output=True, text=True)
    if res.returncode != 0:
        print(f"[!] Erro de compilação GCC:\n{res.stderr}")
        sys.exit(res.returncode)

    # 2. Extração do Binário
    objcopy_cmd = ["riscv32-unknown-elf-objcopy", "-O", "binary", elf_file, bin_file]
    res = subprocess.run(objcopy_cmd, capture_output=True, text=True)
    if res.returncode != 0:
        print(f"[!] Erro no objcopy:\n{res.stderr}")
        sys.exit(res.returncode)

    # 3. Disassembly detalhado
    objdump_cmd = ["riscv32-unknown-elf-objdump", "-d", "-M", "no-aliases,numeric", elf_file]
    dump_res = subprocess.run(objdump_cmd, capture_output=True, text=True)
    if dump_res.returncode == 0:
        with open(dump_file, "w") as f:
            f.write(dump_res.stdout)

    # Mapeamento do disassembly para anotação no código Verilog
    disasm_map = {}
    pattern = re.compile(r"^\s*([0-9a-fA-F]+):\s+([0-9a-fA-F]{8})\s+(.*)$")
    if dump_res.returncode == 0:
        for line in dump_res.stdout.splitlines():
            m = pattern.match(line)
            if m:
                addr = int(m.group(1), 16)
                instr_hex = m.group(2)
                asm_str = m.group(3).strip()
                disasm_map[addr] = asm_str

    # 4. Leitura do Binário e Geração do Código Verilog
    with open(bin_file, "rb") as f:
        bin_data = f.read()

    num_words = len(bin_data) // 4
    rom_lines = []
    hex_lines = []

    rom_lines.append(f"        // Firmware: {base_name} ({num_words} instruções geradas a partir de 0x00400000)")
    for i in range(num_words):
        word_bytes = bin_data[i*4 : (i+1)*4]
        val = int.from_bytes(word_bytes, byteorder="little")
        addr = 0x00400000 + i * 4
        asm = disasm_map.get(addr, "")
        rom_lines.append(f"        imem_rom[{i:3d}] = 32'h{val:08X}; // [0x{addr:08X}] {asm}")
        hex_lines.append(f"{val:08X}")

    # Salva arquivo hex para readmemh
    with open(hex_file, "w") as f:
        f.write("\n".join(hex_lines) + "\n")

    # Salva trecho Verilog isolado
    verilog_code = "\n".join(rom_lines)
    with open(verilog_out, "w") as f:
        f.write(verilog_code + "\n")

    print(f"[+] Sucesso!")
    print(f"    - ELF:       {elf_file}")
    print(f"    - Binário:   {bin_file} ({num_words} palavras)")
    print(f"    - Dump:      {dump_file}")
    print(f"    - HEX:       {hex_file}")
    print(f"    - Verilog:   {verilog_out}")

    # 5. Se --inject foi solicitado, atualiza rvbl2_memory_subsystem.v e top.v
    if args.inject:
        inject_into_file(os.path.join(repo_dir, "rtl", "rvbl2_memory_subsystem.v"), verilog_code)
        inject_into_file(os.path.join(repo_dir, "rtl", "top.v"), verilog_code)

def inject_into_file(filepath, new_code):
    if not os.path.exists(filepath):
        print(f"[!] Arquivo não encontrado para injeção: {filepath}")
        return

    with open(filepath, "r", encoding="utf-8") as f:
        content = f.read()

    # Procura o bloco initial do imem_rom
    # Padrão: initial begin ... imem_rom[0] = ... end
    pattern = re.compile(
        r"(initial\s+begin\s*\n\s*// Program.*?)(imem_rom\[0\].*?)(end)",
        re.DOTALL
    )
    if not pattern.search(content):
        # Tenta padrão mais genérico
        pattern = re.compile(
            r"(initial\s+begin\s*\n\s*integer\s+k;.*?\n\s*for.*?end\s*\n)(.*?)(end)",
            re.DOTALL
        )

    if pattern.search(content):
        updated = pattern.sub(rf"\1{new_code}\n    \3", content)
        with open(filepath, "w", encoding="utf-8") as f:
            f.write(updated)
        print(f"[+] Injetado com sucesso em {filepath}")
    else:
        print(f"[*] Nota: Bloco initial padrão não encontrado exatamente para substituição regex em {filepath}.")

if __name__ == "__main__":
    main()
