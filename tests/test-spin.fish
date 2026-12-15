#!/usr/bin/env fish
# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# MODE: isolated
#
# __fish_spin: runs a command behind spinbar when it can, and directly when it
# can't. spinbar is a stub that records its arguments, so the real one is not
# needed. Its path is only taken when stderr is a terminal; the tests pretend
# with a mock isatty.

source (realpath (dirname (status filename)))/lib.fish
set -p fish_function_path $repo_root/functions

set -g work (mktemp -d)
set -g log $work/spinbar.log
mkdir -p $work/bin
printf '%s\n' '#!/bin/sh' "printf '%s\n' \"\$@\" >$log" 'while [ "$1" != -- ]; do shift; done' shift 'exec "$@"' >$work/bin/spinbar
chmod +x $work/bin/spinbar
set -g real_path $PATH

set -g _tty 0
function isatty
    test $_tty -eq 1
end

function used_spinbar
    test -e $log; and echo true; or echo false
end

# =============================================================================
# 1. With spinbar on a terminal
# =============================================================================
section "with spinbar"

set -gx PATH $work/bin $real_path
set -g _tty 1

set -l out (__fish_spin --title "Two words" --success Done -- env printf '%s|' a "b c" --)
check "command gets its exact arguments" "a|b c|--|" "$out"
check "options reach spinbar" "run --title Two words --success Done -- env printf %s| a b c --" (string join ' ' -- (command cat $log))

__fish_spin --title x -- sh -c 'exit 7'
check "exit status is passed through" 7 $status

command rm -f $log
function _spin_probe
    echo "fn:$argv"
    return 4
end
set out (__fish_spin --title x -- _spin_probe one two)
check "a fish function runs directly" "fn:one two" "$out"
check "a fish function keeps its status" 4 (__fish_spin -- _spin_probe >/dev/null; echo $status)
check "a fish function skips spinbar" false (used_spinbar)

# =============================================================================
# 2. Without it
# =============================================================================
section "without spinbar"

set -g _tty 0
set out (__fish_spin --title x -- env printf '%s' direct)
check "no terminal: command still runs" direct "$out"
check "no terminal: spinbar is skipped" false (used_spinbar)

set -g _tty 1
set -l tools $work/tools
mkdir -p $tools
ln -s (command -s sh) $tools/sh
set -gx PATH $tools
set out (__fish_spin --title x -- sh -c 'echo direct; exit 5')
set -l rc $status
set -gx PATH $real_path
check "spinbar missing: command still runs" direct "$out"
check "spinbar missing: exit status is passed through" 5 $rc

# =============================================================================
# 3. Usage
# =============================================================================
section usage

__fish_spin --title x 2>/dev/null
check "no -- is a usage error" 2 $status
__fish_spin --title x -- 2>/dev/null
check "no command is a usage error" 2 $status

command rm -rf $work
report
