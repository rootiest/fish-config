# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# DEPENDENCIES
#   _agents_init_path_is_protected, _agents_init_link_is_protected,
#   _agents_init_stub
#
# CLASSIFICATION
#   self-limiting(rm,mkdir), bypasses-shadow(mv)
#
# SYNOPSIS
#   _agents_init_sync_instructions <root> <agents_dir> <rel>
#
# DESCRIPTION
#   Normalizes one directory's agent instruction file(s) into the
#   AGENTS.md-only shape: <root>/<rel>/AGENTS.md becomes a symlink to the
#   real file at <agents_dir>/<rel>/AGENTS.md (or, for the root itself,
#   <agents_dir>/AGENTS.md directly), and no CLAUDE.md survives anywhere
#   for that directory -- neither at the project level nor inside the
#   mirror.
#
#   The exception is a real file that is deliberately git-tracked -- in
#   git's index, in a project whose .gitignore is non-empty (see
#   _agents_init_path_is_protected). Such a file is never adopted,
#   relinked, or removed: whenever steps 2 or 4 find one, they leave that
#   directory's instruction files exactly as they are and warn on stderr.
#   The same goes for an AGENTS.md symlink the project tracks and that does
#   not point into AGENTS/ (see _agents_init_link_is_protected). A CLAUDE.md
#   symlink of that kind is kept too, but does not hold up the rest of the
#   directory: it holds no content of its own.
#
#   Four states of <rel> are handled, in order, so later steps only ever
#   see a settled mirror:
#
#   1. The mirror itself is inverted (CLAUDE.md real, AGENTS.md symlinked
#      to it). Flipped in place: same bytes, new name.
#   2. The mirror has no real AGENTS.md yet, and the project directory
#      has one or both files. If either real file is protected, both are
#      left untouched, the mirror is not populated, and a warning naming
#      the protected file(s) goes to stderr. Otherwise a lone real file
#      (either name) is adopted as the mirror's AGENTS.md -- a lone
#      CLAUDE.md is renamed, never preserved under its own name. Both real and byte-identical: the
#      AGENTS.md side is adopted and the duplicate CLAUDE.md is dropped.
#      Both real and different: neither is touched and a warning is
#      printed to stderr -- this function has no way to know which side
#      is authoritative, and silently keeping one would silently discard
#      the other.
#   3. Any CLAUDE.md still left in the mirror once AGENTS.md is settled
#      (belt-and-suspenders past step 1) is removed.
#   4. The project-level AGENTS.md symlink is (re)created if missing or
#      stale, and any CLAUDE.md left at the project level is removed,
#      except a tracked symlink as above. A
#      real project-level file found here (written after the mirror
#      settled) is checked for protection first, as in 2 -- a protected
#      one is left alone even if byte-identical to the mirror. An
#      unprotected one is removed only if byte-identical to the mirror; if
#      it differs, nothing is touched and a warning goes to stderr, as in 2.
#
# ARGUMENTS
#   root        Absolute path to the project root
#   agents_dir  Absolute path to the project's AGENTS/ sub-repo
#   rel         Path of the directory being synced, relative to root
#               ("." for the root itself)
#
# EXIT STATUS
#   0  <rel> is settled (including the both-real-and-different and
#      protected-file skips, which are not failures of this function)
#   1  A filesystem operation (mkdir/mv/rm/ln) failed
#
# RETURNS
#   One "→ ..." line per change made, on stdout; nothing when <rel> was
#   already settled. A skip warning goes to stderr, never stdout, so it is
#   never mistaken for a change.
#
# EXAMPLE
#   _agents_init_sync_instructions /path/to/project /path/to/project/AGENTS .
#   _agents_init_sync_instructions /path/to/project /path/to/project/AGENTS functions
function _agents_init_sync_instructions --argument-names root agents_dir rel
    test -n "$root" -a -n "$agents_dir" -a -n "$rel"; or return 1

    set -l proj_dir "$root"
    set -l mirror_dir "$agents_dir"
    if test "$rel" != "."
        set proj_dir "$root/$rel"
        set mirror_dir "$agents_dir/$rel"
    end

    set -l proj_agents "$proj_dir/AGENTS.md"
    set -l proj_claude "$proj_dir/CLAUDE.md"
    set -l mirror_agents "$mirror_dir/AGENTS.md"
    set -l mirror_claude "$mirror_dir/CLAUDE.md"

    # Display names for progress lines: bare at the root, "<rel>/..." below it.
    set -l disp_agents AGENTS.md
    set -l disp_claude CLAUDE.md
    set -l mirror_rel AGENTS
    if test "$rel" != "."
        set disp_agents "$rel/AGENTS.md"
        set disp_claude "$rel/CLAUDE.md"
        set mirror_rel "AGENTS/$rel"
    end

    mkdir -p "$mirror_dir"
    or begin
        echo "_agents_init_sync_instructions: could not create $mirror_dir" >&2
        return 1
    end

    # ── 1: an inverted mirror (CLAUDE.md real, AGENTS.md symlinked to it) ──
    if test -f "$mirror_claude"; and not test -L "$mirror_claude"
        if test -L "$mirror_agents"
            rm -f "$mirror_agents"
            or begin
                echo "_agents_init_sync_instructions: could not remove $mirror_agents" >&2
                return 1
            end
        end
        if not test -e "$mirror_agents"
            command mv "$mirror_claude" "$mirror_agents"
            or begin
                echo "_agents_init_sync_instructions: could not rename $mirror_claude" >&2
                return 1
            end
            echo "→ Renamed $mirror_rel/CLAUDE.md → AGENTS.md"
        end
    end

    # A tracked AGENTS.md link is the project's own decision about where its
    # instructions live; repointing it would change a tracked file.
    if _agents_init_link_is_protected "$root" "$proj_agents"
        echo "_agents_init_sync_instructions: $disp_agents is a symlink tracked by git; leaving this directory's instruction files untouched" >&2
        return 0
    end

    # ── 2: adopt real project-level files, only if the mirror has none yet ──
    if not test -f "$mirror_agents"
        set -l has_agents 0
        set -l has_claude 0
        test -f "$proj_agents"; and not test -L "$proj_agents"; and set has_agents 1
        test -f "$proj_claude"; and not test -L "$proj_claude"; and set has_claude 1

        # A deliberately git-tracked file is left alone -- and so is its
        # sibling, since adopting one of a pair would still relink or drop
        # the tracked one.
        set -l protected
        test $has_agents -eq 1; and _agents_init_path_is_protected "$root" "$proj_agents"; and set -a protected $disp_agents
        test $has_claude -eq 1; and _agents_init_path_is_protected "$root" "$proj_claude"; and set -a protected $disp_claude
        if set -q protected[1]
            echo "_agents_init_sync_instructions: "(string join ', ' -- $protected)" tracked by git; leaving this directory's instruction files untouched" >&2
            return 0
        end

        if test $has_agents -eq 1; and test $has_claude -eq 1
            if command diff -q "$proj_agents" "$proj_claude" >/dev/null 2>&1
                command mv "$proj_agents" "$mirror_agents"
                or begin
                    echo "_agents_init_sync_instructions: could not move $proj_agents" >&2
                    return 1
                end
                rm -f "$proj_claude"
                or begin
                    echo "_agents_init_sync_instructions: could not remove $proj_claude" >&2
                    return 1
                end
                echo "→ Moved $disp_agents → $mirror_rel/AGENTS.md (dropped identical CLAUDE.md)"
            else
                echo "_agents_init_sync_instructions: $proj_agents and $proj_claude differ; leaving both, resolve by hand" >&2
                return 0
            end
        else if test $has_agents -eq 1
            command mv "$proj_agents" "$mirror_agents"
            or begin
                echo "_agents_init_sync_instructions: could not move $proj_agents" >&2
                return 1
            end
            echo "→ Moved $disp_agents → $mirror_rel/AGENTS.md"
        else if test $has_claude -eq 1
            command mv "$proj_claude" "$mirror_agents"
            or begin
                echo "_agents_init_sync_instructions: could not move $proj_claude" >&2
                return 1
            end
            echo "→ Moved $disp_claude → $mirror_rel/AGENTS.md"
        else if test "$rel" = "."
            _agents_init_stub >"$mirror_agents"
            echo "→ Created AGENTS/AGENTS.md with an edit note"
        end
    end

    # ── 3: the mirror never carries a CLAUDE.md once AGENTS.md is settled ──
    if test -f "$mirror_agents"; and test -e "$mirror_claude" -o -L "$mirror_claude"
        rm -f "$mirror_claude"
        or begin
            echo "_agents_init_sync_instructions: could not remove $mirror_claude" >&2
            return 1
        end
        echo "→ Removed $mirror_rel/CLAUDE.md"
    end

    # Nothing more to do for a conflicted or still-empty directory.
    test -f "$mirror_agents"; or return 0

    # ── 4: ensure the project-level AGENTS.md symlink, drop project CLAUDE.md ──
    set -l target "AGENTS/AGENTS.md"
    if test "$rel" != "."
        set -l up (string repeat -n (count (string split / -- $rel)) "../")
        set target "$up""AGENTS/$rel/AGENTS.md"
    end
    # A real (non-symlink) file here arrived after the mirror settled. Same
    # rules as step 2. A deliberately git-tracked one is left alone first,
    # even if byte-identical: turning a tracked regular file into a symlink
    # is itself a change to it. Otherwise, byte-identical to the mirror is a
    # duplicate and is replaced below; different means touch nothing and warn.
    set -l protected
    test -f "$proj_agents"; and not test -L "$proj_agents"; and _agents_init_path_is_protected "$root" "$proj_agents"; and set -a protected $disp_agents
    test -f "$proj_claude"; and not test -L "$proj_claude"; and _agents_init_path_is_protected "$root" "$proj_claude"; and set -a protected $disp_claude
    if set -q protected[1]
        echo "_agents_init_sync_instructions: "(string join ', ' -- $protected)" tracked by git; leaving this directory's instruction files untouched" >&2
        return 0
    end
    for f in $proj_agents $proj_claude
        if test -f "$f"; and not test -L "$f"
            if not command diff -q "$f" "$mirror_agents" >/dev/null 2>&1
                echo "_agents_init_sync_instructions: $f and $mirror_agents differ; leaving both, resolve by hand" >&2
                return 0
            end
        end
    end

    set -l need_link 1
    if test -L "$proj_agents"
        test (readlink "$proj_agents") = "$target"; and set need_link 0
    end
    if test $need_link -eq 1
        rm -f "$proj_agents"
        ln -s "$target" "$proj_agents"
        or begin
            echo "_agents_init_sync_instructions: could not link $proj_agents" >&2
            return 1
        end
        echo "→ Linked $disp_agents → $target"
    end

    if test -e "$proj_claude" -o -L "$proj_claude"
        and not _agents_init_link_is_protected "$root" "$proj_claude"
        rm -f "$proj_claude"
        or begin
            echo "_agents_init_sync_instructions: could not remove $proj_claude" >&2
            return 1
        end
        echo "→ Removed $disp_claude"
    end

    return 0
end
