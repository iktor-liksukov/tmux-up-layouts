#!/usr/bin/env bash
# Verifies that layout listing keeps file order.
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
      "name": "zeta",
      "root": "/tmp/z",
      "windows": [
        { "name": "one", "cmd": "bash" }
      ]
    },
    {
      "name": "alpha",
      "root": "/tmp/a",
      "windows": [
        { "name": "one", "cmd": "bash" }
      ]
    }
  ]
}
JSON

got=$(list_layouts | tr '\n' ' ')
want="zeta alpha "
if [ "$got" = "$want" ]; then
    printf 'ok   list order\n'
    exit 0
fi
printf 'FAIL list order\n  want: %s\n  got:  %s\n' "$want" "$got"
exit 1
