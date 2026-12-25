# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# CATEGORY
#   14-miscellaneous
#
# DEPENDENCIES
#   tmux
#
# SYNOPSIS
#   tmux-clean
#
# DESCRIPTION
#   Kills all detached tmux sessions. A session that any client is attached
#   to keeps running, however many clients it has.
#
# EXIT STATUS
#   0  Detached sessions killed, or none found
#   1  tmux is not installed
#   2  Unexpected argument (takes none)
#
# EXAMPLE
#   tmux-clean
function tmux-clean --description 'Kill all detached tmux sessions'
    __fish_help_header (status current-function) $argv; and return 0
    __fish_no_args (status current-function) $argv; or return

    if not type -q tmux
        __fish_palette
        echo "$c_err"'tmux-clean: tmux is not installed'"$c_reset" >&2
        return 1
    end

    # session_attached counts clients, so anything but 0 is in use. It comes
    # first because a name may contain spaces.
    set -l sessions (tmux list-sessions -F '#{session_attached} #{session_id} #{session_name}' | string match -r '^0 .*')

    if set -q sessions[1]
        for session in $sessions
            set -l fields (string split -m2 ' ' -- $session)
            echo "Stopping session: $fields[3]"
            # By id: -t with a name also matches prefixes and patterns.
            tmux kill-session -t "$fields[2]"
        end
        echo "Clean-up complete."
    else
        echo "No detached sessions to clean."
    end
end
