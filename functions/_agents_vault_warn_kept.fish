# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# SYNOPSIS
#   _agents_vault_warn_kept [LINE]...
#
# DESCRIPTION
#   Reports the files a merge into the vault saved under a second name. Takes
#   the output lines of _agents_repo_ensure_symlink or _agents_repo_merge_dir
#   and prints the "→ Kept both versions of ..." ones to stderr as warnings,
#   at every verbosity: two versions of a memory file need a person to look.
#
# ARGUMENTS
#   LINE  Output lines to pick the warnings from; other lines are ignored
#
# EXIT STATUS
#   0  Always
#
# EXAMPLE
#   _agents_vault_warn_kept $link_msg
function _agents_vault_warn_kept
    __fish_palette
    for line in (string match -- '→ Kept both versions of *' $argv)
        echo "$c_warn$line$c_reset" >&2
    end
    return 0
end
