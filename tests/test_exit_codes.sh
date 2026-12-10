#!/usr/bin/env bash
# Focused checks for the failure paths of bin/eval-index.
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

expect_status() {
  local want="$1"
  shift
  set +e
  "$@" >/dev/null 2>&1
  local got=$?
  set -e
  [ "$got" -eq "$want" ] || fail "expected exit $want, got $got"
}

expect_status 1 "$ROOT_DIR/bin/eval-index" --config "$WORK_DIR/nope.json"
expect_status 1 "$ROOT_DIR/bin/eval-index" --bogus-flag

mkdir -p "$WORK_DIR/reports"
cat > "$WORK_DIR/config.json" <<JSON
{"reports_dir": "$WORK_DIR/reports", "output": "$WORK_DIR/index.html"}
JSON

expect_status 0 "$ROOT_DIR/bin/eval-index" --config "$WORK_DIR/config.json" --dry-run
expect_status 2 "$ROOT_DIR/bin/eval-index" --config "$WORK_DIR/config.json" --reports-dir "$WORK_DIR/absent"

printf 'ok: exit code checks\n'
