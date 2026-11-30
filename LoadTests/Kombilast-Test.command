#!/bin/zsh
set -eu

source "${0:A:h}/.lasttest-duration.zsh"
read_test_duration "$@"

script_dir=${0:A:h}
gate_dir=$(mktemp -d "${TMPDIR:-/tmp}/thermalatlas-combined.XXXXXX")
typeset -a children
children=()

cleanup() {
    if (( ${#children[@]} > 0 )); then
        kill -TERM "${children[@]}" 2>/dev/null || true
        wait "${children[@]}" 2>/dev/null || true
    fi
    /usr/bin/find "$gate_dir" -depth -delete
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

printf 'CPU-, GPU- und ANE-Test werden vorbereitet …\n'
for component in CPU GPU ANE; do
    THERMALATLAS_LOAD_GATE="$gate_dir" "$script_dir/$component-Lasttest.command" "$test_duration" &
    children+=("$!")
done

deadline=$((SECONDS + 90))
until [[ -f "$gate_dir/cpu.ready" && -f "$gate_dir/gpu.ready" && -f "$gate_dir/ane.ready" ]]; do
    for child in "${children[@]}"; do
        if ! kill -0 "$child" 2>/dev/null; then
            printf 'Ein Lasttest konnte nicht vorbereitet werden. Kombitest abgebrochen.\n' >&2
            exit 1
        fi
    done
    if (( SECONDS >= deadline )); then
        printf 'Vorbereitung hat zu lange gedauert. Kombitest abgebrochen.\n' >&2
        exit 1
    fi
    sleep 0.1
done

printf 'Kombilast startet jetzt für %d Sekunden.\n' "$test_duration"
touch "$gate_dir/start"
result=0
for child in "${children[@]}"; do
    wait "$child" || result=1
done
children=()
if (( result != 0 )); then
    printf 'Mindestens ein Lasttest wurde nicht erfolgreich beendet.\n' >&2
    exit "$result"
fi
printf 'Kombilast beendet. Jetzt kannst du die Abkühlung beobachten.\n'
