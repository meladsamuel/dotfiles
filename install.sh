#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_success() { echo -e "${GREEN}✓${NC} $1"; }
print_error() { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${YELLOW}→${NC} $1"; }
print_header() { echo -e "${BLUE}$1${NC}"; }

# Get the directory where this script is located
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo ""
print_header "================================================"
print_header "  Dotfiles Installation Script"
print_header "  Directory: $DOTFILES_DIR"
print_header "================================================"
echo ""

# Check if GNU Stow is installed
if ! command -v stow &> /dev/null; then
    print_error "GNU Stow is not installed!"
    echo ""
    echo "To install on macOS:"
    echo "  brew install stow"
    echo ""
    exit 1
fi

print_success "GNU Stow is installed"
echo ""

# Array of packages to stow
PACKAGES=(
    "zsh"
    "git"
    "aerospace"
    "vscode"
    "claude"
)

# Ask user which packages to install
print_header "Available packages:"
for i in "${!PACKAGES[@]}"; do
    echo "  $((i+1)). ${PACKAGES[$i]}"
done
echo ""

read -p "Install all packages? [Y/n] " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Nn]$ ]]; then
    # Interactive mode - ask for each package
    SELECTED_PACKAGES=()
    echo ""
    print_info "Select packages to install:"
    echo ""
    for package in "${PACKAGES[@]}"; do
        read -p "  Install $package? [Y/n] " -n 1 -r
        echo ""
        if [[ ! $REPLY =~ ^[Nn]$ ]]; then
            SELECTED_PACKAGES+=("$package")
        fi
    done
else
    # Install all packages
    SELECTED_PACKAGES=("${PACKAGES[@]}")
fi

echo ""
print_header "Installing packages..."
echo ""

# Change to dotfiles directory
cd "$DOTFILES_DIR" || exit 1

# Stow each selected package
STOWED_COUNT=0
FAILED_COUNT=0

for package in "${SELECTED_PACKAGES[@]}"; do
    print_info "Stowing $package..."

    if stow -v "$package" 2>&1 | grep -q "LINK"; then
        print_success "$package stowed successfully"
        ((STOWED_COUNT++))
    else
        # Check if it's already stowed
        if stow -v "$package" 2>&1 | grep -q "already"; then
            print_success "$package is already stowed"
            ((STOWED_COUNT++))
        else
            print_error "Failed to stow $package"
            echo "  You may need to manually resolve conflicts"
            ((FAILED_COUNT++))
        fi
    fi
    echo ""
done

echo ""
print_header "================================================"
print_header "  Installation Complete!"
print_header "================================================"
echo ""
echo "Summary:"
echo "  Packages stowed: $STOWED_COUNT"
if [ $FAILED_COUNT -gt 0 ]; then
    echo "  Packages failed: $FAILED_COUNT"
fi
echo ""
echo "Useful commands:"
echo "  To unstow a package:  stow -D <package-name>"
echo "  To restow a package:  stow -R <package-name>"
echo "  To dry-run:           stow -n -v <package-name>"
echo ""
echo "Don't forget to:"
echo "  1. Update git/.gitconfig with your name and email"
echo "  2. Reload your shell or run: source ~/.zprofile"
echo ""
