# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# SYNOPSIS
#   _agents_init_strip_note <FILE
#
# DESCRIPTION
#   Copies an instruction file from stdin to stdout without the note that
#   tells agents which file to edit, and without the blank lines after that
#   note. Used by agents-cleanup and _agents_init_migrate_public, both to
#   drop the note and to recognize a file that never held user content: with
#   the note gone, such a file equals the equally stripped stub, whichever
#   version of agents-init wrote it.
#
#   Two forms are recognized, and only the first match is removed:
#     - the three-line note _agents_init_stub writes. All three lines must
#       match, so text a user added right below them is kept.
#     - the "SYSTEM DIRECTIVE" blockquote older versions wrote, in any of
#       its wordings: the whole run of ">" lines holding that phrase.
#
#   The note may be anywhere in the file; real files put a heading above it.
#
# EXIT STATUS
#   0  A note was found and left out
#   1  No note; the text is printed unchanged
#   2  awk failed
#
# RETURNS
#   The file text, on stdout.
#
# EXAMPLE
#   _agents_init_strip_note <AGENTS/AGENTS.md
function _agents_init_strip_note
    awk '
        function is_note(i) {
            return line[i] ~ /^This file\'s real path is `AGENTS\/[^`]*`\.$/ \
                && line[i + 1] == "Edit it there: the one outside `AGENTS/` is a symlink to it, and file-editing" \
                && line[i + 2] == "tools refuse to write through a symlink."
        }
        { line[NR] = $0 }
        END {
            n = NR
            s = 0
            for (i = 1; i <= n && !s; i++) {
                if (is_note(i)) {
                    s = i
                    e = i + 3
                } else if (line[i] ~ /^>/) {
                    hit = 0
                    for (j = i; j <= n && line[j] ~ /^>/; j++)
                        if (index(line[j], "SYSTEM DIRECTIVE FOR AI AGENTS: FILE EDITING")) hit = 1
                    if (hit) { s = i; e = j } else i = j - 1
                }
            }
            if (!s) {
                for (i = 1; i <= n; i++) print line[i]
                exit 1
            }
            while (e <= n && line[e] ~ /^[ \t]*$/) e++
            for (i = 1; i < s; i++) print line[i]
            for (i = e; i <= n; i++) print line[i]
        }'
end
