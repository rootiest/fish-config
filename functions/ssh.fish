# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# CATEGORY
#   08-terminal-management
#
# COMPONENT
#   aliases/network
#
# DEPENDENCIES
#   kitten, __ssh_classify, __ssh_help
#
# CLASSIFICATION
#   bypasses-shadow(ssh), network
#
# SYNOPSIS
#   ssh [options] destination [command [argument ...]]
#   ssh -h | --help
#
# DESCRIPTION
#   Runs interactive logins through kitten ssh inside Kitty, for its
#   terminal integration (terminfo on the far side, shell integration,
#   connection reuse, clipboard). Everything else goes to the system ssh
#   unchanged, because kitten ssh only suits a login on a terminal:
#
#     - a remote command:          ssh host uptime
#     - a non-interactive option:  -N -f -n -T -s -G -V -W -O -Q
#     - stdin that is not a terminal (piped or redirected)
#     - a terminal other than Kitty, or no kitten installed
#
#   -h or --help before the destination prints this page, followed by
#   OpenSSH's own usage. After the destination they belong to the remote
#   command (ssh host ls -h). Run bare, ssh prints the same page on stderr
#   and returns 255, as OpenSSH does.
#
# ARGUMENTS
#   options      Any OpenSSH option
#   destination  [user@]host, or ssh://[user@]host[:port]
#   command      Run on the remote host instead of a login shell
#
# EXIT STATUS
#   0    -h or --help
#   255  No destination given, or an ssh connection error
#   *    Otherwise, the status of kitten ssh or ssh
#
# EXAMPLE
#   ssh user@host               # kitten ssh in Kitty
#   ssh user@host df -h         # system ssh: remote command
#   ssh -N -L 8080:localhost:80 user@host   # system ssh: tunnel only
function ssh --description 'ssh, through kitten ssh for interactive logins in Kitty'
    # Opinionated guard (C1): fall back to bare command ssh when disabled.
    if not __fish_config_op_enabled (status current-function)
        command ssh $argv
        return $status
    end

    switch (__ssh_classify $argv)
        case help
            if set -q argv[1]
                __ssh_help
                return 0
            end
            __ssh_help >&2
            return 255
        case login
            # kitten may be absent even when TERM says Kitty (containers,
            # sudo -i, nested shells), and it refuses piped stdin.
            if test "$TERM" = xterm-kitty; and type -q kitten; and isatty stdin
                kitten ssh $argv
                return $status
            end
    end
    command ssh $argv
end
