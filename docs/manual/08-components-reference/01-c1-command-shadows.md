---
title: C1 — Command Shadows
---

Disabling `__fish_config_op_aliases` restores standard system behavior for
all of these commands.

    Command / Alias    Active behavior                       Disabled fallback
    ───────────────────────────────────────────────────────────────────────────
    ls                 eza -la --icons --git --header         system ls
    cat                bat syntax-highlighted; dirs → ls      /usr/bin/cat
    cd                 zoxide frecency-based navigation        fish builtin cd
    rm                 moves files to trash (recoverable)     command rm (permanent)
    less               $PAGER → ov → less → more → cat       system less
    du                 duf (disk overview) or dust (dir tree)  system du
    top                btop resource monitor                  system top
    ping               prettyping --nolegend animation        system ping
    ssh                kitten ssh for Kitty logins only       system ssh
    rg                 rg --hyperlink-format=kitty            system rg
    mkdir              verbose path-tree display on creation  mkdir -p silently
    bash               XDG bashrc + $SHELL reset on exit      system bash
    cp / mv            forced -i confirmation prompt          cp / mv unmodified
    wget               -c (resume downloads) except with -O   system wget
    grep/fgrep/egrep   forced --color=auto                    system grep variants
    dir / vdir         forced --color=auto                    system dir / vdir
    help config        intercepts "help config" → config-help  fish builtin help
    export             bash flags (-p, -n, -f), keeps lists    fish stock export
    claude             ensures AGENTS/ is scaffolded before launch      command claude
    edit               multi-editor launcher (GUI/term + fallbacks)  $EDITOR/nvim/nano/vi

When C1 is disabled, `rm` uses bare `command rm` with no wrapper — files
are permanently deleted, not trashed. There is no intermediate safety net.

`history` itself is never shadowed — every function in this config that
reads history depends on its stock builtin semantics. `pretty-history`
(same `aliases-tricks` toggle) is a separate command that prints history
with a timestamp prepended to every entry.

## Machine-readable list

`docs/command-shadows.json` lists every shadow with its replacement, the
toggle that controls it, whether that toggle is on right now, any condition
it needs beyond the toggle (a Kitty terminal, an installed tool), and
whether it can break a pasted or piped command. Agents read it to decide
which commands to call through their bypass instead of the bare name:

    jq -r '.shadows[] | select(.enabled and .breaks_scripts) | .bypass' \
        ~/.config/fish/docs/command-shadows.json

The file is written from `data/command-shadows.tsv` and is not committed.
Interactive shells check it before each prompt and rewrite it in the
background when a universal toggle or the catalog has changed, so it
follows `config-settings` and `set -U` alike. Session (`set -g`) overrides
are left out: they only affect the shell that set them. Run
`__fish_config_shadows_write` to write it by hand.

Agents working outside this repository don't read its `AGENTS.md`. To
point them at the file too, add a rule like this to their global
instructions (for Claude Code, `~/.claude/CLAUDE.md`):

    ## Shadowed commands
    The user's fish shell shadows common commands: ssh logins use kitten ssh
    in Kitty, rm trashes, cp and mv prompt. Before giving a command meant to
    be pasted or piped, read ~/.config/fish/docs/command-shadows.json and
    run any shadow with enabled and breaks_scripts both true through its
    bypass (command ssh). Leave the others bare.

## Sub-categories

`__fish_config_op_aliases` sub-divides into six sub-categories, each with
its own `__fish_config_op_aliases_<slug>` toggle:

## filesystem

`ls`, `cat`, `cd`, `du`, `mkdir`, `rm`, `mv`, `wget`, and `cd`/zoxide navigation --
the everyday filesystem-inspection and -modification shadows.

## search

`rg`, with its Kitty hyperlink formatting.

## network

`ping`, `ssh`, and `yt-dlp` -- shadows that talk to the network.

## monitor

`top` -> `btop`.

## shell-tools

`bash` (XDG bashrc + `$SHELL` reset), `less` (`$PAGER` fallback chain),
the `help config` interception, and `export` (bash's `-p`, `-n` and
`-f` flags; `export PATH=$PATH:/x` keeps every element).

## dev-tools

`claude` (AGENTS/ scaffolding) and `edit` (multi-editor
launcher), plus `agy`.

## For function authors

Calling one of these names bare from inside your own function means the
override runs whenever C1 (or its sub-category) is on — which may not be
what your function wants: a shadow can change stdout (`cat`'s syntax
highlighting, `mkdir`'s tree display), prompt interactively where none is
expected (`cp`/`mv`'s forced `-i`), or reshape output structurally (`ls`'s
icons/columns, `rg`'s hyperlink markers). If your function's logic depends
on stock behavior, bypass the shadow deterministically, regardless of the
toggle state:

    Shadow                  Bypass                        Why
    ─────────────────────────────────────────────────────────────────────────
    ls, cat, rm, less, du,  command <name>                Real external
    top, ping, ssh, rg,                                    binaries — a
    mkdir, bash, cp, mv,                                    real system command
    wget, grep/fgrep/egrep,                                exists to fall
    dir/vdir, claude                                        back to.
    cd                       builtin cd                    The one true
                                                             fish builtin
                                                             in this table.
    help config              __original_help $argv         `help` is neither
                                                             a builtin nor an
                                                             external binary
                                                             (embedded in the
                                                             fish binary
                                                             itself) — see
                                                             conf.d/help.fish
                                                             for why the
                                                             wrapper keeps its
                                                             own backup copy.
    export                   __original_export $argv       Same reason as
                                                             help: the stock
                                                             export is
                                                             embedded too;
                                                             conf.d/export.fish
                                                             keeps the backup.
    edit                     (nothing to bypass to)         Purely our own
                                                             invention, no
                                                             stock command
                                                             exists. Call
                                                             $EDITOR/$VISUAL
                                                             yourself if you
                                                             want a plain
                                                             editor launch.

A function's own doc header records which of these it depends on: see the
`CLASSIFICATION` label (`uses-shadow(...)` / `bypasses-shadow(...)`),
documented in full at
[`docs/function-classification-schema.md`](https://git.rootiest.dev/rootiest/fish-config/src/branch/main/docs/function-classification-schema.md).

