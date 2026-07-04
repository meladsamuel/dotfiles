# Zsh Environment Variables
# =========================
# This file is sourced by all zsh instances (login and non-login)
# It must be kept MINIMAL and FAST.

# XDG Base Directory Specification
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# Zsh Configuration Directory
export ZDOTDIR="${XDG_CONFIG_HOME}/zsh"

# Git Configuration
export GIT_CONFIG_GLOBAL="$HOME/.config/git/config"

# Claude Code Configuration
export CLAUDE_CONFIG_DIR="$HOME/.config/claude"
export PATH="/Users/meladsamuel/flutter/bin:$PATH"
