#!/usr/bin/env bash
# Behaviour tests for the layout store and the tmux-up entry script.
set -u

REPO_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
# shellcheck source=../lib/layouts.sh
. "$REPO_ROOT/lib/layouts.sh"

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT
LAYOUTS_FILE="$TMP_DIR/layouts.json"

cat >"$LAYOUTS_FILE" <<'JSON'
{
  "version": 1,
  "layouts": [
    {
      "name": "alpha",
      "root": "/srv/alpha",
      "windows": [
        { "name": "edit", "cmd": "nvim ." },
        { "name": "run", "cmd": "make watch" }
      ]
    },
    {
      "name": "beta",
      "root": "/srv/beta",
      "windows": [
        { "name": "shell", "cmd": "bash" }
      ]
    }
  ]
}
JSON

failures=0

check() {
    local label=$1 expected=$2 actual=$3
    if [ "$expected" = "$actual" ]; then
        printf 'ok   %s\n' "$label"
        return 0
    fi
    printf 'FAIL %s\n  want: %s\n  got:  %s\n' "$label" "$expected" "$actual"
    failures=$((failures + 1))
}

check "json parses" "ok" "$(python3 -m json.tool "$LAYOUTS_FILE" >/dev/null 2>&1 && printf ok || printf bad)"
check "list order" "alpha beta" "$(list_layouts | tr '\n' ' ' | sed 's/ $//')"
check "root of alpha" "/srv/alpha" "$(field_value "$(layout_block alpha)" root)"
check "windows of alpha" "edit run" "$(window_rows "$(layout_block alpha)" | cut -f1 | tr '\n' ' ' | sed 's/ $//')"

out=$("$REPO_ROOT/bin/tmux-up" alpha --dry-run --file "$LAYOUTS_FILE" 2>&1)
case "$out" in
    *"new-session -d -s alpha -n edit"*) check "dry run session" ok ok ;;
    *) check "dry run session" "new-session line" "$out" ;;
esac

"$REPO_ROOT/bin/tmux-up" nope --dry-run --file "$LAYOUTS_FILE" >/dev/null 2>&1
status=$?
check "unknown layout exit" 2 "$status"

if [ "$failures" -ne 0 ]; then
    printf '%d check(s) failed\n' "$failures"
    exit 1
fi
printf 'all checks passed\n'
