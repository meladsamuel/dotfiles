# Modern Zsh Configuration
# ========================
# XDG-compliant, modular configuration with manual plugin management

# ============================================================================
# Early Exit for Non-Interactive
# ============================================================================
[[ ! -o interactive ]] && return

# ============================================================================
# Environment Variables (for interactive shells)
# ============================================================================
export EDITOR="${EDITOR:-nvim}"
export VISUAL="${VISUAL:-nvim}"
export PAGER="${PAGER:-less}"
export BROWSER="${BROWSER:-open}"
export LANG="${LANG:-en_US.UTF-8}"
export LC_ALL="${LC_ALL:-en_US.UTF-8}"

# ============================================================================
# History Configuration
# ============================================================================
export HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
export HISTSIZE=50000
export SAVEHIST=50000

# Create history directory if it doesn't exist
[[ ! -d "${XDG_STATE_HOME:-$HOME/.local/state}/zsh" ]] && mkdir -p "${XDG_STATE_HOME:-$HOME/.local/state}/zsh"

# History Options
setopt HIST_EXPIRE_DUPS_FIRST    # Expire duplicate entries first
setopt HIST_IGNORE_DUPS          # Don't record duplicate entries
setopt HIST_IGNORE_ALL_DUPS      # Delete old duplicate entries
setopt HIST_FIND_NO_DUPS         # Don't display duplicates in search
setopt HIST_IGNORE_SPACE         # Don't record entries starting with space
setopt HIST_SAVE_NO_DUPS         # Don't write duplicates to history file
setopt HIST_REDUCE_BLANKS        # Remove superfluous blanks
setopt HIST_VERIFY               # Show expansion before running
setopt SHARE_HISTORY             # Share history between sessions
setopt EXTENDED_HISTORY          # Record timestamp of command

# ============================================================================
# Zsh Options
# ============================================================================
setopt AUTO_CD                   # Auto cd without typing cd
setopt AUTO_PUSHD                # Push old directory onto stack
setopt PUSHD_IGNORE_DUPS         # Don't duplicate dirs in stack
setopt PUSHD_SILENT              # Don't print directory stack
setopt GLOB_DOTS                 # Include dotfiles in globbing
setopt EXTENDED_GLOB             # Extended globbing syntax
setopt NO_CASE_GLOB              # Case insensitive globbing
setopt NUMERIC_GLOB_SORT         # Sort numerically when sensible
setopt CORRECT                   # Spelling correction for commands
setopt INTERACTIVE_COMMENTS      # Allow comments in interactive mode

# ============================================================================
# Completion System
# ============================================================================
autoload -Uz compinit

# Create cache directory if it doesn't exist
[[ ! -d "${XDG_CACHE_HOME}/zsh" ]] && mkdir -p "${XDG_CACHE_HOME}/zsh"

# Initialize completions with cache (rebuild daily for speed)
_comp_cache="${XDG_CACHE_HOME}/zsh/zcompdump-${ZSH_VERSION}"
if [[ -f "$_comp_cache" && $(date +%j) == $(stat -f %Sm -t %j "$_comp_cache" 2>/dev/null) ]]; then
    compinit -C -d "$_comp_cache"
else
    compinit -d "$_comp_cache"
fi
unset _comp_cache

# Completion options
setopt COMPLETE_IN_WORD          # Complete from both ends
setopt ALWAYS_TO_END             # Move cursor to end
setopt PATH_DIRS                 # Search path for commands with slashes
setopt AUTO_MENU                 # Show completion menu on tab
setopt AUTO_LIST                 # List choices on ambiguous completion
setopt AUTO_PARAM_SLASH          # Add trailing slash to directories

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu select
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{green}-- %d --%f'
zstyle ':completion:*:warnings' format '%F{red}-- no matches found --%f'

# ============================================================================
# Key Bindings (Basic - vim mode set in prompt.zsh)
# ============================================================================
# Edit command line in editor
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# ============================================================================
# Plugin Loading Function
# ============================================================================
_load_plugin() {
    local plugin_path="$1"
    local plugin_repo="$2"
    if [[ ! -f "$plugin_path" && -n "$plugin_repo" ]]; then
        git clone --depth 1 "$plugin_repo" "${plugin_path:h}" &>/dev/null
    fi
    if [[ -f "$plugin_path" ]]; then
        source "$plugin_path"
    fi
}

# ============================================================================
# Load Plugins (Manual Management)
# ============================================================================
# Load autosuggestions first
_load_plugin "${ZDOTDIR}/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" "https://github.com/zsh-users/zsh-autosuggestions"

# Configure zsh-autosuggestions
export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=240'
export ZSH_AUTOSUGGEST_STRATEGY=(history completion)
export ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
ZSH_AUTOSUGGEST_CLEAR_WIDGETS+=(vi-cmd-mode)
ZSH_AUTOSUGGEST_ACCEPT_WIDGETS=("${(@)ZSH_AUTOSUGGEST_ACCEPT_WIDGETS:#vi-forward-char}")

# Load fzf-tab (before compinit would be ideal, but after is fine)
_load_plugin "${ZDOTDIR}/plugins/fzf-tab/fzf-tab.plugin.zsh" "https://github.com/Aloxaf/fzf-tab"

# ============================================================================
# Load Modular Configuration Files
# ============================================================================
# Load FZF configuration (must be loaded before prompt for keybindings)
[[ -f "${ZDOTDIR}/fzf.zsh" ]] && source "${ZDOTDIR}/fzf.zsh"

# Load aliases
[[ -f "${ZDOTDIR}/aliases.zsh" ]] && source "${ZDOTDIR}/aliases.zsh"

# Load functions
[[ -f "${ZDOTDIR}/functions.zsh" ]] && source "${ZDOTDIR}/functions.zsh"

# Load custom vim-aware prompt (sets vim mode bindings)
[[ -f "${ZDOTDIR}/prompt.zsh" ]] && source "${ZDOTDIR}/prompt.zsh"

# Autosuggestion keybindings (set after prompt to work with vim mode)
bindkey '^ ' autosuggest-accept  # Ctrl+Space to accept suggestion

# ============================================================================
# Tool Integration
# ============================================================================
# direnv - Environment variable management
if command -v direnv &> /dev/null; then
    eval "$(direnv hook zsh)"
fi

# zoxide - Smart cd replacement
if command -v zoxide &> /dev/null; then
    eval "$(zoxide init zsh)"
fi

# ============================================================================
# PATH Management
# ============================================================================
# Add local bin directories to PATH
export PATH="$HOME/.local/bin:$HOME/bin:$PATH"

# Node Version Manager
export NVM_DIR="$HOME/.nvm"
[[ -s "$NVM_DIR/nvm.sh" ]] && \. "$NVM_DIR/nvm.sh"
[[ -s "$NVM_DIR/bash_completion" ]] && \. "$NVM_DIR/bash_completion"

# PostgreSQL
export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"

# Antigravity
export PATH="/Users/meladsamuel/.antigravity/antigravity/bin:$PATH"

# Neovim (prebuilt Linux release, e.g. manually installed in containers)
[[ -d "/opt/nvim-linux-x86_64/bin" ]] && export PATH="/opt/nvim-linux-x86_64/bin:$PATH"

# ============================================================================
# Load Syntax Highlighting (MUST be last)
# ============================================================================
_load_plugin "${ZDOTDIR}/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" "https://github.com/zsh-users/zsh-syntax-highlighting"

# Configure zsh-syntax-highlighting
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern cursor)
ZSH_HIGHLIGHT_STYLES[command]='fg=green,bold'
ZSH_HIGHLIGHT_STYLES[alias]='fg=cyan,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=cyan,bold'
ZSH_HIGHLIGHT_STYLES[function]='fg=blue,bold'
ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter]='fg=magenta'
ZSH_HIGHLIGHT_STYLES[path]='fg=cyan'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=yellow'

# ============================================================================
# Load Local Configuration (machine-specific, git-ignored)
# ============================================================================
[[ -f "${ZDOTDIR}/local.zsh" ]] && source "${ZDOTDIR}/local.zsh"

[[ -f "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"
