#!/usr/bin/env bash

# Status-line segment: current worktree name, shown only in linked worktrees
# (hidden in the main checkout). Also emits the section separators so they
# vanish along with the gitmux/worktree sections outside a git repo.

DIRS=$(git -C "$1" rev-parse --path-format=absolute --git-dir --git-common-dir 2>/dev/null) || exit 0
GIT_DIR=$(head -n1 <<<"$DIRS")
GIT_COMMON_DIR=$(tail -n1 <<<"$DIRS")

SEP="#[fg=#6c7086]│"

if [ "$GIT_DIR" = "$GIT_COMMON_DIR" ]; then
    # Main checkout: no worktree section, just the gitmux/path separator.
    echo "$SEP"
else
    TOPLEVEL=$(git -C "$1" rev-parse --show-toplevel 2>/dev/null)
    echo "$SEP #[fg=#89b4fa]󰙅 $(basename "$TOPLEVEL") $SEP"
fi
