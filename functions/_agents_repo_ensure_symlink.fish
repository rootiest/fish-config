# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# DEPENDENCIES
#   _agents_repo_merge_dir
#
# CLASSIFICATION
#   self-limiting(rm,mkdir), bypasses-shadow(mv)
#
# SYNOPSIS
#   _agents_repo_ensure_symlink <link> <target>
#
# DESCRIPTION
#   Idempotently makes <link> a symlink pointing at the directory <target>.
#
#   Only directories are ever linked. The agent file-editing tools resolve a
#   symlinked directory transparently but refuse to write through a
#   symlinked file, so linking a file would silently break every later edit;
#   a non-directory target is refused outright.
#
#   A missing target is refused rather than linked, because a dangling
#   memory/ symlink makes agent memory writes fail -- strictly worse than
#   having no backup at all.
#
#   When <link> is an existing real directory, its contents are merged into
#   <target> before the directory is replaced by the link, so adopting a
#   populated live directory loses neither side: the copy already in the
#   vault is left as it is, and a live file that differs from it is saved
#   beside it under a timestamped name (see _agents_repo_merge_dir). The
#   directory is only removed once the merge is complete and the link is in
#   place; when any step before that fails, it stays where it was.
#   Several launches may do this at the same time without losing a file.
#
# ARGUMENTS
#   link    Path that should become the symlink
#   target  Existing directory the link should point at
#
# EXIT STATUS
#   0  Link is correct (created, repinned, or already right)
#   1  Refused (non-directory target, missing target, non-directory link) or
#      a copy, remove, or link operation failed
#
# RETURNS
#   When something changed, a "→ Linked ..." line on stdout, preceded by one
#   "→ Kept both versions of ..." line per live file saved under a second
#   name; nothing at all when the link was already correct.
#
# EXAMPLE
#   _agents_repo_ensure_symlink ~/.claude/projects/-home-u-proj/memory \
#       ~/.local/share/agent-vault/projects/host-user-proj/claude/memory
function _agents_repo_ensure_symlink --argument-names link target
    test -n "$link" -a -n "$target"; or return 1

    if test -e "$target"; and not test -d "$target"
        echo "_agents_repo_ensure_symlink: refusing non-directory target: $target" >&2
        return 1
    end
    if not test -d "$target"
        echo "_agents_repo_ensure_symlink: target does not exist: $target" >&2
        return 1
    end

    set -l aside ""
    if test -L "$link"
        set -l cur (path resolve "$link")
        set -l want (path resolve "$target")
        test "$cur" = "$want"; and return 0
        rm -f "$link"; or return 1
    else if test -d "$link"
        _agents_repo_merge_dir "$link" "$target"; or return 1
        # Set aside rather than removed, so a failing ln can be undone. -T
        # refuses a leftover of that name instead of moving into it.
        set aside "$link.old-$fish_pid"
        command mv -T "$link" "$aside"; or return 1
    else if test -e "$link"
        echo "_agents_repo_ensure_symlink: refusing to replace non-directory: $link" >&2
        return 1
    end

    mkdir -p (path dirname "$link"); or return 1
    # -T: when another launch made the link meanwhile, fail instead of adding
    # a link inside <target>. The result is then the one wanted here.
    if not ln -sT "$target" "$link"
        and test "$(path resolve "$link")" != "$(path resolve "$target")"
        test -n "$aside"; and command mv -T "$aside" "$link"
        return 1
    end
    if test -n "$aside"
        # Merged again for what an agent wrote while the first merge ran.
        # The link is right either way, so a failure only keeps the directory.
        if _agents_repo_merge_dir "$aside" "$target"
            rm -rf "$aside"
        else
            echo "→ Kept both versions of "(path basename "$link")": the other one is $aside"
        end
    end
    echo "→ Linked "(path basename "$link")" → $target"
end
