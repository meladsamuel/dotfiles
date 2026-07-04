#!/bin/bash

SESSION_NAME="popup-session"
CURRENT_PATH=$(tmux display-message -p '#{pane_current_path}')
CURRENT_SESSION=$(tmux display-message -p '#{session_name}')

if [[ "$CURRENT_SESSION" == "$SESSION_NAME" ]]; then
    tmux detach-client
else
    if tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
        tmux popup -d "$CURRENT_PATH" -w "80%" -h "70%" -T "Terminal" -E "tmux attach -t $SESSION_NAME"
    else
        tmux popup -d "$CURRENT_PATH" -w "80%" -h "70%" -T "Terminal" -E "tmux new -s $SESSION_NAME nu"
    fi
fi
