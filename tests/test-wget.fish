#!/usr/bin/env fish
# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# MODE: isolated
#
# Coverage for functions/wget.fish: -c is added to resume partial downloads,
# except when the caller names the output file, which wget then has to write
# from the start. wget is a stub that prints its arguments.

source (realpath (dirname (status filename)))/lib.fish
set -p fish_function_path $repo_root/functions
source $repo_root/conf.d/__fish_config_op_registry.fish

set -g sandbox (mktemp -d)
printf '%s\n' '#!/bin/sh' 'printf "[%s]" "$@"' 'exit 7' >$sandbox/wget
chmod +x $sandbox/wget
set -gx PATH $sandbox $PATH

section "wget: resuming"

check "a plain download resumes" "[-c][http://x/f]" "$(wget http://x/f)"
wget http://x/f >/dev/null
check "wget's exit status is kept" 7 $status
check "other options keep it" "[-c][-q][--no-overwrite][-P][dir][http://x/f]" \
    "$(wget -q --no-overwrite -P dir http://x/f)"
check "a URL after -- is not an option" "[-c][--][-O]" "$(wget -- -O)"

section "wget: a named output file is written from the start"

for opts in '-O f' -Of '-4qO f' -qO- '-nv -O f' '--output-document=f' '--output-document f' '--output-d f'
    set -l args (string split ' ' -- $opts) http://x/f
    check "$opts" "[$(string join '][' -- $args)]" "$(wget $args)"
end
check "an explicit -c is passed on" "[-c][-O][f][http://x/f]" "$(wget -c -O f http://x/f)"

section "wget: opinionated guard (C1)"

set -g __fish_config_op_aliases 0
check "aliases off: no -c" "[http://x/f]" "$(wget http://x/f)"
set -e __fish_config_op_aliases
set -g __fish_config_op_aliases_filesystem 0
check "sub-category off: no -c" "[http://x/f]" "$(wget http://x/f)"
set -e __fish_config_op_aliases_filesystem

section "wget: nothing replaces the function at startup"

# An alias is a function of the same name, so it would win over the file.
check "conf.d/tricks.fish defines no wget" 0 (string match -r '^\s*alias wget=' <$repo_root/conf.d/tricks.fish | count)
check "config.fish restores ours after the distro config" 1 \
    (string match -r '^\s*for _fname in ls .*\bwget\b' <$repo_root/config.fish | count)

command rm -rf $sandbox
report
