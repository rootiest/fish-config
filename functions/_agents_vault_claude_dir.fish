# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# SYNOPSIS
#   _agents_vault_claude_dir <path>
#
# DESCRIPTION
#   Prints the name of the directory under ~/.claude/projects that Claude
#   Code keeps for the project at <path>: the absolute path with every
#   character outside [a-zA-Z0-9] replaced by a dash. This is the only place
#   that rule is written down; agents-vault links the wrong directory, and
#   backs up nothing, as soon as its idea of the name differs from Claude's.
#
#   Claude counts UTF-16 code units, so a character beyond U+FFFF (an emoji)
#   becomes two dashes.
#
# ARGUMENTS
#   path  Absolute path to the project directory
#
# EXIT STATUS
#   0  Name printed
#   1  No path given
#
# RETURNS
#   The directory name, one line on stdout.
#
# EXAMPLE
#   _agents_vault_claude_dir /home/u/projects/qmk_firmware
#
# NOTES
#   Claude shortens a name of more than 200 characters and appends a hash.
#   That form is not reproduced here, so memory of a project with such a long
#   path is not linked.
function _agents_vault_claude_dir --argument-names path
    test -n "$path"; or return 1
    string replace -ra '[\x{10000}-\x{10FFFF}]' -- -- "$path" | string replace -ra '[^a-zA-Z0-9]' -
end
