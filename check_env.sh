#!/usr/bin/env bash
# Checks that the tools and variables the examples need are there. Run it before starting.
missing=0
check() {   # check "what" "test"
    if eval "$2" > /dev/null 2>&1; then echo "  ok       $1"; else echo "  MISSING  $1"; missing=1; fi
}

echo "Every example:"
check "lfc 0.13              (Lingua Franca)" "lfc --version | grep -q 0.13"
echo "run-c and run-uc:"
check "cmake" "command -v cmake"
check "REACTOR_UC_PATH       (reactor-uc, branch micromode)" '[ -d "$REACTOR_UC_PATH" ]'
check "reactor-uc compiler   (build it once: \$REACTOR_UC_PATH/ulf/bin/ulfc-dev --version)" '[ -x "$REACTOR_UC_PATH/ulf/build/install/lf-cli/bin/lfc" ]'
echo "To regenerate the LF from SysML (without these, the scripts run the LF already in generated/):"
check "uv                    (runs sysmlc with Rosetta, pinned in pyproject.toml)" "command -v uv"
[ -n "$SYSIDE_LICENSE_KEY" ] && echo "  ok       SYSIDE_LICENSE_KEY" || echo "  -        SYSIDE_LICENSE_KEY not set (free academic licence: https://sensmetry.com/plans/)"
echo "run-esp32 only:"
command -v riscv32-esp-elf-gcc > /dev/null && echo "  ok       ESP-IDF" || echo "  -        ESP-IDF not loaded (. ~/esp-template/esp-idf/export.sh)"
ls /dev/ttyACM* > /dev/null 2>&1 && echo "  ok       board on USB" || echo "  -        no board on USB (on WSL, attach it from PowerShell: usbipd attach --wsl --busid 2-3)"

exit $missing
