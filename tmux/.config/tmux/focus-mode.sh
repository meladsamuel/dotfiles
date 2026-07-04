#!/usr/bin/env bash

FOCUS_WIDTH=$(tmux show -gv @focus_width)
FOCUS_MODE=$(tmux show -gv @focus_mode 2>/dev/null || echo "off")

if [ "$FOCUS_MODE" = "off" ]; then
    # Enter focus mode
    tmux set -g @focus_mode "on"
    tmux set -g status off

    TOTAL_WIDTH=$(tmux display -p "#{window_width}")
    NUM_PANES=$(tmux display -p "#{window_panes}")

    # Only create centering if we have a single pane and window is wider than focus width
    if [ "$NUM_PANES" -eq 1 ] && [ "$TOTAL_WIDTH" -gt "$FOCUS_WIDTH" ]; then
        MARGIN=$(( ($TOTAL_WIDTH - $FOCUS_WIDTH) / 2 ))

        # Save the original pane ID before creating new panes
        ORIGINAL_PANE=$(tmux display -p "#{pane_id}")
        tmux set -g @focus_original_pane "$ORIGINAL_PANE"

        # Make borders invisible BEFORE creating panes
        tmux set -g pane-border-status off
        tmux set -g pane-border-style "fg=#000000"
        tmux set -g pane-active-border-style "fg=#000000"

        # Create right margin pane first
        tmux split-window -h -l "$MARGIN" "tail -f /dev/null"
        # Select back to original pane
        tmux select-pane -t "$ORIGINAL_PANE"
        # Create left margin pane
        tmux split-window -h -b -l "$MARGIN" "tail -f /dev/null"
        # Select the original pane again (now it's in the center)
        tmux select-pane -t "$ORIGINAL_PANE"

        # Mark that we created the panes
        tmux set -g @focus_panes "created"
    fi
else
    # Exit focus mode
    tmux set -g @focus_mode "off"
    tmux set -g status on
    tmux set -g pane-border-style "fg=#313244,bg=default"
    tmux set -g pane-active-border-style "fg=#313244,bg=default"

    # Clean up side panes if we created them
    if [ "$(tmux show -gv @focus_panes 2>/dev/null)" = "created" ]; then
        ORIGINAL_PANE=$(tmux show -gv @focus_original_pane)

        # Kill all panes except the original one
        for pane in $(tmux list-panes -F "#{pane_id}"); do
            if [ "$pane" != "$ORIGINAL_PANE" ]; then
                tmux kill-pane -t "$pane"
            fi
        done

        tmux set -ug @focus_panes
        tmux set -ug @focus_original_pane
    fi
fi
