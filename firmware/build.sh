#!/usr/bin/env bash
# ==============================================================================
# build.sh - Script de compilação de firmwares RISC-V e geração de código Verilog
# ==============================================================================
set -e

SRC="${1:-test_basic.s}"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"

echo "=== Compilando Firmware RISC-V ($SRC) ==="
python3 "$DIR/compile_firmware.py" "$SRC" "${@:2}"
