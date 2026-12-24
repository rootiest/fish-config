#!/usr/bin/env fish
# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# The instruction stubs earlier versions of agents-init wrote, byte for
# byte. Projects set up back then still carry them, so agents-cleanup and
# agents-init --public must keep recognizing them. Frozen: never update
# these to match _agents_init_stub.
#
# Not a suite; sourced by test-agents-cleanup.fish and
# test-agents-init-helpers.fish.
#
# Usage: old_agents_stub claude|root|local [REL]
#   claude  private stub from before CLAUDE.md was dropped
#   root    private stub
#   local   public-mode AGENTS.local.md stub, for directory REL if given
function old_agents_stub --argument-names kind rel
    set -l heading '# AGENTS.md'
    set -l links '`AGENTS.md`'
    test "$kind" = claude; and set links '`CLAUDE.md` or `AGENTS.md`'
    set -l place 'the root of the project.'
    set -l dont "> **DO NOT** attempt to write to or edit $links in the" \
        '> project root. If you need to update these instructions, you **MUST write'
    set -l real AGENTS/AGENTS.md
    if test "$kind" = local
        set heading '# AGENTS.local.md'
        set links '`AGENTS.local.md`'
        set place 'the project.'
        set dont '> **DO NOT** attempt to write to or edit the `AGENTS.local.md` symlink.' \
            '> If you need to update these instructions, you **MUST write'
        set real AGENTS/AGENTS.local.md
        test -n "$rel"; and set real AGENTS/$rel/AGENTS.local.md
    end
    printf '%s\n' $heading '' \
        '> ⚠️ **SYSTEM DIRECTIVE FOR AI AGENTS: FILE EDITING**' \
        "> You may be reading this file via a symlink ($links) in" \
        "> $place Your environment's file-editing tools cannot write" \
        '> through symlinks and will throw an error.' \
        '>' \
        $dont \
        "> directly to `$real`**."
    test "$kind" = local
    and printf '%s\n' '' \
        'Private, machine-specific instructions. This file lives in the AGENTS/' \
        'sub-repository and is never committed to the project.'
    return 0
end
