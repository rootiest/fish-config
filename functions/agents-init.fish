# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# CATEGORY
#   12-ai-and-developer-tools
#
# DEPENDENCIES
#   _agents_init_main_worktree, _agents_init_link_worktree, _agents_init_find, _agents_init_sync_instructions, _agents_init_sync_public, _agents_init_migrate_public, _agents_repo_install_tools, _agents_repo_sync, _agents_init_ensure_gitignore, _agents_init_prune_gitignore, _agents_init_pull
#
# CLASSIFICATION
#   self-limiting(rm,mkdir,grep), bypasses-shadow(mv), manual-section(17-agent-tooling)
#
# SYNOPSIS
#   agents-init [-e | --enable] [--public | --private] [--pull]
#               [-v | --verbose] [-q | --quiet] [-s | --silent] [-h | --help]
#
# DESCRIPTION
#   Scaffolds an AGENTS/ sub-repository inside a project directory. Creates
#   a self-contained git repo for agent specifications, moves any existing
#   agent-related files into it, and replaces them with symlinks so the
#   outer project never tracks agent files directly. This applies at the
#   project root and, automatically, to any subdirectory that carries its
#   own scoped AGENTS.md or CLAUDE.md -- discovered by scanning the tree,
#   not a hardcoded list. The scan prunes dot-directories (.git/, .claude/,
#   ...), nested repos, AGENTS/ itself, node_modules/, and generated-output
#   directories (build/, dist/, out/, target/).
#
#   A real instruction file that the project deliberately tracks -- in
#   git's index, in a project whose .gitignore is non-empty -- is left
#   exactly where it is, with a warning, rather than moved into AGENTS/ and
#   replaced by a symlink. See _agents_init_path_is_protected. A tracked
#   symlink that does not point into AGENTS/ (CLAUDE.md -> AGENTS.md, say) is
#   the project's own too, and is neither removed nor repointed. See
#   _agents_init_link_is_protected.
#
#   Scaffolding runs only inside a git repository, or in a directory that
#   already has an AGENTS.md, CLAUDE.md, or AGENTS/. Elsewhere it is a
#   no-op, so running an agent CLI in an arbitrary directory does not
#   create a repository there.
#
#   A project marked disabled is skipped entirely. agents-cleanup sets the
#   per-clone git config key agents-init.disabled; a .agents-disabled file
#   in the project root, which a team may commit, has the same effect.
#   Either one turns every wrapper launch into a silent no-op there.
#   --enable clears the git key and scaffolds; the file has to be deleted
#   by hand, because it is a decision shared with every clone. --enable only
#   clears the repository-local key: if the key is still in effect from
#   another scope (global, system, include), it names that origin on stderr,
#   exits 1 and does not scaffold.
#
#   A linked git worktree (git worktree add) uses the AGENTS/ of the main
#   worktree: AGENTS/ and the private instruction files become links to it,
#   kept out of git status, and nothing else is changed or committed. Edits
#   made through them are committed by the next run in the main worktree.
#   This needs a main worktree that is scaffolded, and does not touch an
#   AGENTS/ directory the linked one already has. See
#   _agents_init_link_worktree.
#
#   Two modes, recorded in AGENTS/.mode. In both, each real file lives in
#   the repository whose visibility matches it, and the other side holds a
#   symlink:
#
#     public (default for a new project inside git)
#       <root>/AGENTS.md                 real, tracked by the project
#       <root>/AGENTS.local.md           → AGENTS/AGENTS.local.md (gitignored)
#       AGENTS/AGENTS.local.md           private instructions (real file)
#       AGENTS/AGENTS.md                 → ../AGENTS.md
#     private (every project scaffolded before modes existed)
#       the layout below, unchanged.
#
#   The public starter AGENTS.md points agents at AGENTS.local.md, both as
#   an @ import (Claude Code expands it) and as a plain sentence (agents
#   that do not expand imports still follow it). A real public AGENTS.md is
#   never moved or rewritten. A project with no AGENTS/.mode is private.
#   --public on a private project migrates it: each private AGENTS.md is
#   renamed to AGENTS.local.md inside AGENTS/ (history kept) and replaced in
#   the project by a public starter, so nothing private is published.
#   Nothing is committed in the project; review and commit it yourself.
#   --private on a public project is refused: what was published is already
#   in history. Wrapper launches pass no mode flag and never change modes.
#   A checkout without AGENTS/ whose .gitignore block from agents-init lists
#   AGENTS.md is a clone of a private project: it is scaffolded in private
#   mode, with a warning that the instructions themselves are missing.
#
#   File layout after setup (private mode):
#     AGENTS/AGENTS.md          canonical root agent spec (real file)
#     AGENTS/<subdir>/AGENTS.md canonical spec for any subdir with its own
#                               scoped instructions (real file, discovered
#                               automatically -- see above)
#     <root>/AGENTS.md          → AGENTS/AGENTS.md
#     <root>/<subdir>/AGENTS.md → AGENTS/<subdir>/AGENTS.md
#     AGENTS/devlogs            agent development logs (real dir, .gitkeep)
#     AGENTS/.version           MAJOR.MINOR.PATCH structure version (seed 1.0.0)
#     AGENTS/.agents-tools/     committed version-bump script + git hook shims
#
#   No CLAUDE.md survives anywhere in a managed tree: claude-code reads
#   AGENTS.md natively when CLAUDE.md is absent, so CLAUDE.md exists here
#   purely as a retirement target -- any found (root or subdirectory, real
#   file or leftover symlink) is folded into the AGENTS.md-only shape
#   above by _agents_init_sync_instructions.
#
#   Older versions also wired docs/ to AGENTS/ for the superpowers plugin:
#   docs/superpowers/{plans,specs}, plus docs/plans, docs/specs and
#   docs/devlogs where a project already had them. That wiring is retired
#   and every run takes it apart (see "Retired docs/ wiring" in
#   docs/manual/17-agent-tooling.md):
#     docs/superpowers/<tgt>  removed whenever it is a link into AGENTS/
#     docs/<tgt>              removed when it links to an AGENTS/<tgt> that
#                             holds nothing but .gitkeep
#     docs/superpowers/, docs/  removed only if left completely empty
#     AGENTS/plans, AGENTS/specs  removed when they hold nothing but
#                             .gitkeep and no kept docs/ link points there
#   Anything in AGENTS/plans or AGENTS/specs is kept. Each .gitignore line of the old
#   "agents-init --plugins" block goes once its path is gone, and the
#   block with its last line. These project changes are left uncommitted,
#   for the next commit to pick up.
#
#   Each AGENTS repo carries a self-contained version bumper wired via
#   core.hooksPath: a pre-commit hook bumps AGENTS/.version on every commit
#   (MINOR when the tracked directory set changes, PATCH otherwise; MAJOR is
#   manual-only), and a prepare-commit-msg hook appends "(vX.Y.Z)" to the
#   commit subject. Each shim then chains (execs) to the global/system
#   core.hooksPath hook of the same name, so this local override does not
#   shadow global hooks (e.g. ggshield, Git LFS). The script/hooks are
#   version-managed from scripts/agents-tools/ and refreshed when their marker
#   is stale.
#
#   Downstream tooling can read AGENTS/.version directly — a changed MINOR
#   field signals a structure change.
#
#   Managed paths are added to .gitignore. At the end
#   of every invocation any uncommitted changes inside the sub-repo are
#   auto-committed so agent-made edits are captured automatically. Fully
#   idempotent: a second run produces no output and no new commits.
#
#   The commit is local only. Nothing here fetches or pushes: the wrappers
#   call this synchronously before starting an agent, and a network round
#   trip there blocks the launch until an unreachable remote times out and
#   can prompt for credentials with nobody watching. A sub-repo that has an
#   upstream is pulled by hand, on the user's own schedule: --pull does it
#   on request. It pulls with a rebase after the local commit, cannot
#   prompt, and is capped at 20 seconds (see _agents_repo_net_git); a
#   conflicting rebase is aborted and the sub-repo is left at its local
#   HEAD. A sub-repo with no upstream is not an error. The wrappers never
#   pass it.
#
#   Called automatically by the claude and agy wrappers on every invocation.
#
# ARGUMENTS
#   -e, --enable   Clear the git key agents-cleanup set, then scaffold as
#                  normal (refused while .agents-disabled exists)
#   --public       New project: scaffold public mode (the default inside git).
#                  Private project: migrate it to public mode.
#   --private      New project: scaffold private mode. Refused on a public
#                  project.
#   --pull         After the local commit, pull the AGENTS/ sub-repo from
#                  its upstream (rebase, no prompts, 20 second cap)
#   -v, --verbose  Print all per-step output (default)
#   -q, --quiet    Print one summary line only if changes were made
#   -s, --silent   Suppress all output; errors only (standard UNIX convention)
#   -h, --help     Show this help message and exit
#
# EXIT STATUS
#   0  Setup completed successfully
#   1  Fatal error (git init failed, move failed, the AGENTS/ commit was
#      rejected, or an unresolved rebase blocked it), --enable refused
#      because .agents-disabled exists, a migration precondition failed,
#      or --private given for a public project, or --pull or a mode change
#      asked for in a linked worktree; also --enable when
#      unsetting the git key failed or the key is still
#      in effect from another scope (global/system), which is reported on
#      stderr with its origin
#      or --pull could not reach the remote, hit a rebase conflict (aborted),
#      or has no timeout(1) to bound it
#   2  Unknown option, or both --public and --private given
#
# EXAMPLE
#   agents-init
#   agents-init --quiet
#   agents-init --public
#   agents-init --pull
#
# NOTES
#   This header covers usage only. The full concept/behavior/purpose
#   write-up -- the AGENTS.md convention, the AGENTS/ sub-repository, the
#   discovery and safety model, and a complete scenario-by-scenario
#   reference table -- lives in its own manual section:
#   docs/manual/17-agent-tooling.md. Update that section in the same
#   change whenever this function's behavior changes; see "Dedicated
#   manual sections for complex subsystems" in CONTRIBUTING.md.
function agents-init --description 'scaffold AGENTS/ sub-repo with agent spec files'
    __fish_palette

    argparse h/help e/enable public private pull v/verbose q/quiet s/silent -- $argv
    or return

    if set -q _flag_help
        echo "$c_head""Usage:$c_reset $c_cmd""agents-init$c_reset $c_flag""[-e] [--public | --private] [--pull] [-v] [-q] [-s] [-h | --help]$c_reset"
        echo
        echo "  Scaffold an AGENTS/ sub-repository for tracking agent specifications."
        echo
        echo "$c_head""Options:$c_reset"
        echo "  $c_flag-h$c_reset, $c_flag--help$c_reset      Show this help message"
        echo "  $c_flag-e$c_reset, $c_flag--enable$c_reset    Re-enable a project agents-cleanup disabled"
        echo "      $c_flag--public$c_reset    New project: public AGENTS.md (default); private project: migrate"
        echo "      $c_flag--private$c_reset   New project: keep AGENTS.md private in AGENTS/"
        echo "      $c_flag--pull$c_reset      Pull the AGENTS/ sub-repo from its upstream (bounded, no prompts)"
        echo "  $c_flag-v$c_reset, $c_flag--verbose$c_reset   Print all per-step output (default)"
        echo "  $c_flag-q$c_reset, $c_flag--quiet$c_reset     Print one summary line only if changes were made"
        echo "  $c_flag-s$c_reset, $c_flag--silent$c_reset    Suppress all output; only errors are printed"
        return 0
    end

    # Output verbosity: verbose (default), quiet (summary if changed), silent (errors only)
    set -l verbose 1
    set -l quiet 0
    if set -q _flag_silent
        set verbose 0
    else if set -q _flag_quiet
        set verbose 0
        set quiet 1
    end
    # --verbose is explicit default; no-op but accepted for completeness

    # Only scaffold inside a git repository, or where an agent file already
    # exists. Falling back to (pwd) meant `claude --version` in any
    # directory created an AGENTS/ repo, two root symlinks, and a docs/
    # tree there.
    set -l root (git rev-parse --show-toplevel 2>/dev/null)
    set -l in_git 1
    if test -z "$root"
        set in_git 0
        if test -e (pwd)/AGENTS.md -o -e (pwd)/CLAUDE.md -o -d (pwd)/AGENTS
            set root (pwd)
        else
            test $verbose -eq 1
            and echo "$c_dim→ Not a git repository; skipping AGENTS/ scaffolding$c_reset"
            return 0
        end
    end

    #   ─────────────────────────── Opt-out marker ───────────────────────────
    # agents-cleanup marks a project it has undone so launches stop
    # re-scaffolding it: a per-clone git config key, or a .agents-disabled
    # file a team may commit. The file is a shared decision, so --enable
    # refuses rather than silently overriding it.
    set -l marker_file "$root/.agents-disabled"
    set -l key_set 0
    if test $in_git -eq 1
        set -l key (git -C "$root" config --type=bool --get agents-init.disabled 2>/dev/null)
        test "$key" = true; and set key_set 1
    end
    if set -q _flag_enable
        if test -e "$marker_file"
            echo "$c_err""Error: .agents-disabled disables agents-init for every clone; delete it (and commit the deletion) to re-enable$c_reset" >&2
            return 1
        end
        set -l unset_done 0
        if test $in_git -eq 1; and git -C "$root" config --local --get agents-init.disabled >/dev/null 2>&1
            if not git -C "$root" config --local --unset agents-init.disabled
                echo "$c_err""Error: could not unset git config agents-init.disabled$c_reset" >&2
                return 1
            end
            set unset_done 1
        end
        # The guard above reads every scope but --unset only touches the
        # local one, so a global/system key (or an include) can keep the
        # project disabled. Check again and say where it comes from.
        if test $in_git -eq 1
            set -l still (git -C "$root" config --type=bool --get agents-init.disabled 2>/dev/null)
            if test "$still" = true
                echo "$c_err""Error: agents-init is still disabled here; git config agents-init.disabled is set outside this repository's local config:$c_reset" >&2
                git -C "$root" config --show-origin --get-all agents-init.disabled >&2
                echo "$c_err""Unset it there (e.g. git config --global --unset agents-init.disabled) and re-run.$c_reset" >&2
                return 1
            end
            if test $unset_done -eq 1; and test $verbose -eq 1
                echo "$c_ok→ Re-enabled agents-init (unset git config agents-init.disabled)$c_reset"
            end
        end
    else if test -e "$marker_file"
        test $verbose -eq 1; and echo "$c_dim→ agents-init is disabled here by .agents-disabled; delete that file to re-enable$c_reset"
        return 0
    else if test $key_set -eq 1
        test $verbose -eq 1; and echo "$c_dim→ agents-init is disabled here (git config agents-init.disabled); run agents-init --enable to re-enable$c_reset"
        return 0
    end

    set -l agents_dir "$root/AGENTS"

    #   ──────────────────────────────── Mode ────────────────────────────────
    # AGENTS/.mode records public or private. A project scaffolded before
    # modes existed has none and stays private until migrated explicitly; a
    # new project inside git defaults to public. Outside git there is
    # nothing to publish, so a new project there is private.
    if set -q _flag_public; and set -q _flag_private
        echo "$c_err""Error: --public and --private are mutually exclusive$c_reset" >&2
        return 2
    end

    #   ────────────────────────── Linked worktree ──────────────────────────
    # AGENTS/ is git-ignored, so a new worktree of a scaffolded project has
    # none and would pass for a new project. It uses the main one's instead.
    # An AGENTS/ directory of its own (from an earlier version, or tracked by
    # the project) may hold work, so it is handled as before.
    set -l main_agents
    if test $in_git -eq 1
        set -l main_root (_agents_init_main_worktree "$root")
        and test -d "$main_root/AGENTS"
        and set main_agents "$main_root/AGENTS"
    end
    set -l use_main 0
    if set -q main_agents[1]
        if not test -e "$agents_dir"
            set use_main 1
        else if test "$(path resolve "$agents_dir")" = "$(path resolve "$main_agents")"
            set use_main 1
        end
    end
    if test $use_main -eq 1
        set -l main_mode private
        test -f "$main_agents/.mode"; and set main_mode (command head -n1 "$main_agents/.mode" | string trim)
        if set -q _flag_pull
            or begin
                set -q _flag_public; and test "$main_mode" != public
            end
            or begin
                set -q _flag_private; and test "$main_mode" = public
            end
            echo "$c_err""Error: this worktree shares the AGENTS/ of the main one; run that there: $(path dirname "$main_agents")$c_reset" >&2
            return 1
        end
        set -l out (_agents_init_link_worktree "$root" "$main_agents")
        set -l rc $status
        if test $verbose -eq 1
            for line in $out
                echo "$c_ok$line$c_reset"
            end
        else if test $quiet -eq 1; and test -n "$out"
            echo "$c_ok→ Linked this worktree to the main one's AGENTS/$c_reset"
        end
        if test $rc -ne 0
            echo "$c_err""Error: could not link this worktree to $main_agents$c_reset" >&2
            return 1
        end
        return 0
    end

    set -l fresh 0
    test -d "$agents_dir"; or set fresh 1
    set -l mode_file "$agents_dir/.mode"
    set -l mode private
    set -l lost 0
    if test -f "$mode_file"
        set mode (string trim -- (command head -n1 "$mode_file"))
        if not contains -- "$mode" public private
            echo "$c_warn""→ AGENTS/.mode holds '$mode', not public or private; treating as private$c_reset" >&2
            set mode private
        end
    else if test $fresh -eq 1; and test $in_git -eq 1
        set mode public
        # agents-init ignores AGENTS.md only in private mode, so this is a
        # clone of a private project, whose AGENTS/ stayed behind.
        if test -f "$root/.gitignore"; and not test -e "$root/AGENTS.md" -o -L "$root/AGENTS.md"
            and awk '
                /^#.*Added by agents-init/ { inblk = 1; next }
                inblk && /^#[ \t]*(─)+[ \t]*$/ { inblk = 0 }
                inblk && ($0 == "AGENTS.md" || $0 == "/AGENTS.md") { found = 1 }
                END { exit !found }' "$root/.gitignore"
            set mode private
            set lost 1
        end
    end
    set -l migrate 0
    if set -q _flag_private
        if test "$mode" = public; and test $fresh -eq 0
            echo "$c_err""Error: this project is in public mode; its AGENTS.md is meant to be published. Going back to private is done by hand -- see docs/manual/17-agent-tooling.md$c_reset" >&2
            return 1
        end
        set mode private
    else if set -q _flag_public
        if test $in_git -eq 0
            echo "$c_err""Error: public mode needs a git repository$c_reset" >&2
            return 1
        end
        test $fresh -eq 0; and test "$mode" = private; and set migrate 1
        set mode public
    end

    if test $lost -eq 1; and test "$mode" = private
        echo "$c_warn→ This project keeps its agent instructions private and this checkout does not have them; AGENTS/AGENTS.md is only a starter. Replace AGENTS/ with a copy from the checkout that has them.$c_reset" >&2
    end

    # Track whether any action was taken this run (drives quiet-mode summary)
    set -l changed 0

    #   ─────────────────────── Always: AGENTS/ sub-repo ───────────────────────
    set -l did_init 0

    if not test -d "$agents_dir"
        if not mkdir -p "$agents_dir"
            echo "$c_err""Error: could not create AGENTS/$c_reset" >&2
            return 1
        end
        set changed 1
        test $verbose -eq 1; and echo "$c_ok→ Created AGENTS/$c_reset"
    end

    if not test -d "$agents_dir/.git"
        git -C "$agents_dir" init -q
        or begin
            echo "$c_err""Error: git init failed in AGENTS/$c_reset" >&2
            return 1
        end
        set changed 1
        set did_init 1
        test $verbose -eq 1; and echo "$c_ok→ Initialized git repo in AGENTS/$c_reset"
    end

    #   ─────────────── Always: version tracking (.version + hooks) ───────────────
    if not test -f "$agents_dir/.version"
        echo 1.0.0 >"$agents_dir/.version"
        set changed 1
        test $verbose -eq 1; and echo "$c_ok→ Created AGENTS/.version (1.0.0)$c_reset"
    end

    set -l _tools (_agents_repo_install_tools "$agents_dir")
    if test -n "$_tools"
        set changed 1
        test $verbose -eq 1; and echo "$c_ok$_tools$c_reset"
    end

    # A new project records its mode; a migration records it last, itself.
    if test $fresh -eq 1; and not test -f "$mode_file"
        printf '%s\n' $mode >"$mode_file"
        set changed 1
        test $verbose -eq 1; and echo "$c_ok→ Created AGENTS/.mode ($mode)$c_reset"
    end

    set -l _hp (git -C "$agents_dir" config --local core.hooksPath 2>/dev/null)
    if test "$_hp" != .agents-tools/hooks
        git -C "$agents_dir" config --local core.hooksPath .agents-tools/hooks
        set changed 1
        test $verbose -eq 1; and echo "$c_ok→ Set core.hooksPath → .agents-tools/hooks$c_reset"
    end

    #   ───────────────────────── Migration to public ─────────────────────────
    # Commit what is pending first, so the migration commit holds only the
    # migration, then convert. Everything the migration changes in the
    # project itself is left uncommitted for the user to review.
    if test $migrate -eq 1
        set -l pre_out (_agents_repo_sync "$agents_dir" "chore: sync AGENTS repository" 2>/dev/null)
        set -l pre_rc $status
        if test $pre_rc -eq 3
            echo "$c_err""Error: could not stage pending AGENTS/ changes before migrating; nothing migrated (git -C $agents_dir add -A shows why)$c_reset" >&2
            return 1
        else if test $pre_rc -ne 0
            echo "$c_err""Error: could not commit pending AGENTS/ changes before migrating; nothing migrated$c_reset" >&2
            return 1
        end
        set -l mig_out (_agents_init_migrate_public "$root" "$agents_dir")
        set -l mig_rc $status
        if test $verbose -eq 1
            for line in $mig_out
                echo "$c_ok$line$c_reset"
            end
        end
        if test $mig_rc -ne 0
            echo "$c_err""Error: migration to public mode stopped; fix the error above and re-run agents-init --public$c_reset" >&2
            return 1
        end
        set changed 1
    end

    #   ───────────────────────── AGENTS.md wiring ─────────────────────────
    # Discover every directory carrying agent instructions -- root
    # included, subdirectories found automatically rather than by a
    # hardcoded list. A real file, an already-migrated symlink, or a
    # leftover inverted-mirror survivor all match, so one pass covers
    # fresh, migrated, and legacy state alike.
    #
    # Discovery stays inside this project: a non-git root (a lone
    # agent file in, say, ~) syncs only itself -- walking it would
    # reach into every unrelated tree below. In a git root the walk
    # uses the shared prune set; see _agents_init_find.
    set -l found
    if test $in_git -eq 1
        set found (_agents_init_find "$root" \( -name AGENTS.md -o -name CLAUDE.md -o -name AGENTS.local.md \) -print)
    end
    # Public mode: a private file the user created in the mirror marks
    # its directory too, so it gets linked into the project.
    if test "$mode" = public
        for f in (find "$agents_dir" -name .git -prune -o -name AGENTS.local.md -print)
            set -a found (string replace -- "$agents_dir" "$root" "$f")
        end
    end
    set -l rels "."
    for f in $found
        set -l d (path dirname "$f")
        set -l rel (string replace "$root/" "" "$d")
        test "$rel" = "$d"; and set rel "."
        contains -- "$rel" $rels; or set -a rels "$rel"
    end

    set -l sync_fn _agents_init_sync_instructions
    test "$mode" = public; and set sync_fn _agents_init_sync_public
    for rel in $rels
        set -l out ($sync_fn "$root" "$agents_dir" "$rel")
        set -l rc $status
        if test $rc -ne 0
            echo "$c_err""Error: could not sync AGENTS.md for $rel$c_reset" >&2
            return 1
        end
        if test -n "$out"
            set changed 1
            if test $verbose -eq 1
                for line in $out
                    echo "$c_ok$line$c_reset"
                end
            end
        end
    end

    # ── Migrate stale anchored gitignore lines ──────────────────────────────
    # A project scaffolded by the old agents-init already has anchored
    # /AGENTS.md and/or /CLAUDE.md lines in .gitignore. git check-ignore
    # sees those as covering the literal path "AGENTS.md", so the new
    # unanchored pattern below would be judged already-covered and never
    # added -- leaving any newly discovered subdirectory AGENTS.md with no
    # gitignore coverage at all. Strip the stale exact lines first so the
    # unanchored pattern always gets a chance to be added. No-op when
    # neither stale line is present.
    set -l gitignore "$root/.gitignore"
    if test -f "$gitignore"
        if grep -qxF "/AGENTS.md" "$gitignore"
            sed -i '/^\/AGENTS\.md$/d' "$gitignore"
            set changed 1
            test $verbose -eq 1; and echo "$c_warn→ Removed stale /AGENTS.md line from .gitignore$c_reset"
        end
        if grep -qxF "/CLAUDE.md" "$gitignore"
            sed -i '/^\/CLAUDE\.md$/d' "$gitignore"
            set changed 1
            test $verbose -eq 1; and echo "$c_warn→ Removed stale /CLAUDE.md line from .gitignore$c_reset"
        end
    end

    # ── .gitignore ────────────────────────────────────────────────────────
    # Unanchored: matches AGENTS.md at every depth, so a newly
    # discovered subdirectory needs no additional gitignore entry.
    # CLAUDE.md is dropped entirely -- nothing creates one anymore.
    # Public mode ignores the private AGENTS.local.md links, never the
    # public AGENTS.md.
    set -l _inst AGENTS.md
    test "$mode" = public; and set _inst AGENTS.local.md
    set -l _gi (_agents_init_ensure_gitignore "$root" "agents-init --agents" "AGENTS/" $_inst)
    if test -n "$_gi"
        set changed 1
        test $verbose -eq 1; and echo $_gi
    end

    if test "$mode" = public
        # A rule outside agents-init's blocks can still hide the public
        # file. Never edited here: those lines are the user's.
        if test $migrate -eq 1; or test $verbose -eq 1
            set -l why (git -C "$root" check-ignore -v --no-index AGENTS.md 2>/dev/null)
            if test -n "$why"
                echo "$c_warn→ AGENTS.md is still ignored by a rule outside agents-init's blocks, so it cannot be committed: $why$c_reset" >&2
            end
        end
        # A private file nothing points at is never read. Hint only:
        # a public AGENTS.md is the project's, and is not edited here.
        if test $verbose -eq 1
            for rel in $rels
                set -l d "$root"
                test "$rel" != "."; and set d "$root/$rel"
                if test -e "$d/AGENTS.local.md"; and test -f "$d/AGENTS.md"; and not test -L "$d/AGENTS.md"
                    if not grep -qF '@AGENTS.local.md' "$d/AGENTS.md"
                        set -l shown AGENTS.md
                        test "$rel" != "."; and set shown "$rel/AGENTS.md"
                        echo "$c_dim→ $shown does not reference @AGENTS.local.md, so agents will not read the private file; add the line from: _agents_init_stub --public$c_reset"
                    end
                end
            end
        end
    end

    #   ────────────────────── Retired docs/ wiring ───────────────────────
    # Older versions linked docs/ into AGENTS/ for the superpowers plugin.
    # Take that apart without losing anything: a docs/<tgt> link stays
    # while its target holds real content, AGENTS/plans and AGENTS/specs
    # go only when they hold nothing but .gitkeep, and a docs/ directory
    # goes only once it is completely empty. The project changes stay
    # uncommitted; the AGENTS/ ones are committed there as usual.
    set -l docs_dir "$root/docs"
    set -l docs_touched 0
    # docs/superpowers itself was a symlink into AGENTS/ in the oldest layout
    set -l sp_dir "$docs_dir/superpowers"
    set -l retired_links
    if test -L "$sp_dir"
        string match -q '*AGENTS/*' -- (readlink "$sp_dir"); and set -a retired_links "$sp_dir"
    else
        for tgt in plans specs
            set -l l "$sp_dir/$tgt"
            test -L "$l"; and string match -q '*AGENTS/*' -- (readlink "$l"); and set -a retired_links "$l"
        end
    end
    # docs/<tgt> existed only where the project already used that path:
    # keep it while the directory it points at has real content.
    for tgt in plans specs devlogs
        set -l l "$docs_dir/$tgt"
        test -L "$l"; or continue
        test (readlink "$l") = "../AGENTS/$tgt"; or continue
        set -l real (command ls -A "$agents_dir/$tgt" 2>/dev/null | string match -v -- .gitkeep)
        set -q real[1]; or set -a retired_links "$l"
    end
    for l in $retired_links
        set -l rel (string replace -- "$root/" "" "$l")
        if not rm -f "$l"
            echo "$c_err""Error: could not remove $rel$c_reset" >&2
            return 1
        end
        set docs_touched 1
        set changed 1
        test $verbose -eq 1; and echo "$c_warn→ Removed retired $rel link$c_reset"
    end
    if test $docs_touched -eq 1
        for d in "$sp_dir" "$docs_dir"
            if test -d "$d"; and not test -L "$d"; and rmdir "$d" 2>/dev/null
                test $verbose -eq 1; and echo "$c_warn→ Removed empty "(string replace -- "$root/" "" "$d")"/$c_reset"
            end
        end
    end
    # The link targets go too, but only while they hold nothing but .gitkeep
    # and no docs/ link (one kept above) still points at them.
    for tgt in plans specs
        set -l t "$agents_dir/$tgt"
        test -d "$t"; and not test -L "$t"; or continue
        test -L "$docs_dir/$tgt"; and continue
        set -l real (command ls -A "$t" 2>/dev/null | string match -v -- .gitkeep)
        set -q real[1]; and continue
        if not rm -f "$t/.gitkeep"; or not rmdir "$t"
            echo "$c_err""Error: could not remove empty AGENTS/$tgt/$c_reset" >&2
            return 1
        end
        set changed 1
        test $verbose -eq 1; and echo "$c_warn→ Removed empty AGENTS/$tgt/$c_reset"
    end
    # The old block's lines go as their paths do; a path still present
    # (real content kept above, or a project's own directory) keeps its line.
    set -l gone
    for pat in docs/superpowers docs/plans docs/specs docs/devlogs
        test -e "$root/$pat"; or test -L "$root/$pat"; or set -a gone $pat
    end
    if set -q gone[1]
        set -l _gp (_agents_init_prune_gitignore "$root" "agents-init --plugins" $gone)
        if test -n "$_gp"
            set changed 1
            test $verbose -eq 1; and echo $_gp
        end
    end

    #   ─────────────────────────── AGENTS/devlogs ───────────────────────────
    # Standard location for agent development logs; agents-vault backs it up.
    set -l devlogs_dir "$agents_dir/devlogs"
    if not test -d "$devlogs_dir"
        if not mkdir -p "$devlogs_dir"
            echo "$c_err""Error: could not create AGENTS/devlogs$c_reset" >&2
            return 1
        end
        set changed 1
        test $verbose -eq 1; and echo "$c_ok→ Created AGENTS/devlogs/$c_reset"
    end
    test -f "$devlogs_dir/.gitkeep"; or touch "$devlogs_dir/.gitkeep"

    #   ──────────────────────── Auto-commit AGENTS/ ────────────────────────────
    # Purely local: no fetch, no push. This function runs synchronously on
    # every agent launch, and a network round trip there blocks the launch
    # for as long as an unreachable remote takes to time out. Committing
    # never needed one -- see _agents_repo_sync.
    #
    # Every way the commit can fail is an arm of its own. A sync that did
    # not commit means agent-made edits were not captured, so it is a
    # failure rather than a line to walk past -- and the missing `-ne 0`
    # arm was not a cosmetic gap: fish resolves a branchless `if` to 0, so
    # a hook-rejected commit fell straight through to a reported success.
    set -l msg "chore: sync AGENTS repository"
    test $did_init -eq 1; and set msg "chore: initialize AGENTS repository"
    test $migrate -eq 1; and set msg "chore: migrate AGENTS to public mode"
    # 2>/dev/null: a command substitution's stderr does not inherit a
    # caller-scoped redirect on this call (fish quirk), so _agents_repo_sync's
    # own error message leaks past --silent regardless; it is redundant with
    # the $sync_rc-driven echoes just below anyway.
    set -l sync_out (_agents_repo_sync "$agents_dir" "$msg" 2>/dev/null)
    set -l sync_rc $status
    set -l failed 0
    if test $sync_rc -eq 2
        echo "$c_warn→ AGENTS/ has an unresolved rebase; nothing committed$c_reset" >&2
        set failed 1
    else if test $sync_rc -eq 3
        echo "$c_err""Error: could not stage the AGENTS/ changes; nothing recorded (git -C $agents_dir add -A shows why)$c_reset" >&2
        set failed 1
    else if test $sync_rc -ne 0
        echo "$c_err""Error: the AGENTS/ commit failed; nothing recorded$c_reset" >&2
        set failed 1
    else if test -n "$sync_out"
        set changed 1
        test $verbose -eq 1; and echo "$c_ok$sync_out$c_reset"
    end

    #   ─────────────────────────────── --pull ───────────────────────────────
    # Opt-in and explicit: the wrappers pass no flags, so a launch never
    # reaches here. After the commit, so local edits are in the history that
    # gets replayed, and skipped when the commit failed, so a rejected
    # commit is not compounded by a rebase on top of it.
    if set -q _flag_pull; and test $failed -eq 0
        set -l pull_res (_agents_init_pull "$agents_dir")
        set -l pull_rc $status
        if test $pull_rc -eq 1
            echo "$c_err""Error: could not reach the AGENTS/ remote; AGENTS/ is committed locally and was not updated$c_reset" >&2
            set failed 1
        else if test $pull_rc -eq 2
            echo "$c_err""Error: rebase conflict pulling AGENTS/; aborted, local commits are intact$c_reset" >&2
            set failed 1
        else if test $pull_rc -eq 3
            echo "$c_warn→ AGENTS/ has an unresolved rebase; not pulling$c_reset" >&2
            set failed 1
        else if test $pull_rc -eq 4
            echo "$c_err""Error: timeout is unavailable, so the pull cannot be bounded; AGENTS/ was not pulled$c_reset" >&2
            set failed 1
        else if test "$pull_res" = updated
            set changed 1
            test $verbose -eq 1; and echo "$c_ok→ Pulled AGENTS/ from its upstream$c_reset"
        else if test "$pull_res" = current
            test $verbose -eq 1; and echo "$c_dim→ AGENTS/ is up to date with its upstream$c_reset"
        else if test "$pull_res" = no-upstream
            test $verbose -eq 1; and echo "$c_dim→ AGENTS/ has no upstream; nothing to pull$c_reset"
        end
    end

    if test $migrate -eq 1; and test $failed -eq 0; and not set -q _flag_silent
        echo "$c_head→ Migrated to public mode.$c_reset Nothing is committed in the project. Review the new public AGENTS.md file(s) and .gitignore, move anything worth publishing out of AGENTS.local.md, then commit."
    end

    # Quiet summary: one line at the end, only if something actually changed
    if test $quiet -eq 1; and test $changed -eq 1
        if test $did_init -eq 1
            echo "$c_ok→ Initialized AGENTS scaffolding$c_reset"
        else
            echo "$c_ok→ Synced AGENTS scaffolding$c_reset"
        end
    end

    # Explicit, because the branchless `if` above resolves to 0 and would
    # otherwise be this function's exit status.
    test $failed -eq 0
end
