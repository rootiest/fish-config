# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# CLASSIFICATION
#   bypasses-shadow(grep)
#
# SYNOPSIS
#   __kitty_logging_conflicts
#
# DESCRIPTION
#   Prints the line number of each active watcher directive in the top-level
#   kitty.conf that would log scrollback a second time next to the managed
#   watcher. A watcher counts when it is the fish-config watcher under either of
#   its names, or when its file reads SCROLLBACK_HISTORY_DIR, as the watcher.py
#   that older kitty configs shipped does. Kitty runs any number of watchers, so
#   every other one is left out.
#
# RETURNS
#   Matching line numbers, one per line
#
# EXIT STATUS
#   0  At least one conflicting watcher was found
#   1  None found, or kitty.conf does not exist
#
# EXAMPLE
#   set -l lines (__kitty_logging_conflicts)
function __kitty_logging_conflicts --description 'Line numbers of kitty.conf watchers that duplicate scrollback logging'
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
