#!/usr/bin/env bash

# List the current repo's git worktrees, pick one with fzf, and switch to a
# tmux session rooted in it (creating the session if it doesn't exist).

if ! git rev-parse --is-inside-work-tree &>/dev/null; then
    tmux display-message "Not inside a git repository"
    exit 0
fi

SELECTED=$(git worktree list | fzf --reverse --prompt=" worktree > ") || exit 0

WORKTREE_PATH=$(echo "$SELECTED" | awk '{print $1}')
SESSION_NAME=$(basename "$WORKTREE_PATH" | tr '.:' '__')

if ! tmux has-session -t "=$SESSION_NAME" 2>/dev/null; then
    tmux new-session -ds "$SESSION_NAME" -c "$WORKTREE_PATH"
fi

tmux switch-client -t "=$SESSION_NAME"
