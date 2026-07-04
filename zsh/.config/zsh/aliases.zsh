# Zsh Aliases
# ============

# =============================================================================
# File Management
# =============================================================================
# Better ls with colors
alias ls='ls -G'
alias ll='ls -lah'
alias la='ls -A'

# =============================================================================
# Directory Navigation
# =============================================================================
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# =============================================================================
# Git Aliases
# =============================================================================
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph --decorate'
alias gd='git diff'

# =============================================================================
# Additional Git Aliases
# =============================================================================
alias g='git'
alias gaa='git add --all'
alias gcm='git commit -m'
alias gco='git checkout'
alias gb='git branch'
alias gba='git branch -a'
alias gds='git diff --staged'

# =============================================================================
# Utility Aliases
# =============================================================================
alias h='history'
alias j='jobs'
alias path='echo $PATH | tr ":" "\n"'
alias reload='source ~/.zshrc'
alias zshconfig='${EDITOR:-vim} ~/.zshrc'

# =============================================================================
# Modern Tool Alternatives (if installed)
# =============================================================================
if command -v eza &> /dev/null; then
    alias ls='eza --icons'
    alias ll='eza -l --icons --git'
    alias la='eza -la --icons --git'
    alias lt='eza --tree --icons'
fi

if command -v bat &> /dev/null; then
    alias cat='bat --paging=never'
    alias less='bat --paging=always'
fi

if command -v rg &> /dev/null; then
    alias grep='rg'
fi

# =============================================================================
# System-Specific Aliases (macOS)
# =============================================================================
if [[ "$OSTYPE" == "darwin"* ]]; then
    alias o='open'

    # Show/hide hidden files in Finder
    alias showfiles='defaults write com.apple.finder AppleShowAllFiles YES; killall Finder'
    alias hidefiles='defaults write com.apple.finder AppleShowAllFiles NO; killall Finder'
fi
