# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# SYNOPSIS
#   __ssh_classify [ssh-args...]
#
# DESCRIPTION
#   Reads an ssh argument list the way OpenSSH does and prints one word
#   saying what kind of invocation it is, so the ssh wrapper can decide
#   between kitten ssh and the system ssh:
#
#     help   -h or --help in the option section (before the destination),
#            or no arguments at all
#     login  an interactive login: a destination, no remote command, and
#            no option that makes the session non-interactive
#     plain  anything else: a remote command after the destination, one
#            of -N -f -n -T -s -G -V -W -O -Q, or options with no
#            destination (ssh -V, ssh -Q cipher)
#
#   Options that take a value (-p 22, -p22, -vp 22, -o Key=val) are
#   consumed with their value so the value is never mistaken for the
#   destination. -- ends the options. Everything after the destination
#   belongs to the remote command, so `ssh host ls -h` is plain, not help.
#
# ARGUMENTS
#   ssh-args...  The arguments the ssh wrapper received
#
# RETURNS
#   One of help, login or plain on stdout.
#
# EXIT STATUS
#   0  always
#
# EXAMPLE
#   __ssh_classify -p 2222 user@host        # login
#   __ssh_classify user@host uptime         # plain
#   __ssh_classify --help                   # help
function __ssh_classify
    # OpenSSH option letters that take a value.
    set -l with_value B b c D E e F I i J L l m O o P p Q R S W w
    # Letters that make a session non-interactive, or are not sessions.
    set -l non_interactive N f n T s G V W O Q

    set -l plain 0
    set -l i 1
    set -l n (count $argv)
    while test $i -le $n
        set -l arg $argv[$i]
        set i (math $i + 1)

        if test "$arg" = --
            # The next word is the destination.
            if test $i -gt $n
                echo plain
                return 0
            end
            set arg $argv[$i]
            set i (math $i + 1)
        else if contains -- $arg -h --help
            echo help
            return 0
        else if string match -qr -- '^-.' $arg
            # A cluster of single-letter options, e.g. -vvA or -p2222.
            set -l letters (string split '' -- (string sub -s 2 -- $arg))
            set -l k 1
            while test $k -le (count $letters)
                set -l letter $letters[$k]
                contains -- $letter $non_interactive; and set plain 1
                if contains -- $letter $with_value
                    # The rest of the cluster is the value; if there is no
                    # rest, the next argument is.
                    test $k -eq (count $letters); and set i (math $i + 1)
                    break
                end
                set k (math $k + 1)
            end
            continue
        end

        # $arg is the destination. Anything left is the remote command.
        if test $i -le $n; or test $plain -eq 1
            echo plain
        else
            echo login
        end
        return 0
    end

    # No arguments: ssh would just print its usage. Options with no
    # destination (-V, -Q cipher) are ssh's business.
    if test $n -eq 0
        echo help
    else
        echo plain
    end
    return 0
end
