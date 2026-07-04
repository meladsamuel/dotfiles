# Zsh Profile - Login Shell Configuration
# ==========================================
# This file is sourced by login shells (after .zshenv, before .zshrc)

# Homebrew environment setup (macOS)
# This must be in .zprofile because macOS path_helper runs in /etc/zprofile
# and would otherwise reorder PATH, pushing our custom paths to the back
if [[ -f "/opt/homebrew/bin/brew" ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Add other login shell configurations here:
# - SSH agent setup
# - Login-specific PATH modifications
# - System-wide environment variables
