# Shared duration selection for the clickable and command-line load tests.
read_test_duration() {
    local input duration_value multiplier=1

    if (( $# > 1 )); then
        printf 'Aufruf: %s [Dauer, z. B. 90s oder 10m]\n' "${0:t}" >&2
        return 2
    fi

    if (( $# == 1 )); then
        input=$1
    elif [[ -t 0 ]]; then
        printf 'Testdauer [z. B. 90s oder 10m, Enter = 1m]: '
        IFS= read -r input || return 2
        input=${input:-60}
    else
        input=60
    fi

    case "$input" in
        (*m) duration_value=${input%m}; multiplier=60 ;;
        (*s) duration_value=${input%s} ;;
        (*) duration_value=$input ;;
    esac

    if [[ "$duration_value" =~ '^[1-9][0-9]{0,2}$' ]]; then
        test_duration=$((duration_value * multiplier))
        if (( test_duration <= 600 )); then
            return 0
        fi
    fi

    printf 'Die Dauer muss zwischen 1 Sekunde und 10 Minuten liegen.\n' >&2
    return 2
}
