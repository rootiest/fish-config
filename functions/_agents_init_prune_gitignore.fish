# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# CLASSIFICATION
#   self-limiting(grep), bypasses-shadow(rm,mv)
#
# SYNOPSIS
#   _agents_init_prune_gitignore <root> <label> <pattern>...
#
# DESCRIPTION
#   The reverse of _agents_init_ensure_gitignore. Removes the given pattern
#   lines from every agents-init block in <root>/.gitignore whose label
#   line is exactly "#   <label>". A block left with no pattern lines is
#   removed whole, together with the blank line before it. Lines outside
#   those blocks, including the same patterns written by hand, are never
#   touched. Prints one summary line when it changed the file.
#
# ARGUMENTS
#   root      Absolute path to the project root containing .gitignore
#   label     Label of the blocks to prune (e.g. "agents-init --plugins")
#   pattern   One or more pattern lines to remove from those blocks
#
# EXIT STATUS
#   0  Nothing to remove, or the file was rewritten
#   1  Too few arguments, or .gitignore could not be rewritten
#
# EXAMPLE
#   _agents_init_prune_gitignore /home/user/myproject "agents-init --plugins" docs/superpowers
function _agents_init_prune_gitignore
    __fish_palette

    if test (count $argv) -lt 3
        echo "$c_err""_agents_init_prune_gitignore: requires <root> <label> <pattern>...$c_reset" >&2
        return 1
    end

    set -l gitignore "$argv[1]/.gitignore"
    set -l label $argv[2]
    test -f "$gitignore"; or return 0
    grep -qxF "#   $label" "$gitignore"; or return 0

    # Patterns travel newline-joined through the environment: awk -v would
    # interpret backslash escapes in them.
    set -l tmp (mktemp "$gitignore.XXXXXX"); or return 1
    env PRUNE_LABEL="#   $label" PRUNE_PATS=(string join \n -- $argv[3..] | string collect) awk '
        BEGIN {
            n = split(ENVIRON["PRUNE_PATS"], p, "\n")
            for (i = 1; i <= n; i++) drop[p[i]] = 1
        }
        { line[NR] = $0 }
        END {
            o = 0
            for (i = 1; i <= NR; i++) {
                if (line[i] ~ /^#.*Added by agents-init/ && i < NR && line[i + 1] == ENVIRON["PRUNE_LABEL"]) {
                    # Find the footer; an unterminated block is left alone.
                    for (j = i + 2; j <= NR; j++) {
                        if (line[j] ~ /Added by agents-init/) { j = NR + 1; break }
                        if (line[j] ~ /^#[ \t]*(─)+[ \t]*$/) break
                    }
                    if (j <= NR) {
                        k = 0
                        for (m = i + 2; m < j; m++) if (!(line[m] in drop)) body[++k] = line[m]
                        if (k == 0) {
                            if (o > 0 && out[o] ~ /^[ \t]*$/) o--
                        } else {
                            out[++o] = line[i]; out[++o] = line[i + 1]
                            for (m = 1; m <= k; m++) out[++o] = body[m]
                            out[++o] = line[j]
                        }
                        i = j
                        continue
                    }
                }
                out[++o] = line[i]
            }
            for (i = 1; i <= o; i++) print out[i]
        }' "$gitignore" >"$tmp"
    or begin
        command rm -f "$tmp"
        return 1
    end

    if cmp -s "$gitignore" "$tmp"
        command rm -f "$tmp"
        return 0
    end
    # Keep the file's mode: mktemp creates 0600.
    chmod --reference="$gitignore" "$tmp" 2>/dev/null
    if not command mv -f "$tmp" "$gitignore"
        command rm -f "$tmp"
        return 1
    end
    echo "$c_ok→ Removed retired agents-init lines from .gitignore$c_reset"
end
