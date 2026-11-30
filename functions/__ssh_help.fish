# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# CLASSIFICATION
#   bypasses-shadow(ssh)
#
# SYNOPSIS
#   __ssh_help
#
# DESCRIPTION
#   Prints the ssh wrapper's help page: the wrapper's own documentation
#   header (via __fish_help_header), followed by OpenSSH's usage synopsis
#   recoloured with the shared palette, and pointers to the full manuals.
#   OpenSSH has no --help; running it bare is the only way to get its
#   usage, which it prints to stderr with status 255. That text is
#   captured here, so it is never shown raw.
#
# RETURNS
#   The help page on stdout.
#
# EXIT STATUS
#   0  always
#
# EXAMPLE
#   __ssh_help | less -R
function __ssh_help
    __fish_help_header ssh --help

    __fish_palette
    echo ""
    echo "$c_head""OPENSSH USAGE$c_reset"
    if not command -q ssh
        echo "  OpenSSH is not installed."
    else
        # `ssh` bare prints "usage: ssh [...]" on stderr, continuation
        # lines aligned under the first bracket. Swap the 7-column
        # "usage: " prefix for a 2-column indent, keeping that alignment.
        for line in (command ssh 2>&1)
            string match -qr -- '^(usage:| )' $line; or continue
            set line (string replace -r -- '^usage: ' '       ' $line)
            set line "  "(string sub -s 8 -- $line)
            # Argument names (bind_address, destination, ...), but not the
            # command name itself.
            set line (string replace -ra -- '(?<![\w-])(?!ssh\b)([a-z][a-z0-9_]*)' "$c_arg\$1$c_reset" $line)
            # The command name.
            set line (string replace -r -- '^(\s*)ssh\b' "\$1$c_cmd""ssh$c_reset" $line)
            # Flags: -46AaC..., -B, -Q ...
            set line (string replace -ra -- '(?<=\[)(-\w+)' "$c_flag\$1$c_reset" $line)
            echo $line
        end
    end

    echo ""
    echo "$c_head""SEE ALSO$c_reset"
    echo "  $c_cmd""man$c_reset $c_arg""ssh$c_reset            every OpenSSH option, in full"
    echo "  $c_cmd""man$c_reset $c_arg""ssh_config$c_reset     the -o options and ~/.ssh/config keys"
    if type -q kitten
        echo "  $c_cmd""kitten ssh$c_reset $c_flag""--help$c_reset  the kitten's own options"
    end
    return 0
end
