#!/usr/bin/env fish
# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# Hermetic tests for config-update: which local states it accepts, and that
# neither a stash nor a local edit is lost or mixed up when an update cannot
# be applied. The upstream URL is rewritten to a local repository, and HOME
# points at a throwaway directory, so nothing touches the network or the
# real ~/.config/fish.
#
# MODE: isolated
#
# Usage: see CONTRIBUTING.md § Testing (runs in throwaway folders only)

source (realpath (dirname (status filename)))/lib.fish
set -p fish_function_path $repo_root/functions

set -g WORK (mktemp -d)
set -g UP $WORK/upstream
set -gx GIT_AUTHOR_NAME t
set -gx GIT_AUTHOR_EMAIL t@t
set -gx GIT_COMMITTER_NAME t
set -gx GIT_COMMITTER_EMAIL t@t
set -gx GIT_CONFIG_NOSYSTEM 1
set -gx GIT_CONFIG_GLOBAL $WORK/gitconfig
git config --global commit.gpgsign false
git config --global init.defaultBranch main
git config --global core.hooksPath /dev/null
git config --global url."file://$UP".insteadOf https://git.rootiest.dev/rootiest/fish-config.git

# Upstream with one commit, a config cloned from it, then one more commit
# upstream that changes a.fish and adds new.fish.
function fixture
    command rm -rf $UP $WORK/home
    git init -q $UP
    printf '%s\n' one two three four five six seven >$UP/a.fish
    echo base >$UP/b.fish
    git -C $UP add -A
    git -C $UP commit -qm base
    set -gx HOME $WORK/home
    mkdir -p $HOME/.config
    git clone -q $UP $HOME/.config/fish
    set -g CFG $HOME/.config/fish
    printf '%s\n' ONE two three four five six seven >$UP/a.fish
    echo new >$UP/new.fish
    git -C $UP add -A
    git -C $UP commit -qm update
    set -g UPSHA (git -C $UP rev-parse HEAD)
end

# Run config-update; its status and combined output land in RC and OUT.
function run_update
    set -g OUT (config-update $argv 2>&1 | string collect)
    set -g RC $pipestatus[1]
end

function yes_no
    $argv; and echo true; or echo false
end

function add_old_stash
    echo old-experiment >>$CFG/b.fish
    git -C $CFG stash push -q -m "old experiment"
end

section "config-update: clean tree"

fixture
run_update
check "clean: exits 0" 0 $RC
check "clean: updated" $UPSHA (git -C $CFG rev-parse HEAD)
run_update
check "clean: second run exits 0" 0 $RC
check "clean: second run is up to date" true (yes_no string match -q '*up to date*' -- $OUT)

section "config-update: untracked files"

# An untracked file is no local change: no --force needed, and with --force
# there is nothing to stash, so an older stash must stay where it is.
for flag in "" --force
    fixture
    add_old_stash
    set -l old (git -C $CFG rev-parse refs/stash)
    echo mine >$CFG/untracked.fish
    run_update $flag[(test -n "$flag"; and echo 1)]
    check "untracked '$flag': exits 0" 0 $RC
    check "untracked '$flag': updated" $UPSHA (git -C $CFG rev-parse HEAD)
    check "untracked '$flag': file kept" mine (cat $CFG/untracked.fish)
    check "untracked '$flag': older stash still there" $old "$(git -C $CFG rev-parse -q --verify refs/stash)"
    check "untracked '$flag': older stash not applied" base (cat $CFG/b.fish)
end

# One that is in the way of the update: refused, nothing changed.
fixture
set -l head (git -C $CFG rev-parse HEAD)
echo mine >$CFG/new.fish
echo edited >>$CFG/b.fish
run_update --force
check "untracked in the way: exits 1" 1 $RC
check "untracked in the way: HEAD unchanged" $head (git -C $CFG rev-parse HEAD)
check "untracked in the way: file kept" mine (cat $CFG/new.fish)
check "untracked in the way: names it" true (yes_no string match -q '*new.fish*' -- $OUT)
check "untracked in the way: local edit back" "base edited" (cat $CFG/b.fish | string join ' ')
check "untracked in the way: no stash left" "" "$(git -C $CFG stash list)"

section "config-update: local edits"

fixture
echo edited >>$CFG/b.fish
set -l head (git -C $CFG rev-parse HEAD)
run_update
check "edit without --force: exits 1" 1 $RC
check "edit without --force: HEAD unchanged" $head (git -C $CFG rev-parse HEAD)
check "edit without --force: edit kept" "base edited" (cat $CFG/b.fish | string join ' ')

add_old_stash
set -l old (git -C $CFG rev-parse refs/stash)
echo edited >>$CFG/b.fish
run_update --force
check "edit with --force: exits 0" 0 $RC
check "edit with --force: updated" $UPSHA (git -C $CFG rev-parse HEAD)
check "edit with --force: edit restored" "base edited" (cat $CFG/b.fish | string join ' ')
check "edit with --force: only the older stash is left" $old "$(git -C $CFG stash list --format=%H)"

# The edit conflicts with the update: updated, no markers, edit in the stash.
fixture
sed -i '1s/.*/uno/' $CFG/a.fish
run_update --force
check "conflicting edit: exits 1" 1 $RC
check "conflicting edit: updated" $UPSHA (git -C $CFG rev-parse HEAD)
check "conflicting edit: config is the clean update" "" "$(git -C $CFG status --porcelain)"
check "conflicting edit: says where the edit is" true (yes_no string match -q '*auto-stash*' -- $OUT)
check "conflicting edit: the edit is in the stash" uno (git -C $CFG show stash@{0}:a.fish | head -n1)

section "config-update: local commits"

# Diverged but mergeable.
fixture
echo local >$CFG/c.fish
git -C $CFG add -A
git -C $CFG commit -qm local
run_update
check "diverged: exits 0" 0 $RC
check "diverged: merged" 0 (git -C $CFG merge-base --is-ancestor $UPSHA HEAD; echo $status)

# Diverged with a conflict: everything goes back to where it was.
for flag in "" --force
    fixture
    add_old_stash
    set -l old (git -C $CFG rev-parse refs/stash)
    sed -i '1s/.*/uno/' $CFG/a.fish
    git -C $CFG commit -qam local
    set -l head (git -C $CFG rev-parse HEAD)
    test -n "$flag"; and echo edited >>$CFG/b.fish
    set -l before "$(git -C $CFG status --porcelain)"
    run_update $flag[(test -n "$flag"; and echo 1)]
    check "merge conflict '$flag': exits 1" 1 $RC
    check "merge conflict '$flag': HEAD unchanged" $head (git -C $CFG rev-parse HEAD)
    check "merge conflict '$flag': no merge left open" false (yes_no test -e $CFG/.git/MERGE_HEAD)
    check "merge conflict '$flag': tree as before" "$before" "$(git -C $CFG status --porcelain)"
    check "merge conflict '$flag': no markers" uno (head -n1 $CFG/a.fish)
    check "merge conflict '$flag': only the older stash is left" $old "$(git -C $CFG stash list --format=%H)"
    check "merge conflict '$flag': says so" true (yes_no string match -q '*merge was undone*' -- $OUT)
end
# The command it names for merging by hand gets as far as the conflict.
set -l hint (string match -rg 'Merge by hand with .*?(pull .*? main)' -- $OUT | string split ' ')
git -C $CFG stash push -q
git -C $CFG $hint >/dev/null 2>&1
check "merge conflict: the suggested command starts the merge" true (yes_no test -e $CFG/.git/MERGE_HEAD)
git -C $CFG merge --abort
git -C $CFG stash pop -q
check "merge conflict: local edit back" "base edited" (cat $CFG/b.fish | string join ' ')

section "config-update: states it refuses"

fixture
git -C $CFG switch -qc feature
set -l head (git -C $CFG rev-parse HEAD)
run_update --force
check "other branch: exits 1" 1 $RC
check "other branch: HEAD unchanged" $head (git -C $CFG rev-parse HEAD)
check "other branch: names it" true (yes_no string match -q '*feature*' -- $OUT)
run_update --dry-run
check "other branch: --dry-run still works" 0 $RC
git -C $CFG switch -q --detach
run_update
check "detached HEAD: exits 1" 1 $RC

# A merge the user started is theirs: not aborted, not stashed away.
fixture
git -C $CFG switch -qc side
echo side >$CFG/side.fish
git -C $CFG add -A
git -C $CFG commit -qm side
git -C $CFG switch -q main
echo local >$CFG/c.fish
git -C $CFG add -A
git -C $CFG commit -qm local
git -C $CFG merge -q --no-commit side >/dev/null 2>&1
run_update --force
check "open merge: exits 1" 1 $RC
check "open merge: still open" true (yes_no test -e $CFG/.git/MERGE_HEAD)
check "open merge: its result is kept" side (cat $CFG/side.fish)

section "config-update: leaves no temporary ref"
check "no _config_update ref" "" "$(git -C $CFG for-each-ref refs/remotes/_config_update)"

builtin cd /
command rm -rf $WORK
report
