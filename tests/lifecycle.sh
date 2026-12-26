#!/bin/sh
set -eu
root=$(pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
git clone -q --no-hardlinks . "$work/repo"
export XDG_STATE_HOME="$work/state" LOG="$work/lifecycle.jsonl" TERM=xterm-256color SHELL=/bin/sh
export HORIZON_TEST="$root/tests/lifecycle.lua"
mkfifo "$work/input"
cd "$work/repo"
status=0
timeout 50s script -qefc 'stty rows 30 cols 120; nvim -i NONE LICENSE -c "lua dofile(vim.env.HORIZON_TEST)"' /dev/null <>"$work/input" >/dev/null || status=$?
cat "$LOG"
exit "$status"
