#!/usr/bin/env fish
# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# MODE: isolated
#
# Coverage for functions/tmux-clean.fish: only sessions with no client are
# killed, whatever their name and however many clients the others have.
#
# The first part runs against a stub tmux, so it works everywhere. The second
# runs against a real tmux when one is installed, on a private server: its own
# TMUX_TMPDIR and its own socket name, never the user's.

source (realpath (dirname (status filename)))/lib.fish
set -p fish_function_path $repo_root/functions

set -g sandbox (mktemp -d)
mkdir -p $sandbox/bin $sandbox/tmux
set -g real_tmux (command -s tmux)
set -g saved_path $PATH
set -gx TMUX_TMPDIR $sandbox/tmux
set -e TMUX

section "tmux-clean: stub server"

# Sessions are "attached|id|name" lines; list-sessions fills in the format it
# is given and kill-session records its target.
set -gx STUB_SESSIONS $sandbox/sessions
set -gx STUB_KILLED $sandbox/killed
printf '%s\n' '#!/bin/bash' \
    'if [ "$1" = list-sessions ]; then' \
    '    while IFS="|" read -r attached id name; do' \
    '        line=$3' \
    '        line=${line//"#{session_attached}"/$attached}' \
    '        line=${line//"#{session_id}"/$id}' \
    '        printf "%s\n" "${line//"#{session_name}"/$name}"' \
    '    done <"$STUB_SESSIONS"' \
    'elif [ "$1" = kill-session ]; then' \
    '    printf "%s\n" "$3" >>"$STUB_KILLED"' \
    fi >$sandbox/bin/tmux
chmod +x $sandbox/bin/tmux
set -gx PATH $sandbox/bin $saved_path

printf '%s\n' '1|$0|work' '0|$1|work tmp' '2|$2|shared' '0|$3|job 1' '0|$4|old' '11|$5|crowd' >$STUB_SESSIONS
set -l out (tmux-clean)
check "exits 0" 0 $status
check "kills exactly the detached sessions, by id" '$1 $3 $4' (string join ' ' <$STUB_KILLED)
check "names each session it stops" "Stopping session: work tmp|Stopping session: job 1|Stopping session: old|Clean-up complete." (string join '|' $out)

command rm -f $STUB_KILLED
printf '%s\n' '1|$0|work' '3|$2|shared' >$STUB_SESSIONS
check "all attached: nothing to clean" "No detached sessions to clean." "$(tmux-clean)"
check "all attached: nothing killed" false (test -e $STUB_KILLED; and echo true; or echo false)

section "tmux-clean: private tmux server"

if test -z "$real_tmux"
    echo "  SKIP  tmux not installed"
else
    # tmux-clean calls plain tmux: point that at the private socket.
    printf '%s\n' '#!/bin/sh' "exec $real_tmux -L fish-config-test -f /dev/null \"\$@\"" >$sandbox/bin/tmux

    for name in work 'work tmp' shared idle
        tmux new-session -d -s $name 'sleep 60'
    end
    # A control-mode client attaches without needing a terminal; it stays
    # for as long as its stdin is open.
    for name in work shared shared
        sleep 60 | tmux -C attach-session -t "=$name" >/dev/null 2>&1 &
    end
    for i in (seq 100)
        test "$(tmux list-sessions -F '#{session_attached}' | string join '')" = 0210
        and break
        sleep 0.05
    end
    check "set-up: one session has two clients" "idle=0 shared=2 work=1 work tmp=0" \
        "$(tmux list-sessions -F '#{session_name}=#{session_attached}' | string join ' ')"

    tmux-clean >/dev/null
    check "attached sessions survive, detached ones are gone" "shared work" \
        "$(tmux list-sessions -F '#{session_name}' | string join ' ')"

    tmux kill-server
    jobs -p | while read -l pid
        kill $pid 2>/dev/null
    end
end

set -gx PATH $saved_path
command rm -rf $sandbox
report
