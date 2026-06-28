#!/usr/bin/env bash
# End-to-end checks for bin/eval-index.
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

mkdir -p "$WORK_DIR/reports"
cat > "$WORK_DIR/reports/run-001.json" <<'JSON'
{"model": "small-7b", "score": 0.812, "suite": "smoke"}
JSON
cat > "$WORK_DIR/reports/run-002.json" <<'JSON'
{"model": "base-3b", "score": 0.664, "suite": "smoke"}
JSON
cat > "$WORK_DIR/reports/notes.txt" <<'TXT'
ignored by the include glob
TXT

cat > "$WORK_DIR/config.json" <<JSON
{"reports_dir": "$WORK_DIR/reports", "output": "$WORK_DIR/index.html", "title": "Eval Reports", "sort": "name", "include_glob": "*.json"}
JSON

page=$("$ROOT_DIR/bin/eval-index" --config "$WORK_DIR/config.json" --dry-run)

case "$page" in
  *"<title>Eval Reports</title>"*) : ;;
  *) fail "page title missing" ;;
esac

case "$page" in
  *"small-7b"*) : ;;
  *) fail "model column missing" ;;
esac

case "$page" in
  *"0.812"*) : ;;
  *) fail "score column missing" ;;
esac

case "$page" in
  *"notes.txt"*) fail "non-json file leaked into the index" ;;
  *) : ;;
esac

"$ROOT_DIR/bin/eval-index" --config "$WORK_DIR/config.json" >/dev/null
[ -f "$WORK_DIR/index.html" ] || fail "index.html was not written"
grep -q "run-002.json" "$WORK_DIR/index.html" || fail "written page misses a report"

set +e
"$ROOT_DIR/bin/eval-index" --config "$WORK_DIR/missing.json" >/dev/null 2>&1
status=$?
set -e
[ "$status" -eq 1 ] || fail "missing config should exit 1, got $status"

set +e
"$ROOT_DIR/bin/eval-index" --config "$WORK_DIR/config.json" --reports-dir "$WORK_DIR/absent" >/dev/null 2>&1
status=$?
set -e
[ "$status" -eq 2 ] || fail "missing reports dir should exit 2, got $status"

printf 'ok: eval-index test suite\n'
