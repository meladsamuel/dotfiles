# FZF Configuration
# ==================

# =============================================================================
# FZF Setup and Key Bindings
# =============================================================================

# Setup fzf keybindings and fuzzy completion
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# If fzf is installed via homebrew, source it from there
if [[ -f /opt/homebrew/opt/fzf/shell/completion.zsh ]]; then
  source /opt/homebrew/opt/fzf/shell/key-bindings.zsh
  source /opt/homebrew/opt/fzf/shell/completion.zsh
fi

# =============================================================================
# FZF Command Configuration
# =============================================================================

# Use fd if available for faster file search
if command -v fd &> /dev/null; then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
fi

# =============================================================================
# FZF-TAB Configuration
# =============================================================================

# Disable default completion menu
zstyle ':completion:*' menu no

# Use tmux popup for fzf-tab (disabled - using inline mode)
# zstyle ':fzf-tab:*' fzf-command ftb-tmux-popup
# zstyle ':fzf-tab:*' popup-min-size 80 12

zstyle ':fzf-tab:*' fzf-flags '--layout=reverse' '--inline-info'

# Preview for files and directories only (not for commands/options)
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls -1 --color=always $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls -1 --color=always $realpath'
zstyle ':fzf-tab:complete:*:*files' fzf-preview 'if [[ -f $realpath ]]; then bat --style=numbers --color=always $realpath 2>/dev/null || cat $realpath; elif [[ -d $realpath ]]; then ls -1 --color=always $realpath; fi'
zstyle ':fzf-tab:complete:*:*directories' fzf-preview 'ls -1 --color=always $realpath'
