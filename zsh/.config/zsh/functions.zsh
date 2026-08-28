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

# =============================================================================
# RTL / BiDi Text (Ghostty has no native BiDi support)
# =============================================================================

# View RTL (Arabic/Hebrew) text in correct visual order.
# Usage: rtl file.txt   or   some-command | rtl
rtl() {
    fribidi --nopad "$@"
}

# Page through an RTL file with correct ordering
rless() {
    fribidi "$@" | less -FRX
}

# =============================================================================
# Nested tmux
# =============================================================================

# Running plain `tmux` inside a session starts/attaches a child session on a
# separate socket. tmux.conf detects the nesting and gives the child C-a as
# prefix (the outer session keeps C-b). Any other invocation passes through.
tmux() {
    if [[ -n "$TMUX" && $# -eq 0 ]]; then
        command tmux -L sub new-session -A -s sub
    else
        command tmux "$@"
    fi
}

# =============================================================================
# SSH inside tmux
# =============================================================================

# Hide the local tmux status bar for the duration of an SSH session, so it
# doesn't double up with the remote server's own tmux status line (which
# marks itself with a server icon, see tmux.conf's SSH_TTY block). Scoped to
# the current session (not -g) so other local sessions are unaffected.
ssh() {
    if [[ -n "$TMUX" ]]; then
        command tmux set-option status off
        command ssh "$@"
        local ret=$?
        command tmux set-option status on
        return $ret
    else
        command ssh "$@"
    fi
}
