# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# CATEGORY
#   14-miscellaneous
#
# DEPENDENCIES
#   git
#
# SYNOPSIS
#   config-update [-h | --help] [-f | --force] [-n | --dry-run]
#
# DESCRIPTION
#   Pulls the latest fish shell configuration from the upstream repository
#   into ~/.config/fish. Git output is suppressed; status is reported
#   through colored messages. After a successful pull the function prints a
#   short summary of changed files; run exec fish to reload the shell.
#
#   The update is only applied to the main branch, and not while a merge is
#   in progress. Local edits to tracked files stop it unless --force is
#   given; untracked files never do.
#
#   With --force, local edits are stashed first and restored afterwards. Only
#   the stash this run made is ever popped, never an older one. If the update
#   cannot be merged, the merge is undone and the edits are put back, so the
#   configuration is left as it was. If the update goes in but the edits
#   conflict with it, the updated configuration is left without them, and
#   they stay in the stash; the message says so.
#
# ARGUMENTS
#   -h, --help      Show this help message and exit
#   -f, --force     Stash local changes before pulling, then restore them
#   -n, --dry-run   Check for upstream changes without applying them
#
# EXIT STATUS
#   0  Config updated (or already up to date)
#   1  Update failed (network error, merge conflict, not a git repo, not on
#      main, or local changes without --force); or the update was applied but
#      the stashed changes conflict with it and stay in the stash
#   2  Unknown option
#
# EXAMPLE
#   config-update
#   config-update --dry-run
#   config-update --force
function config-update --description 'Pull latest fish config from upstream'
    __fish_palette

    set -l REMOTE_URL https://git.rootiest.dev/rootiest/fish-config.git
    set -l CONFIG_DIR ~/.config/fish
    set -l opt_force 0
    set -l opt_dry 0

    # ── parse flags ───────────────────────────────────────────────
    for arg in $argv
        switch $arg
            case -h --help
                echo "$c_head""Usage:$c_reset $c_cmd""config-update$c_reset $c_flag""[-h] [-f] [-n]$c_reset"
                echo
                echo "  Pull the latest fish config from upstream and apply it locally."
                echo
                echo "$c_head""Options:$c_reset"
                echo "  $c_flag-h$c_reset, $c_flag--help$c_reset       Show this help message"
                echo "  $c_flag-f$c_reset, $c_flag--force$c_reset      Stash local changes, pull, then restore stash"
                echo "  $c_flag-n$c_reset, $c_flag--dry-run$c_reset    Check for updates without applying them"
                echo
                echo "$c_head""Remote:$c_reset $c_dim""$REMOTE_URL$c_reset"
                return 0
            case -f --force
                set opt_force 1
            case -n --dry-run
                set opt_dry 1
            case '*'
                echo "$c_err""Unknown option: $arg$c_reset" >&2
                echo "Run $c_cmd""config-update --help$c_reset for usage." >&2
                return 2
        end
    end

    # ── verify config dir is a git repo ──────────────────────────
    if not test -d "$CONFIG_DIR/.git"
        echo "$c_err""Error:$c_reset $c_dim""$CONFIG_DIR$c_reset is not a git repository." >&2
        return 1
    end

    echo "$c_head""Fish Config Updater$c_reset"
    echo "$c_dim""Remote: $REMOTE_URL$c_reset"
    echo

    # ── fetch upstream ────────────────────────────────────────────
    echo "$c_dim""→ Fetching upstream changes...$c_reset"
    if not git -C "$CONFIG_DIR" fetch "$REMOTE_URL" main:refs/remotes/_config_update/main 2>/dev/null
        echo "$c_err""Error:$c_reset Could not reach upstream remote." >&2
        echo "$c_dim""Check your internet connection and try again.$c_reset" >&2
        git -C "$CONFIG_DIR" branch -D -r _config_update/main 2>/dev/null 1>/dev/null
        return 1
    end

    # ── compare local HEAD to upstream ───────────────────────────
    set -l local_sha (git -C "$CONFIG_DIR" rev-parse HEAD 2>/dev/null)
    set -l remote_sha (git -C "$CONFIG_DIR" rev-parse _config_update/main 2>/dev/null)

    if test "$local_sha" = "$remote_sha"
        echo "$c_ok"(__fish_mark ok ✓)" Already up to date.$c_reset"
        git -C "$CONFIG_DIR" branch -D -r _config_update/main 2>/dev/null 1>/dev/null
        return 0
    end

    # ── count incoming commits ────────────────────────────────────
    set -l ahead (git -C "$CONFIG_DIR" rev-list HEAD.._config_update/main 2>/dev/null | count)
    echo "$c_ok""$ahead new commit(s) available upstream.$c_reset"

    # ── list changed files (preview) ─────────────────────────────
    set -l changed_files (git -C "$CONFIG_DIR" diff --name-only HEAD _config_update/main 2>/dev/null)
    if test (count $changed_files) -gt 0
        echo
        echo "$c_head""Changed files:$c_reset"
        for f in $changed_files
            echo "  $c_dim""·$c_reset $f"
        end
    end

    # ── dry-run exits here ────────────────────────────────────────
    if test $opt_dry -eq 1
        echo
        echo "$c_warn""Dry run — no changes applied.$c_reset"
        git -C "$CONFIG_DIR" branch -D -r _config_update/main 2>/dev/null 1>/dev/null
        return 0
    end

    echo

    # ── only main, and no merge of the user's own ─────────────────
    # Merging into another branch would mix main into that work, and a merge
    # already in progress could not be told from the one started below.
    set -l branch (git -C "$CONFIG_DIR" symbolic-ref -q --short HEAD 2>/dev/null)
    if test "$branch" != main
        test -n "$branch"; or set branch "a detached HEAD"
        echo "$c_err""Error:$c_reset The config is on $branch, not main." >&2
        echo "$c_dim""Run $c_cmd""git -C $CONFIG_DIR switch main$c_dim first.$c_reset" >&2
        git -C "$CONFIG_DIR" branch -D -r _config_update/main 2>/dev/null 1>/dev/null
        return 1
    end
    if git -C "$CONFIG_DIR" rev-parse -q --verify MERGE_HEAD >/dev/null 2>&1
        echo "$c_err""Error:$c_reset A merge is already in progress; finish or abort it first." >&2
        git -C "$CONFIG_DIR" branch -D -r _config_update/main 2>/dev/null 1>/dev/null
        return 1
    end

    # ── check for local modifications ─────────────────────────────
    # Tracked files only: git stash leaves untracked ones where they are, and
    # a merge refuses by itself to overwrite one.
    set -l stash "" # commit of the stash this run made; empty when it made none
    set -l dirty (git -C "$CONFIG_DIR" status --porcelain --untracked-files=no 2>/dev/null)
    if test -n "$dirty"
        if test $opt_force -eq 1
            echo "$c_warn""→ Stashing local changes...$c_reset"
            set -l before (git -C "$CONFIG_DIR" rev-parse -q --verify refs/stash 2>/dev/null)
            if not git -C "$CONFIG_DIR" stash push -m "config-update auto-stash" 2>/dev/null 1>/dev/null
                echo "$c_err""Error:$c_reset Could not stash local changes." >&2
                git -C "$CONFIG_DIR" branch -D -r _config_update/main 2>/dev/null 1>/dev/null
                return 1
            end
            # A push that finds nothing to save succeeds without a stash, and
            # the top one is then an older stash of the user's.
            set stash (git -C "$CONFIG_DIR" rev-parse -q --verify refs/stash 2>/dev/null)
            test "$stash" = "$before"; and set stash ""
        else
            echo "$c_warn""Warning:$c_reset You have uncommitted local changes." >&2
            echo "$c_dim""Run with $c_flag--force$c_dim to stash them automatically,$c_reset" >&2
            echo "$c_dim""or commit/stash manually before updating.$c_reset" >&2
            git -C "$CONFIG_DIR" branch -D -r _config_update/main 2>/dev/null 1>/dev/null
            return 1
        end
    end

    # ── apply the update ──────────────────────────────────────────
    echo "$c_dim""→ Applying update...$c_reset"
    set -l failed 0
    if not git -C "$CONFIG_DIR" merge --ff-only _config_update/main 2>/dev/null 1>/dev/null
        # ff-only failed — try a regular merge
        set -l merge_out (git -C "$CONFIG_DIR" merge _config_update/main 2>&1)
        if test $status -ne 0
            set failed 1
            echo "$c_err""Error:$c_reset The update could not be merged." >&2
            printf '%s\n' "$c_dim"$merge_out"$c_reset" >&2
            # A merge that never started (an untracked file in the way) has
            # nothing to abort.
            if git -C "$CONFIG_DIR" rev-parse -q --verify MERGE_HEAD >/dev/null 2>&1
                if git -C "$CONFIG_DIR" merge --abort 2>/dev/null 1>/dev/null
                    echo "$c_dim""The merge was undone. Merge by hand with $c_cmd""git -C $CONFIG_DIR pull --no-rebase $REMOTE_URL main$c_reset" >&2
                else
                    echo "$c_err""Error:$c_reset The merge could not be undone; run $c_cmd""git -C $CONFIG_DIR merge --abort$c_reset" >&2
                    test -n "$stash"
                    and echo "$c_warn""Your local changes are in the stash \"config-update auto-stash\"; run $c_cmd""git -C $CONFIG_DIR stash pop$c_warn after that.$c_reset" >&2
                    git -C "$CONFIG_DIR" branch -D -r _config_update/main 2>/dev/null 1>/dev/null
                    return 1
                end
            end
        end
    end

    # ── restore the stash if this run made one ───────────────────
    if test -n "$stash"
        echo "$c_dim""→ Restoring stashed changes...$c_reset"
        # Popping takes the top entry, so it has to still be this one.
        set -l restored 0
        if test "$(git -C "$CONFIG_DIR" rev-parse -q --verify refs/stash 2>/dev/null)" = "$stash"
            if git -C "$CONFIG_DIR" stash pop 2>/dev/null 1>/dev/null
                set restored 1
            else if test "$(git -C "$CONFIG_DIR" rev-parse -q --verify refs/stash 2>/dev/null)" = "$stash"
                # Conflict markers would break the next shell. Tracked files
                # were clean before the pop and git kept the stash, so going
                # back to HEAD loses nothing.
                git -C "$CONFIG_DIR" reset --hard 2>/dev/null 1>/dev/null
            end
        end
        if test $restored -eq 0
            set failed 1
            echo "$c_warn""Warning:$c_reset Your local changes conflict with the current config and were not restored. They are safe in the stash \"config-update auto-stash\"." >&2
            echo "$c_dim""Bring them back by hand with $c_cmd""git -C $CONFIG_DIR stash pop$c_reset" >&2
        end
    end

    if test $failed -eq 1
        git -C "$CONFIG_DIR" branch -D -r _config_update/main 2>/dev/null 1>/dev/null
        return 1
    end

    # ── success summary ───────────────────────────────────────────
    set -l new_sha (git -C "$CONFIG_DIR" rev-parse --short HEAD 2>/dev/null)
    echo "$c_ok"(__fish_mark ok ✓)" Config updated to $new_sha ($ahead commit(s) applied).$c_reset"
    echo
    echo "$c_dim""Reload your shell or run $c_cmd""exec fish$c_dim to apply changes.$c_reset"

    git -C "$CONFIG_DIR" branch -D -r _config_update/main 2>/dev/null 1>/dev/null
    return 0
end
