# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# DEPENDENCIES
#   spinbar
#
# SYNOPSIS
#   __fish_spin [OPTIONS...] -- COMMAND [ARGS...]
#
# DESCRIPTION
#   Runs COMMAND behind a spinner if spinbar is installed and stderr is a
#   terminal, and runs it directly otherwise. Either way COMMAND's output and
#   exit status are its own, so callers need no other check.
#
#   spinbar can only start programs, so a COMMAND that is a fish function or
#   builtin is run directly too.
#
#   Use it for quiet commands. spinbar holds output back until COMMAND ends,
#   which hides prompts and any progress COMMAND shows itself.
#
# ARGUMENTS
#   OPTIONS  Options for `spinbar run`, such as --title, --success and
#            --error. Ignored when COMMAND is run directly
#   COMMAND  Command to run
#
# EXIT STATUS
#   COMMAND's own exit status, or:
#   2  Usage error: no `--`, or no COMMAND after it
#
# EXAMPLE
#   __fish_spin --title "Fetching" -- git fetch --quiet
function __fish_spin
    set -l split (contains -i -- -- $argv)
    if test -z "$split"; or test $split -eq (count $argv)
        echo "usage: __fish_spin [OPTIONS...] -- COMMAND [ARGS...]" >&2
        return 2
    end
    set -l cmd $argv[(math $split + 1)..]

    if type -q spinbar; and isatty stderr; and not functions -q -- $cmd[1]; and not builtin -q -- $cmd[1]
        command spinbar run $argv
    else
        $cmd
    end
end
