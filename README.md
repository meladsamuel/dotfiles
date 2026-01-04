# Dotfiles

Personal macOS configuration files managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Prerequisites

- macOS
- [Homebrew](https://brew.sh/)
- GNU Stow: `brew install stow`

## Installation

### Quick Install (All Packages)

```bash
git clone <your-repo-url> ~/Work/dotfiles
cd ~/Work/dotfiles
./install.sh
```

### Manual Installation (Selective Packages)

```bash
cd ~/Work/dotfiles

# Install individual packages
stow zsh
stow git
stow aerospace
stow vscode
stow claude
```

### Using the Makefile

```bash
# Install all packages
make install

# Install a specific package
make stow-git

# Restow all (useful after updates)
make restow

# Uninstall all
make uninstall
```

## Package Overview

### zsh
Shell configuration including Homebrew initialization.

**Files:**
- `.zprofile` - Shell profile with Homebrew setup

**After installation:** Reload your shell with `source ~/.zprofile`

### git
Git configuration and global ignore patterns.

**Files:**
- `.gitconfig` - Git configuration with aliases and settings
- `.gitignore_global` - Global gitignore patterns

**Important:** Update the `[user]` section in `git/.gitconfig` with your name and email before stowing.

### aerospace
Window manager configuration for [AeroSpace](https://github.com/nikitabobko/AeroSpace).

**Files:**
- `.config/aerospace/aerospace.toml` - Workspace and keybinding configuration

**Key bindings:**
- `Alt+1/2/3` - Switch to workspace 1/2/3
- `Alt+Shift+1/2/3` - Move window to workspace 1/2/3
- `Alt+h/j/k/l` - Navigate windows (Vim-style)
- `Alt+Shift+f` - Toggle fullscreen

### vscode
Visual Studio Code user settings.

**Files:**
- `Library/Application Support/Code/User/settings.json` - Editor preferences
- `Library/Application Support/Code/User/snippets/` - Custom snippets directory

**Note:** After stowing, restart VS Code to apply settings.

### claude
Claude Code CLI configuration.

**Files:**
- `.claude.json` - Claude Code settings
- `.claude/` - Configuration directory (runtime data excluded)

**Note:** Runtime data (history, sessions, downloads) is excluded from both stowing and version control.

## How GNU Stow Works

GNU Stow creates symlinks from your home directory to files in this repository.

**Example:**
```bash
# Before stow
dotfiles/zsh/.zprofile

# After running: stow zsh
~/.zprofile -> ~/Work/dotfiles/zsh/.zprofile
```

Changes made to files in the dotfiles directory are immediately reflected in your home directory since they're symlinked.

## Managing Configurations

### Adding New Configurations

1. Create a new package directory
2. Mirror the home directory structure inside it
3. Add files to the package
4. Run `stow <package-name>`

**Example: Adding tmux configuration**
```bash
mkdir -p dotfiles/tmux
cp ~/.tmux.conf dotfiles/tmux/.tmux.conf
cd dotfiles
stow tmux
```

### Updating Configurations

Just edit the files in the dotfiles directory. Changes are immediately reflected since they're symlinked.

```bash
# Edit the file in dotfiles
vim ~/Work/dotfiles/zsh/.zprofile

# Changes are instantly available in ~/.zprofile
```

### Removing a Package

```bash
cd ~/Work/dotfiles
stow -D <package-name>
```

This removes the symlinks but keeps the files in the dotfiles directory.

### Restowing (after updates)

If you've modified the package structure or pulled updates:

```bash
cd ~/Work/dotfiles
stow -R <package-name>
```

Or use the Makefile:
```bash
make restow
```

## Nested .config Directories

GNU Stow handles nested `.config/` directories intelligently:

- If `~/.config/` exists, Stow merges the subdirectories
- Only the specific subdirectory (e.g., `aerospace/`) is symlinked
- Other `.config/` contents remain untouched

**Example:**
```
~/.config/
├── aerospace/ -> ~/Work/dotfiles/aerospace/.config/aerospace/
└── other-app/ (not managed by dotfiles)
```

## Troubleshooting

### Conflicts

If Stow reports conflicts, you have existing files at the target location:

```bash
# Backup existing file
mv ~/.zprofile ~/.zprofile.backup

# Try stowing again
stow zsh
```

### Verify Symlinks

Check if a file is properly symlinked:

```bash
ls -la ~/.zprofile
# Should show: .zprofile -> /Users/meladsamuel/Work/dotfiles/zsh/.zprofile
```

### Dry Run

Test what Stow will do without making changes:

```bash
cd ~/Work/dotfiles
stow -n -v zsh
```

This shows what symlinks would be created without actually creating them.

### Permission Issues

If you encounter permission errors:

```bash
# Make sure you own the target directories
ls -la ~ | grep .config

# Fix permissions if needed
sudo chown -R $USER:staff ~/.config
```

## Common Tasks

### Update Git User Info

Edit `git/.gitconfig`:
```bash
vim git/.gitconfig
```

Change the `[user]` section:
```ini
[user]
    name = Your Name
    email = your.email@example.com
```

Since it's symlinked, changes take effect immediately.

### Add New Shell Aliases

Edit `zsh/.zprofile` or create `zsh/.zshrc`:
```bash
vim zsh/.zprofile
```

Add your aliases, then reload:
```bash
source ~/.zprofile
```

### Sync to a New Machine

1. Clone the repository:
   ```bash
   git clone <your-repo-url> ~/Work/dotfiles
   cd ~/Work/dotfiles
   ```

2. Install GNU Stow:
   ```bash
   brew install stow
   ```

3. Run the installation script:
   ```bash
   ./install.sh
   ```

4. Update Git config with your info:
   ```bash
   vim git/.gitconfig
   ```

## Directory Structure

```
dotfiles/
├── README.md                    # This file
├── install.sh                   # Installation script
├── Makefile                     # Convenience commands
├── .gitignore                   # Git exclusions
├── .stow-local-ignore          # Stow exclusions
│
├── zsh/
│   └── .zprofile               # Shell configuration
│
├── git/
│   ├── .gitconfig              # Git configuration
│   └── .gitignore_global       # Global Git ignores
│
├── aerospace/
│   └── .config/
│       └── aerospace/
│           └── aerospace.toml  # Window manager config
│
├── vscode/
│   └── Library/
│       └── Application Support/
│           └── Code/
│               └── User/
│                   ├── settings.json
│                   └── snippets/
│
└── claude/
    ├── .claude.json            # Claude Code config
    └── .claude/                # Config directory
```

## Additional Resources

- [GNU Stow Manual](https://www.gnu.org/software/stow/manual/stow.html)
- [Using GNU Stow to Manage Dotfiles](https://brandon.invergo.net/news/2012-05-26-using-gnu-stow-to-manage-your-dotfiles.html)
- [AeroSpace Window Manager](https://github.com/nikitabobko/AeroSpace)

## Tips

1. **Commit often**: Make small, atomic commits when you change configurations
2. **Add comments**: Document why you made specific configuration choices
3. **Test before committing**: Make sure your changes work before pushing
4. **Use branches**: Create branches for experimental configurations
5. **Keep it simple**: Don't over-engineer - only add configs you actually use

## License

MIT
