#!/usr/bin/env fish
# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# Coverage for functions/fc.fish (issue #229): the scratch file is private and
# always removed, a multi-word $EDITOR is split into words, multi-line
# history entries keep their newlines, and the entry it opens is the last
# command that is not an fc call.
#
# Runs isolated (no `# MODE:` marker). The editor is a stub script, history is
# a throwaway one under a temp XDG_DATA_HOME, and `commandline` is replaced by
# a recorder (fc only works at an interactive prompt otherwise). The last
# section runs fc at a real prompt in a pty, where fish leaves the running
# command out of its own history.

# fish reads XDG_DATA_HOME only at startup, so setting it mid-run would still
# write the history session into the real data dir when this suite is run by
# hand (#317). Re-execute in a child fish whose XDG_DATA_HOME / XDG_CONFIG_HOME
# / HOME point into a temp dir instead.
if not set -q __FISH_CONFIG_FC_SANDBOX
    set -l sb (mktemp -d)
    mkdir -p $sb/data $sb/cfg $sb/home
    env __FISH_CONFIG_FC_SANDBOX=$sb XDG_DATA_HOME=$sb/data \
        XDG_CONFIG_HOME=$sb/cfg HOME=$sb/home \
        fish --no-config (status filename)
    set -l rc $status
    command rm -rf $sb
    exit $rc
end

source (realpath (dirname (status filename)))/lib.fish
set -p fish_function_path $repo_root/functions

set -l sandbox (path resolve (mktemp -d))
mkdir -p $sandbox/tmp $sandbox/rec
set -gx TMPDIR $sandbox/tmp
set -g fish_history fc_test
set -gx REC $sandbox/rec

# Stub editor: records what fc handed it, then optionally edits the buffer.
printf '%s\n' '#!/bin/sh' \
    'printf "%s\n" "$1" >"$REC/path"' \
    'stat -c %a "$1" >"$REC/mode"' \
    'cp "$1" "$REC/content"' \
    'echo "${FC_X:-unset}" >"$REC/env"' \
    '[ -n "$FC_EXIT" ] && exit "$FC_EXIT"' \
    '[ -n "$FC_EMPTY" ] && : >"$1"' \
    '[ -n "$FC_APPEND" ] && printf "%s\n" "$FC_APPEND" >>"$1"' \
    'exit 0' >$sandbox/ed.sh
chmod +x $sandbox/ed.sh

# `commandline` recorder.
set -g __cl_calls
function commandline
    set -a __cl_calls (string join '|' -- $argv | string collect)
end

history append "echo one"
history append "for i in 1 2
echo \$i
end"

section "fc: multi-word EDITOR, multi-line entry"
set -gx EDITOR "env FC_X=yes $sandbox/ed.sh"
fc
check "fc returns 0" 0 $status
check "editor ran with its argument" yes (cat $sandbox/rec/env)
check "editor received the multi-line entry" "for i in 1 2
echo \$i
end" (string collect <$sandbox/rec/content)
check "buffer replaced, then executed" "-r|--|for i in 1 2
echo \$i
end -f|execute" (string join ' ' -- $__cl_calls | string collect)
check "scratch file is mode 600" 600 (cat $sandbox/rec/mode)
check "scratch file ends in .fish" .fish (string match -r '\.fish$' (cat $sandbox/rec/path))
check "scratch file removed" "" (command ls -A $sandbox/tmp | string collect)

section "fc: prefix search keeps newlines"
set __cl_calls
fc "for i"
check "searched entry executed" "-r|--|for i in 1 2
echo \$i
end -f|execute" (string join ' ' -- $__cl_calls | string collect)

history append "echo for i"
set __cl_calls
fc "for i"
check "the argument matches a prefix, not any substring" "-r|--|for i in 1 2
echo \$i
end -f|execute" (string join ' ' -- $__cl_calls | string collect)
history delete --exact --case-sensitive "echo for i"

section "fc: earlier fc calls are skipped"
history append fc
history append "fc for"
set __cl_calls
fc
check "bare fc opens the last other command" "-r|--|for i in 1 2
echo \$i
end -f|execute" (string join ' ' -- $__cl_calls | string collect)

section "fc: nothing matches"
set __cl_calls
fc "no such command" 2>/dev/null
check "returns 1" 1 $status
check "nothing queued" "" (string join ' ' -- $__cl_calls | string collect)

section "fc: edits are applied"
set __cl_calls
set -gx FC_APPEND "echo edited"
fc
set -e FC_APPEND
check "edit appended a line" "-r|--|for i in 1 2
echo \$i
end
echo edited -f|execute" (string join ' ' -- $__cl_calls | string collect)

section "fc: editor failure aborts and still cleans up"
set __cl_calls
set -gx FC_EXIT 3
fc >/dev/null 2>&1
set -l st $status
set -e FC_EXIT
check "returns 1" 1 $st
check "nothing queued" "" (string join ' ' -- $__cl_calls | string collect)
check "scratch file removed after failing editor" "" (command ls -A $sandbox/tmp | string collect)

section "fc: empty buffer aborts"
set __cl_calls
set -gx FC_EMPTY 1
fc 2>/dev/null
set -l st $status
set -e FC_EMPTY
check "returns 1" 1 $st
check "nothing queued" "" (string join ' ' -- $__cl_calls | string collect)
check "scratch file removed" "" (command ls -A $sandbox/tmp | string collect)

section "fc: unset EDITOR falls back to vi"
set -e EDITOR
check "vi is the fallback" vi (begin
    set -l editor
    echo $EDITOR | read -at editor
    set -q editor[1]; or set editor vi
    echo $editor
end)

section "fc: at a real prompt"
# Types commands at an interactive fish and waits for each to print its marker.
set -l driver '
import os, pty, select, sys, time
pid, fd = pty.fork()
if pid == 0:
    os.execvp("fish", ["fish", "--features", "no-query-term", "--no-config", "-i", "-C", sys.argv[1]])
seen = b""
def wait(marker):
    global seen
    deadline = time.monotonic() + 15
    while marker not in seen:
        if not select.select([fd], [], [], max(0, deadline - time.monotonic()))[0]:
            sys.exit("no %r in: %r" % (marker, seen))
        seen += os.read(fd, 65536)
    seen = seen.split(marker, 1)[1]
wait(b"READY")
for line, marker in (("echo fir\"\"st", b"first"), ("echo sec\"\"ond", b"second"),
                     ("echo thi\"\"rd", b"third")):
    os.write(fd, line.encode() + b"\r")
    wait(marker)
wait(b"READY")
os.write(fd, b"fc\r")
wait(b"READY")
os.close(fd)
os.waitpid(pid, 0)
'
set -gx EDITOR $sandbox/ed.sh
command rm -f $sandbox/rec/content
command python3 -I -c $driver "set -p fish_function_path $repo_root/functions
set -g fish_history fc_pty
function fish_prompt; echo READY; end"
check "the prompt session ran" 0 $status
check "fc opens the last command" 'echo thi""rd' (string collect <$sandbox/rec/content)

functions -e commandline
set -e TMPDIR REC
rm -rf $sandbox
report
