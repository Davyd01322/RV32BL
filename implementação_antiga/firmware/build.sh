#!/usr/bin/env bash
# ==============================================================================
# ChampionCHIP eXperience - Equipe 1155_do_Ceará
# build.sh - Automação da Suíte de Firmwares RISC-V para o RV32BL-2
#
# Uso:
#   ./build.sh            -> Compila toda a suíte de firmwares (6 programas)
#   ./build.sh <arquivo>  -> Compila um programa específico (ex: ./build.sh test_zmmul.s)
#   ./build.sh --inject   -> Compila e injeta o firmware no Verilog da ROM
# ==============================================================================
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"

if [ "$#" -eq 0 ]; then
    echo "=== Compilando Suíte Completa de Firmwares da Equipe 1155_do_Ceará ==="
    python3 "$DIR/compile_firmware.py" --all
else
    python3 "$DIR/compile_firmware.py" "$@"
fi
