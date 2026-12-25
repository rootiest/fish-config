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

# __fish_config_tool_home decides these, one variable at a time.
section "startup env: tool homes on a fresh machine"

set -l home (_new_home)
set -l data $home/.local/share
check "cargo, go, bun and npm use the XDG paths" "$data/cargo $data/go $data/bun $data/npm-global $home/.config/npm/npmrc" \
    "$(_start $home script 'echo $CARGO_HOME $GOPATH $BUN_INSTALL $NPM_CONFIG_PREFIX $NPM_CONFIG_USERCONFIG')"
check "WGETRC is not exported without a file" UNSET "$(_start $home script (_child WGETRC))"
check "an inherited WGETRC without a file is dropped" UNSET \
    "$(_start $home script WGETRC=$home/.config/wget/wgetrc (_child WGETRC))"
check "WGETRC set elsewhere is left alone" /x/wgetrc "$(_start $home script WGETRC=/x/wgetrc (_child WGETRC))"
check "GNUPGHOME is the XDG path" $home/.config/gnupg "$(_start $home script (_child GNUPGHOME))"
check "the gnupg directory exists and is private" 700 "$(stat -c %a $home/.config/gnupg)"
if type -q gpg
    _start $home script 'gpg --batch --list-keys' >/dev/null
    check "gpg works" 0 $status
end
if type -q wget
    _start $home script 'command wget --version' >/dev/null
    check "wget works" 0 $status
end
check "session-env copies no WGETRC either" 0 \
    "$(_start $home script 'session-env preview xdg-tools' | string match '*WGETRC*' | count)"
mkdir -p $home/.config/wget
touch $home/.config/wget/wgetrc
check "WGETRC is exported once the file exists" $home/.config/wget/wgetrc "$(_start $home script (_child WGETRC))"
check "session-env copies it then" 1 \
    "$(_start $home script 'session-env preview xdg-tools' | string match '*WGETRC*' | count)"

section "startup env: tools that are already set up keep their homes"

set home (_new_home)
mkdir -p $home/{.cargo,go,.bun}/bin $home/.rustup $home/.android
mkdir -m 700 $home/.gnupg
echo 'registry=https://registry.example/' >$home/.npmrc
set -l names CARGO_HOME RUSTUP_HOME GOPATH BUN_INSTALL ANDROID_USER_HOME GNUPGHOME NPM_CONFIG_USERCONFIG
set -l probe "for n in $names; set -q \$n; and echo \$n=\$\$n; end"
check "none of them is pointed elsewhere" "" "$(_start $home script $probe)"
check "no empty gnupg directory is made" false (test -e $home/.config/gnupg; and echo true; or echo false)
check "a value inherited from an older shell is dropped" "" \
    "$(_start $home script GNUPGHOME=$home/.config/gnupg CARGO_HOME=$home/.local/share/cargo $probe)"
check "a value set elsewhere is left alone" CARGO_HOME=/opt/cargo "$(_start $home script CARGO_HOME=/opt/cargo $probe)"
check "their bin directories are on PATH" "yes yes yes" \
    "$(_start $home script 'for d in ~/.cargo/bin ~/go/bin ~/.bun/bin; contains $d $PATH; and echo yes; end' | string join ' ')"
check "npm keeps the XDG prefix when .npmrc names none" $home/.local/share/npm-global \
    "$(_start $home script (_child NPM_CONFIG_PREFIX))"
echo 'prefix = ~/.npm-global' >>$home/.npmrc
check "npm keeps the prefix .npmrc names" UNSET "$(_start $home script (_child NPM_CONFIG_PREFIX))"
mkdir -p $home/.config/npm
touch $home/.config/npm/npmrc
check "npm gets the XDG prefix when it reads another npmrc" $home/.local/share/npm-global \
    "$(_start $home script (_child NPM_CONFIG_PREFIX))"
command rm -r $home/.config/npm

mkdir -p $home/.local/share/cargo $home/.config/gnupg
check "where both exist, the XDG path is used" "CARGO_HOME=$home/.local/share/cargo GNUPGHOME=$home/.config/gnupg" \
    "$(_start $home script $probe | string join ' ')"

section "startup env: tool homes with the environment category off"

set -l off __fish_config_op_overrides_environment=off
check "an XDG directory in use stays in use" "CARGO_HOME=$home/.local/share/cargo GNUPGHOME=$home/.config/gnupg" \
    "$(_start $home script $off $probe | string join ' ')"
set home (_new_home)
check "nothing else is set" "" "$(_start $home script $off $probe)"
check "no gnupg directory is made" false (test -e $home/.config/gnupg; and echo true; or echo false)

command rm -rf $sandbox
report
