# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# CLASSIFICATION
#   bypasses-shadow(grep)
#
# SYNOPSIS
#   __kitty_logging_watchers
#
# DESCRIPTION
#   Prints the line number of each active watcher directive in the top-level
#   kitty.conf that logs scrollback. A watcher counts when it is the fish-config
#   watcher under either of its names, or when its file reads
#   SCROLLBACK_HISTORY_DIR, as the watcher.py that older kitty configs shipped
#   does. Kitty runs any number of watchers, so every other one is left out.
#   Used to avoid double-capture on install, to suppress the setup reminder and
#   to inform status.
#
# RETURNS
#   Matching line numbers, one per line
#
# EXIT STATUS
#   0  At least one scrollback watcher is active
#   1  None found, or kitty.conf does not exist
#
# EXAMPLE
#   set -l lines (__kitty_logging_watchers)
function __kitty_logging_watchers --description 'Line numbers of active kitty.conf watchers that log scrollback'
    set -l dir (__kitty_logging_dir)
    set -l conf $dir/kitty.conf
    test -f $conf; or return 1

    set -l found 1
    for entry in (command grep -nE '^[[:space:]]*watcher[[:space:]]' $conf)
        set -l line (string split -m 1 : -- $entry)
        set -l file (string replace -r '^\s*watcher\s+' '' -- $line[2] | string trim)
        # Like Kitty: ~ is the home directory, and a relative path starts at the
        # config directory.
        if string match -q '~/*' -- $file
            set file $HOME/(string sub -s 3 -- $file)
        else if not string match -q '/*' -- $file
            set file $dir/$file
        end
        if contains -- (path basename -- $file) fish-config-watcher.py kitty-fish-config-watcher.py
            or command grep -qsF SCROLLBACK_HISTORY_DIR -- $file
            echo $line[1]
            set found 0
        end
    end
    return $found
end
