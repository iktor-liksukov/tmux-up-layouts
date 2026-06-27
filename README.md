# tmux-up-layouts

Versioned tmux layouts. Each layout in `layouts.json` names a session root and
an ordered list of windows; `bin/tmux-up` turns one into a live session.

    bin/tmux-up web --session app

Run `bin/tmux-up --list` to see the layout names. Add `--dry-run` to print the
tmux commands first, and `--file PATH` to point at another layout store.

Tests: `tests/test_layouts.sh`.
