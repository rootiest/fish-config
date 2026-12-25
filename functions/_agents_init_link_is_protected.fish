# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# SYNOPSIS
#   _agents_init_link_is_protected <root> <path>
#
# DESCRIPTION
#   Decides whether an instruction-file symlink (a CLAUDE.md that points at
#   AGENTS.md, say) belongs to the project and must be neither removed nor
#   repointed. The counterpart of _agents_init_path_is_protected, which
#   answers the same question for real files.
#
#   A symlink is protected when both are true:
#     - it is tracked in git's index at <root>, staged or committed.
#     - it does not point into an AGENTS/ directory. One that does is a link
#       agents-init made itself, committed by accident or by an old layout.
#
# ARGUMENTS
#   root  Absolute path to the project root (may or may not be a git repo)
#   path  Absolute path to the symlink being considered
#
# EXIT STATUS
#   0  Protected -- leave this symlink alone
#   1  Not protected, or not a symlink
#
# EXAMPLE
#   _agents_init_link_is_protected /path/to/project /path/to/project/CLAUDE.md
function _agents_init_link_is_protected --argument-names root path
    test -n "$root" -a -n "$path"; or return 1
    test -L "$path"; or return 1
    string match -qr '(^|/)AGENTS/' -- (readlink "$path"); and return 1
    git -C "$root" --literal-pathspecs ls-files --error-unmatch -- "$path" >/dev/null 2>&1
end
