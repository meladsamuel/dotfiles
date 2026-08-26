#!/usr/bin/env bash
# Copy stdin to the clipboard via an OSC 52 escape sequence, written to the
# pane's own tty. tmux (with `allow-passthrough on` and `set-clipboard on`)
# forwards it to the real terminal, so this works over SSH and through
# nested tmux sessions without xclip/wl-copy or a local X/Wayland display.
set -euo pipefail

# Stay under terminals' OSC 52 payload limits (many cap around 100000 bytes).
max_length=100000

data="$(base64 | tr -d '\n')"
[ "${#data}" -le "$max_length" ] || exit 0

esc=$'\033'
bel=$'\007'
payload="${esc}]52;c;${data}${bel}"

if [ -n "${TMUX:-}" ]; then
    printf '%s' "${esc}Ptmux;${esc}${payload}${esc}\\" >/dev/tty
else
    printf '%s' "${payload}" >/dev/tty
fi
