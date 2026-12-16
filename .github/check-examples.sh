#!/usr/bin/env bash
# Run from the repository root in a clean checkout with the playground tools.
set -euo pipefail
unset SYSIDE_LICENSE_KEY
passed=0
expected=0
log=$(mktemp)
trap 'rm -f "$log"' EXIT

run_case() {
    local example=$1 script=$2 status=0 diagnostic=""
    shift 2
    case "$example/$script" in
        train-door-retime/run-quake)
            diagnostic="Step@1[.]5[(].*'earlyRequest', 'fail'.*'Opened'" ;;
        furuta-pendulum-reorder/run-quake)
            diagnostic="Step@15[.]0[(].*'waiting', 'fail'" ;;
        furuta-pendulum-reorder/run-rosetta-*)
            diagnostic='AssertionError: SysML constraint violated: .*FurutaPendulumReorder::FurutaMonitor' ;;
    esac

    echo "Running $example/$script $*"
    timeout 180 "examples/$example/$script" "$@" >"$log" 2>&1 || status=$?
    if [[ -z $diagnostic && $status == 0 ]]; then
        passed=$((passed + 1))
    elif [[ -n $diagnostic && $status == 1 ]] && grep -Eq "$diagnostic" "$log"; then
        echo "Expected model test failure"
        expected=$((expected + 1))
    else
        tail -n 60 "$log"
        echo "Unexpected result for $example/$script $* (exit $status)" >&2
        exit 1
    fi
}

for dir in examples/*/; do
    example=$(basename "$dir")
    if [[ $example == train-door-lamp ]]; then
        run_case "$example" run-rosetta-uc
        diff -u <(printf 'LAMP %s\n' off red off green) <(grep '^LAMP ' "$log")
        continue
    fi
    for script in run-quake run-rosetta-python run-rosetta-c run-rosetta-uc; do
        if [[ $example == furuta-pendulum ]]; then
            run_case "$example" "$script" deterministic
            run_case "$example" "$script" nondeterministic
        else
            run_case "$example" "$script"
        fi
    done
done
echo "$passed passed, $expected expected model test failures"
[[ $passed == 52 && $expected == 5 ]]
