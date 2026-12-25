# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# SYNOPSIS
#   _agents_init_main_worktree <root>
#
# DESCRIPTION
#   Prints the path of the main worktree when <root> is a linked one, made by
#   git worktree add. A submodule is not a linked worktree, although its .git
#   is a file too. For worktrees of a bare repository, the path printed is
#   the bare repository itself.
#
# ARGUMENTS
#   root  Absolute path to the root of a git worktree
#
# EXIT STATUS
#   0  <root> is a linked worktree; the main one's path was printed
#   1  <root> is a main worktree, or not in a git repository
#
# RETURNS
#   The main worktree's absolute path, one line on stdout.
#
# EXAMPLE
#   set -l main (_agents_init_main_worktree /path/to/worktree)
function _agents_init_main_worktree --argument-names root
    test -n "$root"; or return 1
    set -l dirs (git -C "$root" rev-parse --path-format=absolute --git-dir --git-common-dir 2>/dev/null)
    test (count $dirs) -eq 2; or return 1
    test "$dirs[1]" != "$dirs[2]"; or return 1
    # git always lists the main worktree first.
    set -l main (git -C "$root" worktree list --porcelain 2>/dev/null | string match -rg '^worktree (.*)')[1]
    test -n "$main"; or return 1
    printf '%s\n' $main
end
