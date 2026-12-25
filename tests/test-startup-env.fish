#!/usr/bin/env fish
# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# MODE: isolated
#
# What a started shell hands to the programs it runs. Each case is a real
# start of a copy of this config, from a clean environment in a throwaway
# HOME, and prints what a child process sees.

source (realpath (dirname (status filename)))/lib.fish

set -g sandbox (path resolve (mktemp -d))
mkdir -p $sandbox/config
for item in config.fish functions conf.d completions themes data
    command cp -r $repo_root/$item $sandbox/config/
end

# Makes an empty home with this config installed and prints its path.
function _new_home
    set -l home (mktemp -d $sandbox/home.XXXXXX)
    mkdir -p $home/.config/fish
    ln -s $sandbox/config/* $home/.config/fish/
    echo $home
end

# _start HOME MODE [NAME=VALUE...] CODE: runs CODE in a started shell. MODE is
# -i (interactive) or script.
function _start --argument-names home mode
    set -l flags
    test $mode = -i; and set flags -i
    env -i HOME=$home PATH="$PATH" TERM=xterm __fish_config_op_autoexec=off \
        __fish_config_op_greeting=off $argv[3..-2] \
        timeout 60 fish $flags -c "$argv[-1]" </dev/null 2>/dev/null
end

# Prints one variable as a child process sees it.
function _child --argument-names name
    echo "sh -c 'echo \"\${$name-UNSET}\"'"
end

section "startup env: CDPATH stays in the shell"

set -g home (_new_home)
mkdir -p $home/projects/thing $home/empty
set -l inherited CDPATH=.:$home/projects:$home

check "interactive: cd finds a project by name" $home/projects/thing \
    "$(_start $home -i 'cd ~/empty; builtin cd thing >/dev/null; pwd')"
check "interactive: programs do not see it" UNSET "$(_start $home -i (_child CDPATH))"
check "interactive: an inherited export is dropped" UNSET "$(_start $home -i $inherited (_child CDPATH))"
check "script: not set" 0 "$(_start $home script 'count $CDPATH')"
check "script: an inherited export is dropped" "0 UNSET" \
    "$(_start $home script $inherited 'count $CDPATH; '(_child CDPATH) | string join ' ')"
check "environment off: an inherited value is left alone" .:/x \
    "$(_start $home script CDPATH=.:/x __fish_config_op_overrides_environment=off (_child CDPATH))"

section "startup env: MANPATH keeps the system man pages"

# An empty element in MANPATH stands for man's own default path.
set -l man $home/.local/share/man
check "unset: ours, then the default path" "$man:" "$(_start $home script (_child MANPATH))"
check "an inherited value is kept" "$man:/opt/x/man:" \
    "$(_start $home script MANPATH=/opt/x/man (_child MANPATH))"
check "an inherited default position is kept" "$man::/opt/x/man" \
    "$(_start $home script MANPATH=:/opt/x/man (_child MANPATH))"
check "a nested shell adds nothing" "$man:" "$(_start $home script MANPATH=$man: (_child MANPATH))"

command rm -rf $sandbox
report
