#!/usr/bin/env fish
# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# MODE: isolated
#
# Coverage for z, the function behind cd (conf.d/zoxide.fish): which keywords
# reach `zoxide query`, and which arguments skip it. Tab completion ends a
# directory with a slash, and zoxide matches that slash literally, so
# `cd foo/` used to jump to a child of foo instead of foo.
#
# conf.d/zoxide.fish only defines z in an interactive shell with zoxide
# installed, so each case runs in a child `fish -i` with a stub zoxide that
# logs its query keywords and always answers with the same directory.

source (realpath (dirname (status filename)))/lib.fish

set -g sandbox (path resolve (mktemp -d))
set -g fish_bin (status fish-path)
set -g query_log $sandbox/query.log

mkdir -p $sandbox/bin $sandbox/home $sandbox/start/local $sandbox/found
printf '%s\n' '#!/bin/sh' \
    '[ "$1" = query ] || exit 0' \
    shift \
    '[ "$1" = -- ] && shift' \
    'for k in "$@"; do printf "[%s]" "$k"; done >>"$ZSTUB_LOG"' \
    '[ -n "$ZSTUB_MISS" ] && exit 1' \
    'echo "$ZSTUB_FOUND"' >$sandbox/bin/zoxide
chmod +x $sandbox/bin/zoxide

# jump <command line>: run it from $sandbox/start in a child shell. Sets
# $landed to the directory it ends in and $asked to the keywords zoxide got.
function jump
    rm -f $query_log
    set -l setup "set -p fish_function_path $repo_root/functions; set -e CDPATH; source $repo_root/conf.d/__fish_config_op_registry.fish; source $repo_root/conf.d/zoxide.fish"
    set -g landed (env HOME=$sandbox/home PATH="$sandbox/bin:"(string join : $PATH) \
        ZSTUB_LOG=$query_log ZSTUB_FOUND=$sandbox/found \
        $fish_bin --no-config -i -c "$setup; builtin cd $sandbox/start; $argv[1]; echo \$PWD" 2>/dev/null)[-1]
    set -g asked ''
    test -f $query_log; and set -g asked (string collect <$query_log)
end

section "z: trailing slash on the last keyword"

jump 'z foo'
check "no slash: keyword unchanged" '[foo]' "$asked"
check "no slash: goes to the match" $sandbox/found "$landed"
jump 'z foo/'
check "one slash: dropped" '[foo]' "$asked"
check "one slash: goes to the match" $sandbox/found "$landed"
jump 'z foo//'
check "several slashes: dropped" '[foo]' "$asked"
jump 'z .foo/'
check "dot directory: dropped" '[.foo]' "$asked"
jump 'z a/foo/'
check "inner slash: kept" '[a/foo]' "$asked"
jump 'z foo/ bar/'
check "two keywords: only the last one changes" '[foo/][bar]' "$asked"
jump 'z "foo bar/"'
check "keyword with a space: stays one keyword" '[foo bar]' "$asked"
jump 'cd foo/'
check "cd: same as z" '[foo]' "$asked"

section "z: arguments that never reach zoxide"

jump 'z local/'
check "existing directory: no query" '' "$asked"
check "existing directory: entered" $sandbox/start/local "$landed"
jump 'z /'
check "root: no query" '' "$asked"
check "root: entered" / "$landed"
jump z
check "no arguments: goes home" $sandbox/home "$landed"

section "z: no match"

set -gx ZSTUB_MISS 1
jump 'z foo/'
check "stays where it was" $sandbox/start "$landed"
set -e ZSTUB_MISS

rm -rf $sandbox
report
