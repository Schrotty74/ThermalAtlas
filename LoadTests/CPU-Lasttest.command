#!/bin/zsh
set -eu

source "${0:A:h}/.lasttest-duration.zsh"
read_test_duration "$@"

logical_cores=$(/usr/sbin/sysctl -n hw.logicalcpu)
typeset -a workers
workers=()
timer=""
work_dir=""
worker=/usr/bin/yes

cleanup() {
    if [[ -n "$timer" ]]; then
        kill -TERM "$timer" 2>/dev/null || true
        wait "$timer" 2>/dev/null || true
    fi
    if (( ${#workers[@]} > 0 )); then
        kill -TERM "${workers[@]}" 2>/dev/null || true
        wait "${workers[@]}" 2>/dev/null || true
        workers=()
    fi
    if [[ -n "$work_dir" ]]; then
        /usr/bin/find "$work_dir" -depth -delete
        work_dir=""
    fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

if [[ "${THERMALATLAS_MATRIX_LOAD:-}" == 1 ]]; then
    work_dir=$(mktemp -d "${TMPDIR:-/tmp}/thermalatlas-cpu.XXXXXX")
    worker="$work_dir/cpu-load"
    /usr/bin/xcrun clang -O3 -framework Accelerate "${0:A:h}/.cpu-matrix-load.c" -o "$worker"
fi

if [[ -n "${THERMALATLAS_LOAD_GATE:-}" ]]; then
    touch "$THERMALATLAS_LOAD_GATE/cpu.ready"
    deadline=$((SECONDS + 90))
    until [[ -e "$THERMALATLAS_LOAD_GATE/start" ]]; do
        (( SECONDS < deadline )) || exit 3
        sleep 0.02
    done
fi

for (( core = 0; core < logical_cores; core++ )); do
    "$worker" >/dev/null &
    workers+=("$!")
done

printf 'CPU-Last läuft jetzt für %d Sekunden auf %d logischen Kernen.\n' "$test_duration" "$logical_cores"
sleep "$test_duration" &
timer=$!
wait "$timer"
timer=""
cleanup
workers=()
printf 'CPU-Lasttest beendet.\n'
