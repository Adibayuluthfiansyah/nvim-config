#!/bin/sh
set -eu
test_dir=$(cd "$(dirname "$0")" && pwd)
export NVIM_BENCH_SCRIPT="$test_dir/benchmark.lua"
NVIM_BENCH_LOG="$(mktemp)"
XDG_STATE_HOME="$(mktemp -d)"
export NVIM_BENCH_LOG XDG_STATE_HOME
trap 'rm -rf -- "$XDG_STATE_HOME"' EXIT
printf 'Raw timings in %s\n' "$NVIM_BENCH_LOG"
mkfifo "$XDG_STATE_HOME/input"
TERM=xterm-256color SHELL=/bin/sh timeout 60s script -qefc 'stty rows 28 cols 110; nvim -i NONE -c "lua dofile(vim.env.NVIM_BENCH_SCRIPT)"' /dev/null <>"$XDG_STATE_HOME/input" >/dev/null
python3 "$test_dir/benchmark.py" "$NVIM_BENCH_LOG"
