.PHONY: help install uninstall restow stow-zsh stow-git stow-aerospace stow-vscode stow-claude

help:
	@echo "Dotfiles Management Commands:"
	@echo ""
	@echo "  make install      - Install all packages"
	@echo "  make uninstall    - Remove all symlinks"
	@echo "  make restow       - Restow all packages (useful after updates)"
	@echo ""
	@echo "Individual package commands:"
	@echo "  make stow-zsh"
	@echo "  make stow-git"
	@echo "  make stow-aerospace"
	@echo "  make stow-vscode"
	@echo "  make stow-claude"

install:
	@echo "Installing all packages..."
	@stow zsh git aerospace vscode claude
	@echo "Done! Don't forget to update git/.gitconfig with your info"

uninstall:
	@echo "Removing all symlinks..."
	@stow -D zsh git aerospace vscode claude
	@echo "Done!"

restow:
	@echo "Restowing all packages..."
	@stow -R zsh git aerospace vscode claude
	@echo "Done!"

stow-zsh:
	@stow zsh

stow-git:
	@stow git

stow-aerospace:
	@stow aerospace

stow-vscode:
	@stow vscode

stow-claude:
	@stow claude
