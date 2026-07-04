#!/usr/bin/env nu

def main [
    --width (-w): string = "80%"              # Popup width
    --height (-h): string = "70%"             # Popup height
    --session_name (-S): string = "popup"     # Tmux session name
    --title (-T): string = "Terminal"         # Popup window title
] {
    let current_session_name = (tmux display-message -p -F "#{session_name}" | str trim)

    if $session_name == $current_session_name {
        tmux detach-client
    } else {
        let current_path = (tmux display-message -p -F "#{pane_current_path}" | str trim)

        let popup_command = (
            'if tmux has-session -t "' + $session_name + '" 2>/dev/null; ' +
            'then tmux attach -t "' + $session_name + '"; ' +
            'else tmux new -s "' + $session_name + '" nu; ' +
            'fi'
        )

        tmux popup -d $current_path -w $width -h $height -T $title -E $popup_command
    }
}
