# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# CLASSIFICATION
#   self-limiting(rm,mkdir), bypasses-shadow(cp,mv)
#
# SYNOPSIS
#   _agents_repo_merge_dir <src> <dest>
#
# DESCRIPTION
#   Copies everything in the directory <src> into the directory <dest>
#   without losing either side. An entry <dest> lacks is copied under its own
#   name, an identical one is skipped, and one that differs is copied under a
#   timestamped name beside the original:
#
#     MEMORY.md  →  MEMORY.copy-20260102-030405.md
#
#   Nothing already in <dest> is ever changed, and <src> is only read, so the
#   caller can safely drop <src> after a success and simply retry after a
#   failure. A retry does not pile up copies: a differing entry that an
#   earlier run already saved is recognized and skipped.
#
#   Every copy is made under a name of its own and then moved into place
#   without overwriting. Several runs may therefore merge the same directory
#   at once (agents started together): none of them removes or replaces what
#   another one saved, even when its own copy fails halfway.
#
#   Dot-led names are included. Symlinks are copied as links, never followed.
#
# ARGUMENTS
#   src   Directory to copy from
#   dest  Existing directory to copy into
#
# EXIT STATUS
#   0  Everything in <src> is now also in <dest>
#   1  Not two directories, an unreadable directory, or a copy failed
#
# RETURNS
#   One "→ Kept both versions of ..." line on stdout for each entry saved
#   under a timestamped name; nothing otherwise.
#
# EXAMPLE
#   _agents_repo_merge_dir ~/.claude/projects/-home-u-proj/memory \
#       ~/.local/share/agent-vault/projects/host-user-proj/claude/memory
function _agents_repo_merge_dir --argument-names src dest
    test -n "$src" -a -n "$dest"; or return 1
    test -d "$src" -a -d "$dest"; or return 1

    set -l stamp (date +%Y%m%d-%H%M%S)
    set -l dirs "" # relative to src, each with a trailing slash
    while set -q dirs[1]
        set -l rel $dirs[1]
        set -e dirs[1]
        # An unreadable directory lists as empty, which would pass for done.
        if not test -r "$src/$rel" -a -x "$src/$rel"
            echo "_agents_repo_merge_dir: cannot read $src/$rel" >&2
            return 1
        end

        set -l tmp "$dest/$rel.merge-$fish_pid.tmp"
        set -l entries "$src/$rel"* "$src/$rel".*
        for e in $entries
            set -l name (path basename -- "$e" | string collect)
            set -l out "$dest/$rel$name"
            set -l is_dir 0
            test -d "$e"; and not test -L "$e"; and set is_dir 1

            if not test -e "$out" -o -L "$out"
                if test $is_dir -eq 1
                    mkdir -p "$out"; or return 1
                    set -a dirs "$rel$name/"
                    continue
                end
                rm -rf "$tmp"
                if not command cp -RP -- "$e" "$tmp"
                    rm -rf "$tmp"
                    return 1
                end
                command mv -nT -- "$tmp" "$out" 2>/dev/null
                test -e "$tmp" -o -L "$tmp"; or continue
                # Another run put a file there meanwhile: both sides have it.
                rm -rf "$tmp"
                test -e "$out" -o -L "$out"; or return 1
            end
            if test $is_dir -eq 1; and test -d "$out"; and not test -L "$out"
                set -a dirs "$rel$name/"
                continue
            end

            # Both sides have it. Compare with the original and with what an
            # earlier run saved. Only files, directories and links are
            # compared: reading anything else (a fifo) could block.
            set -l ext (path extension -- "$name" | string collect)
            set -l stem (string sub -l (math (string length -- "$name") - (string length -- "$ext")) -- "$name" | string collect)
            set -l saved "$dest/$rel$stem.copy-"*"$ext"
            set -l same 0
            for c in "$out" $saved
                test -f "$e" -o -d "$e" -o -L "$e"; or break
                test -f "$c" -o -d "$c" -o -L "$c"; or continue
                if command diff -rq --no-dereference -- "$e" "$c" >/dev/null 2>&1
                    set same 1
                    break
                end
            end
            test $same -eq 1; and continue

            rm -rf "$tmp"
            if not command cp -RP -- "$e" "$tmp"
                rm -rf "$tmp"
                return 1
            end
            set -l keep "$dest/$rel$stem.copy-$stamp$ext"
            set -l n 1
            while true
                if not test -e "$keep" -o -L "$keep"
                    command mv -nT -- "$tmp" "$keep" 2>/dev/null
                    test -e "$tmp" -o -L "$tmp"; or break
                    # Still here though the name is free: a real failure.
                    if not test -e "$keep" -o -L "$keep"
                        rm -rf "$tmp"
                        return 1
                    end
                end
                set n (math $n + 1)
                set keep "$dest/$rel$stem.copy-$stamp-$n$ext"
            end
            echo "→ Kept both versions of $rel$name: the other one is $keep"
        end
    end
    return 0
end
