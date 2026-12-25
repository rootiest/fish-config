# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# COMPONENT
#   overrides/environment
#
# SYNOPSIS
#   __fish_config_tool_home <variable> <xdg_path> <default_path>
#
# DESCRIPTION
#   Exports a tool's home variable (CARGO_HOME, GNUPGHOME, ...) as its XDG
#   path, unless that would hide data the tool already keeps in its own
#   default location. In order:
#
#     the variable has some other value   left alone
#     xdg_path exists                     exported
#     default_path exists                 unset, so the tool finds its data
#     neither exists                      exported, unless the C3 environment
#                                         sub-category is off
#
#   A value equal to xdg_path may come from an older parent shell, so it is
#   decided again rather than trusted.
#
# ARGUMENTS
#   variable      Name of the environment variable
#   xdg_path      The path this config prefers
#   default_path  Where the tool looks when the variable is unset
#
# EXIT STATUS
#   0  Always
function __fish_config_tool_home --description 'Export a tool home without hiding existing data' \
    --argument-names variable xdg_path default_path
    if set -q $variable; and test "$$variable" != "$xdg_path"
        return 0
    end

    if test -e "$xdg_path"
        set -gx $variable $xdg_path
    else if test -e "$default_path"
        set -eg $variable
    else if __fish_config_op_enabled (status current-function)
        set -gx $variable $xdg_path
    end
    return 0
end
