#!/usr/bin/env bash
# Builds and runs the cross-target Lishp benchmark suite across:
#   - go             (--target go --profile release)
#   - vm-native      (--target vm --profile release, Engine native)
#   - vm-interp      (--target vm --profile release, Engine --native off)
#   - vm-ref         (--target vm --profile release, --vm-tier reference)
#   - js-rt          (--target js --runtime rt --profile release, Node.js)
#   - js-effect      (--target js --runtime effect --profile release, Node.js)
#
# Usage:
#   ./bench/run.sh [--targets "go vm-native vm-interp js-rt js-effect"] [--warmup 1] [--iters 5] [--only NAME] [--node-stack-size 16384]
set -euo pipefail
cd "$(dirname "$0")/.."

TARGETS="go vm-native vm-interp js-rt js-effect"
WARMUP=1
ITERS=5
ONLY=""
NODE_STACK_SIZE=""
SKIP_BUILD=0

while [ $# -gt 0 ]; do
  case "$1" in
    --targets) TARGETS=$2; shift 2 ;;
    --warmup) WARMUP=$2; shift 2 ;;
    --iters) ITERS=$2; shift 2 ;;
    --only) ONLY=$2; shift 2 ;;
    --node-stack-size) NODE_STACK_SIZE=$2; shift 2 ;;
    --skip-build) SKIP_BUILD=1; shift ;;
    *) echo "unknown flag: $1" >&2; exit 1 ;;
  esac
done

FLICK=${FLICK:-flick}
PROJ=".flick/bench-proj"

stage_project() {
  rm -rf "$PROJ/src"
  mkdir -p "$PROJ/src/Lishp" "$PROJ/src/App" "$PROJ/src/Bench"
  cp -R src/Lishp/. "$PROJ/src/Lishp/"
  cp src/App/Stdin.fl "$PROJ/src/App/"
  cp bench/harness/BenchMain.fl "$PROJ/src/Bench/Main.fl"
  cat > "$PROJ/flick.toml" <<'EOF'
schema-version = 1

[project]
kind = "app"
entry = "Bench.Main"
source-dir = "src"

[dependencies]
std = "0.4.0"

[build]
out-dir = "dist"
target = "go"
profile = "release"
backend-fuel = 50000000000

[lint]
allow = ["FLICK-T055"]

[tools]
"flick/go" = ["go"]
EOF
}

build_target() {
  local t=$1
  case "$t" in
    go)
      "$FLICK" build --project "$PROJ" --target go --profile release --out-dir "$PROJ/dist-go" --quiet
      ;;
    vm-native|vm-interp|vm-ref)
      if [ ! -f "$PROJ/dist-vm/main.fvm" ] || [ "$VM_BUILT" -eq 0 ]; then
        "$FLICK" build --project "$PROJ" --target vm --profile release --out-dir "$PROJ/dist-vm" --quiet
        VM_BUILT=1
      fi
      ;;
    js-rt)
      "$FLICK" build --project "$PROJ" --target js --runtime rt --profile release --out-dir "$PROJ/dist-js-rt" --quiet
      ;;
    js-effect)
      "$FLICK" build --project "$PROJ" --target js --runtime effect --profile release --out-dir "$PROJ/dist-js-effect" --quiet
      ;;
    *)
      echo "unknown target: $t" >&2
      exit 1
      ;;
  esac
}

run_target() {
  local t=$1
  local args=(--warmup "$WARMUP" --iters "$ITERS")
  if [ -n "$ONLY" ]; then
    args+=(--only "$ONLY")
  fi
  local node_flags=()
  if [ -n "$NODE_STACK_SIZE" ]; then
    node_flags+=(--stack-size="$NODE_STACK_SIZE")
  fi
  echo "=== TARGET: $t ==="
  case "$t" in
    go)
      "$PROJ/dist-go/flick-main" "${args[@]}"
      ;;
    vm-native)
      "$FLICK" run --target vm "$PROJ/dist-vm/main.fvm" -- "${args[@]}"
      ;;
    vm-interp)
      "$FLICK" run --target vm --native off "$PROJ/dist-vm/main.fvm" -- "${args[@]}"
      ;;
    vm-ref)
      "$FLICK" run --target vm --vm-tier reference "$PROJ/dist-vm/main.fvm" -- "${args[@]}"
      ;;
    js-rt)
      node "${node_flags[@]}" "$PROJ/dist-js-rt/flick-main.js" "${args[@]}"
      ;;
    js-effect)
      node "${node_flags[@]}" "$PROJ/dist-js-effect/flick-main.js" "${args[@]}"
      ;;
  esac
}

VM_BUILT=0
if [ "$SKIP_BUILD" -eq 0 ]; then
  stage_project
  for t in $TARGETS; do
    build_target "$t"
  done
fi

for t in $TARGETS; do
  run_target "$t"
done
