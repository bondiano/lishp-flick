#!/usr/bin/env bash
# Runs the examples of the original lishp and checks their output byte for byte.
# Usage:
#   ./verify.sh        # check the Go (or Quickbin) binary in $BIN (default ./dist/flick-main)
#   ./verify.sh --vm   # check the VM image in $FVM (default ./dist/main.fvm) via $FLICK
set -euo pipefail
cd "$(dirname "$0")"

MODE="bin"
if [ "${1-}" = "--vm" ]; then
  MODE="vm"
  shift
fi

if [ "$MODE" = "vm" ]; then
  FLICK=${FLICK:-flick}
  FVM=${FVM:-./dist/main.fvm}
  if [ ! -f "$FVM" ]; then
    echo "build first: flick build --project . --target vm" >&2
    exit 1
  fi
  CMD=("$FLICK" run --target vm "$@" "$FVM" --)
else
  BIN=${BIN:-./dist/flick-main}
  if [ ! -x "$BIN" ]; then
    echo "build first: flick build --project . --target go" >&2
    exit 1
  fi
  CMD=("$BIN")
fi

check() {
  local name=$1 expected=$2 input=${3-}
  local actual
  if [ -n "$input" ]; then
    actual=$(printf '%s\n' "$input" | "${CMD[@]}" run "examples/$name" 2>&1)
  else
    actual=$(printf '' | "${CMD[@]}" run "examples/$name" 2>&1)
  fi
  if [ "$actual" != "$expected" ]; then
    echo "FAIL $name" >&2
    printf 'expected:\n%s\nactual:\n%s\n' "$expected" "$actual" >&2
    exit 1
  fi
  echo "ok   $name"
}

check test_simple.lsp '42'
check test_factorial.lsp '"input a number"
120' 5
check expand_macro_demo.lsp '1
1
6
6
42
42'
check acc-class.lsp ''
check knight.lsp ''

echo "all examples match the original"
