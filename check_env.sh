#!/usr/bin/env bash
# Checks that the tools and variables the examples need are there. Run it before starting.
missing=0
check() {   # check "what" "test"
    if eval "$2" > /dev/null 2>&1; then echo "  ok       $1"; else echo "  MISSING  $1"; missing=1; fi
}

if [[ $# -gt 1 || ( $# -eq 1 && $1 != --quake ) ]]; then
    echo "Usage: $0 [--quake]" >&2
    exit 2
fi

cd "$(dirname "$0")" || exit 1
echo "Running Quake or regenerating any example:"
check "uv                    (runs sysmlc with Quake and Rosetta, pinned in pyproject.toml)" "command -v uv"
if [[ $missing == 0 ]]; then
    check "Quake train-door test (run uv sync --locked if missing)" \
        "uv run --locked quake-run examples/train-door/generated/quake/trainDoorSystem.yaml"
fi
echo "Regenerating artifacts from SysML only:"
[ -n "$SYSIDE_LICENSE_KEY" ] && echo "  ok       SYSIDE_LICENSE_KEY" || echo "  -        SYSIDE_LICENSE_KEY not set (free academic licence: https://sensmetry.com/plans/)"
if [[ $1 == --quake ]]; then
    exit "$missing"
fi

echo "Rosetta Python and C:"
check "lfc 0.13              (Lingua Franca)" "lfc --version | grep -Fq 0.13"
echo "Rosetta Python, C and reactor-uc:"
check "C compiler" 'command -v "${CC:-cc}" || command -v gcc || command -v clang'
check "cmake" "command -v cmake"
echo "Rosetta reactor-uc only:"
check "REACTOR_UC_PATH       (reactor-uc, tested with 344d5b26)" '[ -d "$REACTOR_UC_PATH" ]'
check "reactor-uc compiler   (build it once: \$REACTOR_UC_PATH/ulf/bin/ulfc-dev --version)" '[ -x "$REACTOR_UC_PATH/ulf/build/install/lf-cli/bin/lfc" ]'
echo "run-rosetta-esp32 only:"
command -v riscv32-esp-elf-gcc > /dev/null && echo "  ok       ESP-IDF" || echo "  -        ESP-IDF not loaded (. ~/esp-template/esp-idf/export.sh)"
ls /dev/ttyACM* > /dev/null 2>&1 && echo "  ok       board on USB" || echo "  -        no board on USB (on WSL, attach it from PowerShell: usbipd attach --wsl --busid 2-3)"

exit $missing
