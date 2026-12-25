#!/usr/bin/env fish
# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# MODE: isolated
#
# Coverage for functions/ls.fish away from a terminal: eza takes the names to
# list from stdin when it is given no path and stdin is not a terminal, while
# ls always lists the current directory and leaves stdin alone.
#
# eza is a stub with that behavior, so the suite needs neither eza nor lsd.

source (realpath (dirname (status filename)))/lib.fish

set -g sandbox (path resolve (mktemp -d))
mkdir -p $sandbox/bin $sandbox/dir/sub
touch $sandbox/dir/one $sandbox/dir/two $sandbox/dir/sub/inner

# Prints its arguments, minus the fixed ones ls.fish always passes, and says
# whether it read stdin.
printf '%s\n' '#!/bin/bash' \
    'paths= skip= mine=' \
    'for a in "$@"; do' \
    '    case $a in -d) exit 0 ;; esac' \
    '    if [ -n "$skip" ]; then skip=; case $a in -*) ;; *) continue ;; esac; fi' \
    '    case $a in' \
    '        --stdin) paths=; break ;;' \
    '        --sort | -s | -ls | -L | --color | --icons | -F) skip=1 ;;' \
    '        -*) ;;' \
    '        *) paths="$paths[$a]" ;;' \
    '    esac' \
    done \
    'if [ -z "$paths" ]; then echo "stdin: $(cat)"; else echo "eza: $paths"; fi' >$sandbox/bin/eza
chmod +x $sandbox/bin/eza
set -gx PATH $sandbox/bin $PATH

set -g setup "set -p fish_function_path $repo_root/functions
source $repo_root/conf.d/__fish_config_op_registry.fish
cd $sandbox/dir"

function _run --argument-names mode code
    timeout 20 fish --no-config $mode -c "$setup
$code"
end

section "ls: in a script"

check "a bare ls lists the directory" "one sub two" "$(_run -N 'ls' </dev/null | string join ' ')"
check "a path is honoured" inner "$(_run -N 'ls sub' </dev/null)"
check "options are honoured" "two sub one" "$(_run -N 'ls -r' </dev/null | string join ' ')"
check "a read loop keeps its input" "a b c" \
    "$(printf 'a\nb\nc\n' | _run -N 'while read -l l; ls >/dev/null; echo $l; end' | string join ' ')"
check "an open pipe does not block it" "one sub two" "$(sleep 1 | _run -N 'ls' | string join ' ')"

section "ls: interactive, stdin not a terminal"

check "a bare ls lists the current directory" "eza: [.]" "$(_run -i 'ls' </dev/null)"
check "options alone still list the current directory" "eza: [.]" "$(_run -i 'ls --sort size -ls name -L 2' </dev/null)"
check "a value after a space is not a path" "eza: [.]" "$(_run -i 'ls --color always -F auto' </dev/null)"
check "an optional value may be left out" "eza: [.]" "$(_run -i 'ls --icons --sort size' </dev/null)"
check "the directory is not taken as an option's value" "eza: [.]" "$(_run -i 'ls --icons' </dev/null)"
check "a path is passed on alone" "eza: [sub]" "$(_run -i 'ls --sort size sub' </dev/null)"
check "a path after -- is passed on alone" "eza: [sub]" "$(_run -i 'ls -- sub' </dev/null)"
check "--stdin still reads names" "stdin: one" "$(echo one | _run -i 'ls --stdin')"

command rm -rf $sandbox
report
