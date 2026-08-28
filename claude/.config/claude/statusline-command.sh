#!/bin/bash
# Claude Code statusline: vim mode, model, context usage, and 5-hour/weekly
# rate-limit usage with the 5-hour window's reset time.
# The built-in "-- INSERT --" text is suppressed via "hideVimModeIndicator"
# in settings.json since the mode is rendered here.

input=$(cat)

model=$(echo "$input" | jq -r '.model.display_name // "Claude"')
used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
five_hour=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
five_hour_reset=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
seven_day=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
seven_day_reset=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')
vim_mode=$(echo "$input" | jq -r '.vim.mode // empty')

RESET=$'\033[0m'
DIM=$'\033[2m'

# ansi <color-name> — bright ANSI escape for a color name
ansi() {
  case "$1" in
    red) echo $'\033[91m' ;;
    green) echo $'\033[92m' ;;
    yellow) echo $'\033[93m' ;;
    blue) echo $'\033[94m' ;;
    magenta) echo $'\033[95m' ;;
  esac
}

# pct_color <int 0-100> — color name for a usage percentage
pct_color() {
  if [ "$1" -ge 80 ]; then
    echo "red"
  elif [ "$1" -ge 50 ]; then
    echo "yellow"
  else
    echo "green"
  fi
}

# segment <label> <percentage> [suffix] — set $seg to one colored usage segment
segment() {
  local label=$1 pct=${2%.*} suffix=$3
  if [ -n "$pct" ]; then
    seg="$(ansi "$(pct_color "$pct")")${label} ${pct}%${suffix}${RESET}"
  else
    seg="${DIM}${label} --${RESET}"
  fi
}

# Vim mode: Nerd Font vim icon (U+E62B, as UTF-8 bytes) colored by mode —
# blue NORMAL, green INSERT, magenta VISUAL/VISUAL LINE
vim_icon=$(printf '\356\230\253')
case "$vim_mode" in
  NORMAL)         mode="$(ansi blue)${vim_icon}${RESET} " ;;
  INSERT)         mode="$(ansi green)${vim_icon}${RESET} " ;;
  VISUAL*)        mode="$(ansi magenta)${vim_icon}${RESET} " ;;
  *)              mode="" ;;
esac

status="${mode}${model}"

segment "ctx" "$used"
status="${status} ${DIM}│${RESET} ${seg}"

# reset_time <epoch> [format] — local reset time as e.g. "3:05PM"; the weekly
# window can reset days out, so its format prepends the weekday ("Tue 3:05PM")
reset_time() {
  # %l pads the hour with a space; strip it, then turn the & placeholder
  # separating weekday and time back into a real space
  date -r "$1" +"${2:-%l:%M%p}" | tr -d ' ' | tr '&' ' '
}

# Rate limit segments appear only for Claude.ai subscriptions, after the
# first API response in the session. Each segment includes the local time
# its window resets.
if [ -n "$five_hour" ]; then
  reset_suffix=""
  if [ -n "$five_hour_reset" ]; then
    reset_suffix=" ↻ $(reset_time "$five_hour_reset")"
  fi
  segment "5h" "$five_hour" "$reset_suffix"
  status="${status} ${DIM}│${RESET} ${seg}"
fi
if [ -n "$seven_day" ]; then
  reset_suffix=""
  if [ -n "$seven_day_reset" ]; then
    reset_suffix=" ↻ $(reset_time "$seven_day_reset" "%a&%l:%M%p")"
  fi
  segment "wk" "$seven_day" "$reset_suffix"
  status="${status} ${DIM}│${RESET} ${seg}"
fi

printf "%b" "$status"
