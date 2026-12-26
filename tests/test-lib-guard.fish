#!/usr/bin/env fish
# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# MODE: isolated
#
# The check in tests/lib.fish that stops a suite started against a real config
# folder. A probe suite that leaves a file in $__fish_config_dir runs with that
# folder inside and outside the temporary folder; "real" is a stand-in under
# mktemp, with TMPDIR pointed at a sibling.

source (realpath (dirname (status filename)))/lib.fish

set -g work (path resolve (mktemp -d))
mkdir -p $work/tmp $work/home/.config/fish
set -g real $work/home/.config/fish

# Write a probe suite; the arguments are lines to put above the source line.
function probe_suite
    printf '%s\n' $argv "source $repo_root/tests/lib.fish" \
        'mkdir -p $__fish_config_dir' \
        'echo ran >$__fish_config_dir/probe' \
        'check probe 1 1' report >$work/test-probe.fish
end

# Run the probe with XDG_CONFIG_HOME=$argv[1] (unset when empty).
function run_probe --argument-names xdg
    set -l cfg -u XDG_CONFIG_HOME
    test -n "$xdg"; and set cfg XDG_CONFIG_HOME=$xdg
    command rm -f $real/probe
    env -u FISH_CONFIG_TEST_COUNTS $cfg HOME=$work/home XDG_DATA_HOME=$work/tmp/data \
        TMPDIR=$work/tmp fish --no-config $work/test-probe.fish 2>&1
end

function exists
    test -e $argv[1]; and echo true; or echo false
end

section "lib guard: a real config folder"
probe_suite
set -l out (run_probe "")
check "the default config folder is refused" 2 $status
check "nothing was written to it" false (exists $real/probe)
check "the message names the folder" true (string match -q "*refusing to run against $real,*" -- $out; and echo true; or echo false)
check "the message says how to run the suite" true (string match -q '*XDG_CONFIG_HOME=(mktemp -d)*' -- $out; and echo true; or echo false)
run_probe $work/home/.config >/dev/null
check "the same folder through XDG_CONFIG_HOME is refused" 2 $status
check "nothing was written to it either" false (exists $real/probe)
ln -s $work/home/.config $work/tmp/link
run_probe $work/tmp/link >/dev/null
check "a link to it in the temporary folder is refused" 2 $status

section "lib guard: allowed runs"
run_probe $work/tmp/cfg >/dev/null
check "a temporary config folder is accepted" 0 $status
check "the suite ran there" true (exists $work/tmp/cfg/fish/probe)
probe_suite 'set -g suite_leaves_config_alone 1'
run_probe "" >/dev/null
check "a marked suite runs on any config folder" 0 $status

section "lib guard: every suite is covered"
set -l uncovered
for f in $repo_root/tests/test-*.fish
    string match -qr '^[^#]*\bsource .*/lib\.fish$' <$f
    or set -a uncovered (path basename $f)
end
check "every suite sources lib.fish" "" "$uncovered"

command rm -rf $work
report
