#!/usr/bin/env bash
# Shared helpers for tmux-up. Sourced by bin/tmux-up and the tests.
set -u

LAYOUTS_FILE="${LAYOUTS_FILE:-$HOME/.config/tmux-up/layouts.json}"

layouts_file_exists() {
    [ -f "$LAYOUTS_FILE" ]
}

require_tmux() {
    command -v tmux >/dev/null 2>&1
}

# list_layouts prints layout names in file order.
list_layouts() {
    awk '
        BEGIN { q = sprintf("%c", 34) }
        index($0, q "name" q) && !index($0, q "cmd" q) {
            n = split($0, parts, q)
            if (n >= 5) {
                print parts[4]
            }
        }
    ' "$LAYOUTS_FILE"
}

# layout_block prints the JSON lines belonging to one named layout.
layout_block() {
    awk -v want="$1" '
        BEGIN { q = sprintf("%c", 34) }
        index($0, q "name" q) && !index($0, q "cmd" q) {
            n = split($0, parts, q)
            inside = (n >= 5 && parts[4] == want)
        }
        inside { print }
    ' "$LAYOUTS_FILE"
}

# field_value extracts a top-level string field from a layout block.
field_value() {
    printf '%s\n' "$1" | awk -v key="$2" '
        BEGIN { q = sprintf("%c", 34) }
        index($0, q key q) {
            n = split($0, parts, q)
            for (i = 1; i <= n; i++) {
                if (parts[i] == key && (i + 2) <= n) {
                    print parts[i + 2]
                    exit
                }
            }
        }
    '
}

# window_rows prints tab separated window name and command pairs.
window_rows() {
    printf '%s\n' "$1" | awk '
        BEGIN { q = sprintf("%c", 34) }
        {
            n = split($0, parts, q)
            if (n >= 9 && parts[2] == "name" && parts[6] == "cmd") {
                printf "%s\t%s\n", parts[4], parts[8]
            }
        }
    '
}
