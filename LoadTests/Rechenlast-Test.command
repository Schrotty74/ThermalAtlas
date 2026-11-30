#!/bin/zsh
set -eu
export THERMALATLAS_MATRIX_LOAD=1
exec "${0:A:h}/Kombilast-Test.command" "$@"
