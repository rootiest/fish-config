# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later
#
#          ╭──────────────────────────────────────────────────────────╮
#          │                bash-compatible export                    │
#          ╰──────────────────────────────────────────────────────────╯
#
# Lives in conf.d, not functions/, for the same reason as conf.d/help.fish:
# fish 4.x embeds its stock export in the binary, and a functions/export.fish
# autoload shadow would hide it for good. Copied here at startup, before the
# wrapper exists, the stock export stays reachable as __original_export for
# the disabled guard and for callers that want stock behavior.

#   ──────── Backup ────────
if not functions -q __original_export
    functions -c export __original_export
end

#   ──────── Wrapper ────────

# COMPONENT
#    aliases/shell-tools
#
# SYNOPSIS
#    export [-n] [name[=value] ...]
#    export -p
#
# DESCRIPTION
#    Bash-compatible export. Like fish's stock export, each name=value sets
#    a global exported variable, and a bare name exports the variable as it
#    already is. On top of that it accepts bash's flags: -p (or no
#    arguments) lists the exported variables, -n removes the export
#    property, and -f reports that fish cannot export functions.
#
#    A list variable spliced into a value, as in export PATH=$PATH:/new,
#    reaches export as one name=... argument per list element. Consecutive
#    arguments for the same name are gathered back into one value, so the
#    whole list is kept instead of only its last element. Colon-separated
#    values of *PATH variables become fish lists, as fish does for every
#    path variable.
#
#    Values are taken literally: nothing in them is expanded or run.
#
# ARGUMENTS
#    name=value  Set name to value and export it
#    name        Export name with its current value
#    -n          Remove the export property; with =value, also set the value
#    -p          List the exported variables
#    -f          Export functions (not supported in fish; exits 2)
#    -h, --help  Show this help
#
# EXIT STATUS
#    0  Every variable was set or exported
#    1  A name was not a valid variable name, or set refused it
#    2  Unknown option, or -f
#
# EXAMPLE
#    export EDITOR=nvim PAGER=less
#    export PATH=$PATH:$HOME/.local/bin
#    export -n DEBUG
#    export -p
#
# NOTES
#    With C1 shell-tools off, export is fish's stock export, unchanged.
#    Functions that need stock behavior whatever the toggle call
#    __original_export, or set -gx directly.
function export --description 'Set env variables, with bash export flags'
    # Opinionated guard (C1): fall back to the stock export when disabled.
    if not __fish_config_op_enabled (status current-function)
        __original_export $argv
        return $status
    end

    __fish_help_header (status current-function) $argv; and return 0

    argparse h/help p n f -- $argv
    or return

    if set -q _flag_f
        __fish_palette
        echo "$c_err""export: -f: fish cannot export functions$c_reset" >&2
        return 2
    end

    if set -q _flag_p; or not set -q argv[1]
        set -x
        return 0
    end

    set -l failed 0
    set -l i 1
    set -l total (count $argv)
    while test $i -le $total
        set -l kv (string split -m 1 = -- $argv[$i])
        set -l name $kv[1]
        set i (math $i + 1)

        if not string match -qr '^[A-Za-z_][A-Za-z0-9_]*$' -- $name
            __fish_palette
            echo "$c_err""export: '$name': not a valid variable name$c_reset" >&2
            set failed 1
            continue
        end

        # Bare name: export (or un-export) the current value.
        if not set -q kv[2]
            if set -q _flag_n
                set -q $name; and set -gu $name $$name
            else
                set -gx $name $$name
            end
            or set failed 1
            continue
        end

        # name=$list arrives as one name=... per element: gather the run
        # back into one value.
        set -l value $kv[2]
        while test $i -le $total
            set -l next (string split -m 1 = -- $argv[$i])
            set -q next[2]; and test "$next[1]" = "$name"; or break
            set -a value $next[2]
            set i (math $i + 1)
        end

        # For a *PATH name, the text around the list ($PATH in ":/x" or
        # "/y:") was copied onto every element. Take the run's common prefix
        # and suffix, cut back to colon boundaries so elements that share a
        # stem (/usr/bin, /usr/local/bin) keep it, and rebuild the one
        # colon-joined value bash would have seen.
        if set -q value[2]; and string match -q '*PATH' -- $name
            set -l pre $value[1]
            set -l suf $value[1]
            set -l shortest (string length -- $value[1])
            for v in $value[2..]
                set -l len (string length -- $v)
                test $len -lt $shortest; and set shortest $len
                while test -n "$pre"; and test (string sub -l (string length -- "$pre") -- $v) != "$pre"
                    set pre (string sub -e -1 -- $pre)
                end
                while test -n "$suf"; and test (string sub -s -(string length -- "$suf") -- $v) != "$suf"
                    set suf (string sub -s 2 -- $suf)
                end
            end
            set pre (string match -r '^.*:' -- $pre)
            set suf (string match -r ':.*$' -- $suf)
            set -l lp (string length -- "$pre")
            set -l ls (string length -- "$suf")
            if test (math $lp + $ls) -le $shortest
                set -l middles
                for v in $value
                    set -a middles (string sub -s (math $lp + 1) -l (math (string length -- $v) - $lp - $ls) -- $v)
                end
                set value "$pre"(string join : -- $middles)"$suf"
            end
        end

        if set -q _flag_n
            set -gu $name $value
        else
            set -gx $name $value
        end
        or set failed 1
    end
    test $failed -eq 0
end
