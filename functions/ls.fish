# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# CATEGORY
#   01-file-and-directory
#
# COMPONENT
#   aliases/filesystem
#
# DEPENDENCIES
#   eza, lsd
#
# CLASSIFICATION
#   bypasses-shadow(ls)
#
# SYNOPSIS
#   ls [args...]
#
# DESCRIPTION
#   Lists all files in long format with icons and hyperlinks. With eza, also
#   shows a header row, octal permissions, Git status, extended attributes,
#   and line counts (eza 0.23.5+), with gradient size coloring. Falls back to
#   lsd, then to system ls.
#
#   Scripts and other non-interactive shells get system ls unchanged, so its
#   output can be parsed and it never reads the script's stdin.
#
# ARGUMENTS
#   args...  Arguments forwarded to the listing command
#
# EXAMPLE
#   ls ~/projects
#   ls
#   ls -a ~/projects
function ls --description 'List all files'
    # Opinionated guard (C1): fall back to bare command ls when disabled.
    if not status is-interactive; or not __fish_config_op_enabled (status current-function)
        command ls $argv
        return $status
    end

    if which eza >/dev/null 2>&1
        # Probe once per session: eza before 0.23.5 has no --loc and rejects
        # a value on --hyperlink, and an unknown flag aborts the whole listing.
        if not set -q __ls_eza_flags
            set -g __ls_eza_flags
            if eza --hyperlink=auto -d / >/dev/null 2>&1
                set -a __ls_eza_flags --hyperlink=auto
            else
                set -a __ls_eza_flags --hyperlink
            end
            if eza --loc=lines -d / >/dev/null 2>&1
                set -a __ls_eza_flags --loc=lines
            end
        end

        # Given no path, eza reads the names to list from stdin when that is
        # not a terminal, as inside a read loop. Name the directory instead.
        if not isatty stdin
            set -l no_path 1
            set -l is_value 0
            for i in (seq (count $argv))
                set -l after_option $is_value
                set is_value 0
                if test $after_option -eq 1; and not string match -q -- '-*' $argv[$i]
                    continue
                else if test "$argv[$i]" = --
                    set -q argv[(math $i + 1)]; and set no_path 0
                    break
                else if string match -rq '^(--(level|width|ignore-glob|sort|time|time-style|colou?r|colou?r-scale|colou?r-scale-mode|icons|hyperlink|absolute|classify)|-[^-LwIstF]*[LwIstF])$' -- $argv[$i]
                    # A word after this option is its value, not a path. Some
                    # of the values are optional, so another option may follow.
                    set is_value 1
                else if string match -rq '^(--stdin$|[^-]|-?$)' -- $argv[$i]
                    set no_path 0
                    break
                end
            end
            if test $no_path -eq 1
                # -- keeps a trailing --icons from taking the . as its value.
                contains -- -- $argv; or set -a argv --
                set -a argv .
            end
        end

        eza --long --all --icons --color=auto --color-scale=all --color-scale-mode=gradient --git --extended --octal-permissions --header $__ls_eza_flags $argv

    else if which lsd >/dev/null 2>&1
        lsd -l -a --hyperlink=auto $argv
    else
        command ls --color=auto $argv
    end
end
