# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# CLASSIFICATION
#   self-limiting(rm,mkdir)
#
# SYNOPSIS
#   _agents_init_link_worktree <root> <main_agents>
#
# DESCRIPTION
#   Gives a linked git worktree the agent instructions of its project.
#   AGENTS/ is ignored by git, so a new worktree has none; it gets links to
#   the main worktree's instead of an AGENTS/ of its own:
#
#     <root>/AGENTS            → <main_agents>
#     <root>/<rel>/AGENTS.md   → AGENTS/<rel>/AGENTS.md (private mode), or
#     <root>/<rel>/AGENTS.local.md, likewise (public mode)
#
#   for every <rel> that has such a file in <main_agents> and exists in the
#   worktree. A path that exists already, or that the project tracks, is left
#   alone. No tracked file is changed and nothing is committed.
#
#   The links must not show up as files to commit. Usually .gitignore covers
#   all but the AGENTS link (a pattern ending in a slash matches directories
#   only); what it does not cover is added to the repository's info/exclude,
#   which is local and never committed. That happens before the link is made.
#
# ARGUMENTS
#   root         Absolute path to the linked worktree
#   main_agents  Absolute path to the main worktree's AGENTS/ directory
#
# EXIT STATUS
#   0  The worktree is linked
#   1  <main_agents> is not a directory, or writing info/exclude or a link
#      failed
#
# RETURNS
#   One "→ Linked ..." line per link made, on stdout; nothing when there was
#   nothing to do.
#
# EXAMPLE
#   _agents_init_link_worktree /path/to/worktree /path/to/project/AGENTS
function _agents_init_link_worktree --argument-names root main_agents
    test -n "$root" -a -n "$main_agents"; or return 1
    test -d "$main_agents"; or return 1
    set main_agents (path resolve "$main_agents")

    set -l name AGENTS.md
    if test -f "$main_agents/.mode"; and test "$(command head -n1 "$main_agents/.mode" | string trim)" = public
        set name AGENTS.local.md
    end

    # Parallel lists: each link's path relative to <root>, and its target.
    set -l links AGENTS
    set -l targets "$main_agents"
    for f in (find "$main_agents" -name .git -prune -o -name $name -type f -print)
        set -l rel (string replace -- "$main_agents/" "" "$f")
        test -d "$root/"(path dirname "$rel"); or continue
        set -l up (string repeat -n (count (string match -ra / -- "$rel")) "../")
        set -a links "$rel"
        set -a targets "$up""AGENTS/$rel"
    end

    for i in (seq (count $links))
        set -l link "$root/$links[$i]"
        git -C "$root" --literal-pathspecs ls-files --error-unmatch -- "$link" >/dev/null 2>&1; and continue
        set -l have 0
        if test -L "$link"
            if test "$(readlink "$link")" = "$targets[$i]"
                set have 1
            else if test $i -gt 1; or test -e "$link"
                continue
            end
            # What is left is an AGENTS link to a main worktree that moved.
        else if test -e "$link"
            continue
        end

        if not git -C "$root" check-ignore -q --no-index -- "$links[$i]" 2>/dev/null
            set -l exclude (git -C "$root" rev-parse --path-format=absolute --git-path info/exclude 2>/dev/null)
            test -n "$exclude"; and mkdir -p (path dirname "$exclude"); or return 1
            begin
                # Never glue the first line onto one without a newline.
                test -s "$exclude"; and test (command tail -c 1 "$exclude" | count) -eq 0; and echo
                printf '# agents-init: link to the main worktree\'s AGENTS/\n/%s\n' \
                    (string replace -ra '([\\\\*?\[ ])' '\\\\$1' -- "$links[$i]")
            end >>"$exclude"
            or return 1
        end

        test $have -eq 1; and continue
        if test -L "$link"
            rm -f "$link"; or return 1
        end
        # -T: when another launch made the link meanwhile, fail instead of
        # adding a link inside the directory it points at.
        if not ln -sT "$targets[$i]" "$link" 2>/dev/null
            test "$(readlink "$link" 2>/dev/null)" = "$targets[$i]"; and continue
            echo "_agents_init_link_worktree: could not create $link" >&2
            return 1
        end
        echo "→ Linked $links[$i] → $targets[$i]"
    end
    return 0
end
