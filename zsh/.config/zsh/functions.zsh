# Zsh Functions
# ==============

# =============================================================================
# FZF-Powered Functions
# =============================================================================

# Interactive file search and open in editor
fv() {
  local file
  file=$(fzf --preview 'bat --style=numbers --color=always {} 2>/dev/null || cat {}') && ${EDITOR:-vim} "$file"
}

# Interactive git branch checkout
fgb() {
  local branches branch
  branches=$(git branch -a) &&
  branch=$(echo "$branches" | fzf +s +m -e) &&
  git checkout $(echo "$branch" | sed "s/.* //" | sed "s#remotes/[^/]*/##")
}

# Interactive git commit browser
fgc() {
  local commits commit
  commits=$(git log --color=always --pretty=oneline --abbrev-commit --reverse) &&
  commit=$(echo "$commits" | fzf --ansi --no-sort --reverse --tiebreak=index) &&
  echo -n $(echo "$commit" | sed "s/ .*//") | pbcopy
}

# Interactive process kill
fkill() {
  local pid
  pid=$(ps -ef | sed 1d | fzf -m | awk '{print $2}')
  if [ "x$pid" != "x" ]; then
    echo "$pid" | xargs kill -"${1:-9}"
  fi
}

# Interactive directory navigation with preview
fd() {
  local dir
  dir=$(find ${1:-.} -path '*/\.*' -prune -o -type d -print 2> /dev/null | fzf +m --preview 'ls -1 --color=always {}') &&
  cd "$dir"
}

# =============================================================================
# Tmux
# =============================================================================

# If we're already inside a tmux session, load an extra config that switches
# the new (nested) session's prefix to C-a so it doesn't collide with the
# outer session's C-b.
tmux() {
    if [[ -n "$TMUX" ]]; then
        command tmux -f "$HOME/.config/tmux/tmux.conf" -f "$HOME/.config/tmux/tmux.nested.conf" "$@"
    else
        command tmux "$@"
    fi
}

# =============================================================================
# Utility Functions
# =============================================================================

# Create directory and cd into it
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Extract various archive formats
extract() {
    if [[ -f $1 ]]; then
        case $1 in
            *.tar.bz2)   tar xjf $1     ;;
            *.tar.gz)    tar xzf $1     ;;
            *.bz2)       bunzip2 $1     ;;
            *.rar)       unrar e $1     ;;
            *.gz)        gunzip $1      ;;
            *.tar)       tar xf $1      ;;
            *.tbz2)      tar xjf $1     ;;
            *.tgz)       tar xzf $1     ;;
            *.zip)       unzip $1       ;;
            *.Z)         uncompress $1  ;;
            *.7z)        7z x $1        ;;
            *)           echo "'$1' cannot be extracted via extract()" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

# Find and kill process by name
kill_process() {
    if [[ -z "$1" ]]; then
        echo "Usage: kill_process <process_name>"
        return 1
    fi

    local pids=$(pgrep -f "$1")
    if [[ -n "$pids" ]]; then
        echo "Found processes:"
        ps -p $pids -o pid,ppid,cmd
        echo "Kill these processes? (y/N)"
        read -q && kill $pids
    else
        echo "No processes found matching '$1'"
    fi
}

# Show disk usage of current directory
disk_usage() {
    if command -v dust &> /dev/null; then
        dust
    elif command -v ncdu &> /dev/null; then
        ncdu
    else
        du -sh * | sort -hr
    fi
}
