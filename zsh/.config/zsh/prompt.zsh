# Custom Vim-Aware Prompt Configuration
# =====================================
# This creates a custom prompt that changes based on vim mode:
# Normal mode:  (arrow)
# Vim mode: 🅅 (V in box) or  (if font supports it)

# Vim mode switching delay (in 10ms increments)
# 1 = 10ms (very fast, may cause accidental triggers)
# 3 = 30ms (balanced - fast but reduces accidents)
# 5 = 50ms (slower but more deliberate)
# 10 = 100ms (more time between j presses)
export KEYTIMEOUT=5

# Prompt symbols
PROMPT_SYMBOL_INSERT=""
PROMPT_SYMBOL_NORMAL=""

# Colors (unused color variables removed for minimal setup)
PROMPT_COLOR_INSERT="%F{green}"
PROMPT_COLOR_NORMAL="%F{yellow}"

# Current vim mode (default to insert)
typeset -g vim_mode="insert"

# Function to update vim mode
function zle-keymap-select {
    case $KEYMAP in
        vicmd)      vim_mode="normal" ;;
        viins|main) vim_mode="insert" ;;
    esac
    zle reset-prompt
}

# Function to handle vim mode when line is initialized
function zle-line-init {
    vim_mode="insert"
    zle reset-prompt
}

# Function to handle vim mode when line is finished
function zle-line-finish {
    vim_mode="insert"
}

# Register the functions as zsh widgets
zle -N zle-keymap-select
zle -N zle-line-init
zle -N zle-line-finish

# Function to get vim mode prompt symbol
function vim_mode_prompt() {
    case $vim_mode in
        normal) echo "${PROMPT_COLOR_NORMAL}${PROMPT_SYMBOL_NORMAL}%f" ;;
        *)      echo "${PROMPT_COLOR_INSERT}${PROMPT_SYMBOL_INSERT}%f" ;;
    esac
}

# Build the prompt using prompt expansion
setopt PROMPT_SUBST

# =============================================================================
# Command Execution Time
# =============================================================================
typeset -g cmd_start_time=0

function preexec() {
    cmd_start_time=$SECONDS
}

function precmd() {
    if (( cmd_start_time > 0 )); then
        local elapsed=$(( SECONDS - cmd_start_time ))
        if (( elapsed > 1 )); then
            cmd_exec_time=" %F{cyan}${elapsed}s%f"
        else
            cmd_exec_time=""
        fi
        cmd_start_time=0
    else
        cmd_exec_time=""
    fi
}

# =============================================================================
# Set the Prompts
# =============================================================================

# Left prompt: vim mode only (minimal)
PROMPT='$(vim_mode_prompt) '

# Right prompt: execution time + exit status
RPROMPT='${cmd_exec_time}%(?..%F{red} ✗ %?%f)'

# Change cursor shape and color based on vim mode
function change_cursor() {
    case $vim_mode in
        normal)
            # Block cursor for normal mode with purple color
            printf '\e[2 q'  # Block cursor
            printf '\e]12;purple\a'  # Purple cursor color
            ;;
        insert)
            # Underline cursor for insert mode with purple color
            printf '\e[3 q'  # Underline cursor
            printf '\e]12;purple\a'  # Purple cursor color
            ;;
    esac
}

# Update cursor and prompt when vim mode changes
function zle-keymap-select-enhanced {
    case $KEYMAP in
        vicmd)      vim_mode="normal" ;;
        viins|main) vim_mode="insert" ;;
    esac
    change_cursor
    zle reset-prompt
}

function zle-line-init-enhanced {
    vim_mode="insert"
    change_cursor
    zle reset-prompt
}

# Override the widget functions
zle -N zle-keymap-select zle-keymap-select-enhanced
zle -N zle-line-init zle-line-init-enhanced

# Set initial cursor
change_cursor

# Function to restore cursor on shell exit
function restore_cursor() {
    printf '\e[0 q'  # Default cursor
    printf '\e]12;\a'  # Default cursor color
}

# Restore cursor when shell exits
trap restore_cursor EXIT

# Also restore cursor when switching away from terminal
trap restore_cursor TERM

# Vim mode key bindings
# ====================

# Better vim mode navigation
bindkey '^P' up-history
bindkey '^N' down-history
bindkey '^?' backward-delete-char
bindkey '^h' backward-delete-char
bindkey '^w' backward-kill-word

# Additional vim-like bindings in normal mode
bindkey -M vicmd 'k' up-line-or-history
bindkey -M vicmd 'j' down-line-or-history

# Allow editing of command line in vim
autoload -U edit-command-line
zle -N edit-command-line
bindkey -M vicmd 'v' edit-command-line

# Quick escape to normal mode
# Current: jk sequence (fast and reliable)
bindkey -M viins 'jk' vi-cmd-mode
bindkey -M viins 'kj' vi-cmd-mode  # kj sequence

# Alternative options (uncomment to use instead):
# bindkey -M viins 'jj' vi-cmd-mode  # Double j
# bindkey -M viins 'kj' vi-cmd-mode  # kj sequence
# bindkey -M viins 'kk' vi-cmd-mode  # Double k
# bindkey -M viins 'fd' vi-cmd-mode  # fd sequence

# Additional escape options (always available)
bindkey -M viins '^C' vi-cmd-mode  # Ctrl-C

# Enable vim mode AFTER setting all keybindings (important!)
bindkey -v

# Customization options for local.zsh:
# =====================================

# Prompt symbols:
# PROMPT_SYMBOL_INSERT="▶"    # Triangle
# PROMPT_SYMBOL_NORMAL="◆"    # Diamond
# PROMPT_SYMBOL_NORMAL="●"    # Dot
# PROMPT_SYMBOL_NORMAL=""    # V symbol (if font supports)

# Cursor customization (override change_cursor function in local.zsh):
# Available cursor shapes:
#   \e[0 q  # Default
#   \e[1 q  # Blinking block
#   \e[2 q  # Steady block
#   \e[3 q  # Blinking underline
#   \e[4 q  # Steady underline
#   \e[5 q  # Blinking bar
#   \e[6 q  # Steady bar

# Available cursor colors:
#   \e]12;red\a, \e]12;blue\a, \e]12;green\a, \e]12;purple\a
#   \e]12;#FF0000\a  # Hex colors
#   \e]12;rgb:255/0/0\a  # RGB colors
