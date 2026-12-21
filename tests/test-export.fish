#!/usr/bin/env fish
# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# MODE: isolated
#
# Coverage for the bash-compatible export wrapper (conf.d/export.fish): the
# stock export is kept as __original_export, bash's flags work, a spliced
# list (export PATH=$PATH:/x) keeps every element, values are never
# evaluated, and with C1 shell-tools off export is the stock one.

source (realpath (dirname (status filename)))/lib.fish
set -p fish_function_path $repo_root/functions
source $repo_root/conf.d/__fish_config_op_registry.fish
set -gx NO_COLOR 1
source $repo_root/conf.d/export.fish

section "export: setup"
check "stock export kept as __original_export" true (functions -q __original_export; and echo true; or echo false)
check "export resolves to conf.d/export.fish" $repo_root/conf.d/export.fish (functions --details export)

section "export: name=value"
export EXP_A=1 EXP_B=two
check "first variable set" 1 "$EXP_A"
check "second variable set" two "$EXP_B"
check exported true (set -qx EXP_A; and echo true; or echo false)

section "export: spliced list keeps every element"
set -g EXP_PATH /a /b
export EXP_PATH=$EXP_PATH:/x
check "all elements kept and split on colons" "/a /b /x" (string join " " -- $EXP_PATH)
check "*PATH is exported" true (set -qx EXP_PATH; and echo true; or echo false)
set -g EXP_STEM /usr/bin /usr/local/bin
export EXP_A_PATH=/y:$EXP_STEM:/x
check "prefix, shared stem and suffix all kept" "/y /usr/bin /usr/local/bin /x" (string join " " -- $EXP_A_PATH)
export EXP_B_PATH="$EXP_STEM:/x"
check "a quoted value is one colon list" "/usr/bin /usr/local/bin /x" (string join " " -- $EXP_B_PATH)
set -g EXP_ONE /only
export EXP_C_PATH=$EXP_ONE:/x
check "a one-element list" "/only /x" (string join " " -- $EXP_C_PATH)
set -g EXP_LIST 1 2
export EXP_OTHER=$EXP_LIST EXP_NEXT=3
check "a run of one name stays one variable" "1 2" "$EXP_OTHER"
check "the next name starts a new variable" 3 "$EXP_NEXT"

section "export: values are literal"
set -g __exp_ran 0
export EXP_LIT='$HOME;(set -g __exp_ran 1)'
check "value is stored verbatim" '$HOME;(set -g __exp_ran 1)' "$EXP_LIT"
check "nothing in the value ran" 0 $__exp_ran

section "export: bare name"
set -g EXP_BARE kept
export EXP_BARE
check "bare name is exported" true (set -qx EXP_BARE; and echo true; or echo false)
check "bare name keeps its value" kept "$EXP_BARE"

section "export: -n"
export EXP_N=v
export -n EXP_N
check "-n removes the export property" false (set -qx EXP_N; and echo true; or echo false)
check "-n keeps the value" v "$EXP_N"
export -n EXP_N2=w
check "-n name=value sets the value" w "$EXP_N2"
check "-n name=value does not export" false (set -qx EXP_N2; and echo true; or echo false)
export -n EXP_NEVER_SET
check "-n on an unset name stays unset" false (set -q EXP_NEVER_SET; and echo true; or echo false)

section "export: -p, -f, errors"
check "-p lists exported variables" true (export -p | string match -q 'EXP_A 1'; and echo true; or echo false)
check "no arguments lists them too" true (export | string match -q 'EXP_A 1'; and echo true; or echo false)
export -f foo 2>/dev/null
check "-f exits 2" 2 $status
export --bogus 2>/dev/null
check "unknown option exits 2" 2 $status
export 1BAD=x EXP_AFTER=ok 2>/dev/null
check "invalid name exits 1" 1 $status
check "later valid names still set" ok "$EXP_AFTER"
check "-h prints the help" true (export -h | string match -q '*Bash-compatible export*'; and echo true; or echo false)

section "export: C1 shell-tools off"
set -g __fish_config_op_aliases_shell_tools 0
set -g EXP_OFF_LIST /a /b
export EXP_OFF_PATH=$EXP_OFF_LIST:/x
check "stock export: last element wins" "/b /x" (string join " " -- $EXP_OFF_PATH)
set -e __fish_config_op_aliases_shell_tools

report
