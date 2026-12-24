# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# SYNOPSIS
#   _agents_init_stub [--public | --local] [REL]
#
# DESCRIPTION
#   Prints one of the instruction files agents-init writes for a directory
#   with no instructions of its own. One source for each text:
#   agents-init writes them, and agents-cleanup compares against them to
#   recognize a file that never held user content.
#
#   With no option, the private-mode stub: a heading and a note telling
#   agents to edit AGENTS/AGENTS.md rather than the root symlink.
#   _agents_init_strip_note recognizes the note by its text: change the two
#   together, and keep the old text recognized there.
#
#   --public prints the public-mode starter AGENTS.md: a heading and a
#   "Context & Sub-rules" section that points at AGENTS.local.md, both as an
#   @ import (which Claude Code expands) and as a plain sentence (which
#   agents that do not expand imports still follow). REL, when given and not
#   ".", names a subdirectory and goes in the heading.
#
#   --local prints the public-mode private stub, AGENTS/<REL>/AGENTS.local.md:
#   the same note, naming that file, and a line saying that the file is
#   never committed to the project.
#
# ARGUMENTS
#   --public  Print the public starter AGENTS.md
#   --local   Print the private AGENTS.local.md stub
#   REL       Directory relative to the project root ("." or omitted for the root)
#
# EXIT STATUS
#   0  Always
#
# RETURNS
#   The file text, on stdout.
#
# EXAMPLE
#   _agents_init_stub >AGENTS/AGENTS.md
#   _agents_init_stub --public >AGENTS.md
#   _agents_init_stub --local functions >AGENTS/functions/AGENTS.local.md
function _agents_init_stub
    set -l kind private
    if contains -- "$argv[1]" --public --local
        set kind (string sub -s 3 -- $argv[1])
        set -e argv[1]
    end
    set -l rel "$argv[1]"
    test -n "$rel"; or set rel .

    # The edit note. Its path has a line to itself: agents-init --public
    # renames the file and rewrites the path in one commit, and git still has
    # to see a rename there, even for a file with little else in it.
    set -l real AGENTS/AGENTS.md
    if test $kind = local
        set real AGENTS/AGENTS.local.md
        test "$rel" != .; and set real "AGENTS/$rel/AGENTS.local.md"
    end
    set -l note \
        "This file's real path is `$real`." \
        'Edit it there: the one outside `AGENTS/` is a symlink to it, and file-editing' \
        'tools refuse to write through a symlink.'

    switch $kind
        case private
            printf '%s\n' \
                '# AGENTS.md' \
                '' \
                $note
        case public
            set -l heading '# AGENTS.md'
            test "$rel" != .; and set heading "# AGENTS.md — $rel/"
            printf '%s\n' \
                $heading \
                '' \
                'Instructions for AI coding agents working in this repository.' \
                '' \
                '## Context & Sub-rules' \
                '' \
                'Before taking action, read and follow the local, untracked instructions in' \
                '@AGENTS.local.md if that file exists. It holds machine- and maintainer-specific' \
                'rules that are not part of this repository. If it is absent, continue without it.'
        case local
            printf '%s\n' \
                '# AGENTS.local.md' \
                '' \
                $note \
                '' \
                'Private, machine-specific instructions. This file lives in the AGENTS/' \
                'sub-repository and is never committed to the project.'
    end
end
