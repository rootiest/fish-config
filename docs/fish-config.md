---
title: FISH-CONFIG
section: 7
header: Fish Shell Configuration User Manual
date: June 2026
author: Rootiest
---

# NAME

fish-config - personal fish shell configuration for Fish 4.x with modern CLI tool integration

# SYNOPSIS

    help config [SECTION]

Open this manual in the best available pager. Optionally jump to a section
by keyword:

    help config keybindings
    help config pkg
    help config abbreviations
    help config logs

The `help config` syntax integrates with fish's built-in help command.
The underlying `config-help` function is also available directly.

# DESCRIPTION

A production-grade Fish shell configuration targeting Fish 4.x. It provides:

- Drop-in replacements for common Unix tools (`ls`, `cat`, `rm`, `du`, `ping`, `less`)
- Deep Kitty and WezTerm terminal integration: tab/window/pane management from
  the command line
- Optional session logging: terminal scrollback, `tmux`/`zellij` panes, and
  `paru`/`yay` output captured to `~/.terminal_history` (off by default; see C5 Logging)
- Automatic Python virtualenv activation on directory change
- Cross-platform package management via pkg and `fish-deps`
- AI scaffolding helpers for Claude Code and Antigravity
- Catppuccin Mocha color theme throughout

The configuration uses a structured file tree:

    ~/.config/fish/
    ├── config.fish                 Main entry point; sets env vars and PATH
    ├── conf.d/                     Snippets sourced at startup
    │   ├── 00-version-check.fish   Warns once if Fish is older than 4.0.0
    │   ├── __fish_config_op_registry.fish  Generated component registry
    │   ├── abbr.fish               All abbreviations
    │   ├── auto-pull.fish          Background git pulls for opted-in repos
    │   ├── autopair.fish           Auto-pair brackets and quotes
    │   ├── bash_expands.fish       Bash-style history expansion
    │   ├── command-shadows.fish    Keeps docs/command-shadows.json current
    │   ├── done.fish               Desktop notifications for long commands
    │   ├── export.fish             Bash-compatible export (-p, -n, -f)
    │   ├── first_run.fish          One-time init: Fisher bootstrap, theme
    │   ├── fzf.fish                fzf key bindings and pickers
    │   ├── help.fish               help command for config topics
    │   ├── key_bindings.fish       Custom key bindings and Vi mode
    │   ├── kitty-watcher-reminder.fish  C5 per-session Kitty watcher reminder
    │   ├── logging-events.fish     C5 event handlers; syncs logging state
    │   ├── pkg-wrappers.fish       Auto-generates paru/yay logging wrappers
    │   ├── puffer.fish             !! / !$ / ./ expansion
    │   ├── session-env-offer.fish  C6 one-time hint about session-env setup
    │   ├── sponge_privacy.fish     Sponge privacy patterns
    │   ├── starship.fish           fish_prompt shell-integration markers
    │   ├── theme.fish              Saves the Catppuccin theme; FZF colors
    │   ├── tmux-logging.fish       C5 starts tmux pipe-pane capture
    │   ├── tricks.fish             PATH, bang-bang helpers, bat man pages
    │   ├── user-dots-completions.fish  Puts your user-dots completions/ first
    │   ├── user-dots-functions.fish  Puts your user-dots functions/ first
    │   ├── wakatime.fish           WakaTime shell hook
    │   ├── zellij-logging.fish     C5 fish_exit handler for zellij
    │   └── zoxide.fish             Zoxide z/zi integration; overrides cd
    ├── functions/                  Custom functions, one per file
    ├── completions/                Tab completion scripts, autoloaded on demand
    ├── scripts/                    Helper scripts and tools
    │   ├── agents-tools/           AGENTS.md git hooks and version-bump
    │   ├── claude-shell-prefix     Restores telemetry opt-outs for claude
    │   ├── clean_progress_log.py   Strips typescript animations for clean logs
    │   ├── cli-agent.md            System prompt for the terminal assistant
    │   ├── config-settings-tui.py  curses front-end for config-settings
    │   ├── kitty-fish-config-watcher.py  Kitty logging watcher
    │   ├── session-env-select.py  curses checkbox picker for session-env select
    │   └── sync-labels.py          Syncs Gitea labels to the GitHub mirror
    ├── data/                       gi templates, word lists, data catalogs
    ├── templates/                  fish-template building blocks
    │   ├── modifiers/              How it runs: args, env, retry, log, ...
    │   ├── presets/                Ready-made recipes: allow-telemetry, ...
    │   └── targets/                What runs: command, fallback, sequence, ...
    ├── themes/                     Catppuccin color themes
    │   ├── catppuccin-frappe.theme     Frappé; Latte on light terminals
    │   ├── catppuccin-latte.theme      Latte (light)
    │   ├── catppuccin-macchiato.theme  Macchiato; Latte on light terminals
    │   └── catppuccin-mocha.theme      Mocha (default); Latte on light terminals
    ├── LICENSES/                   Licence texts for vendored code
    ├── tests/                      Test suite: fish tests/run-tests.fish
    └── docs/                       Offline documentation and man page
        ├── fish-config.md          Generated manual
        ├── fish-config.1           Compiled man page (auto-generated)
        ├── fish-config.index       Section index for help config
        ├── manual/                 Manual source, one file per chapter
        └── site/                   Source for this documentation site

---

# TABLE OF CONTENTS

    1. Configuration Variables
    2. PATH Setup
    3. Key Bindings
    4. Abbreviations
        - Editors
        - Navigation and Listing
        - Git
        - Terminal Windows, Tabs, and Panes
        - Chezmoi
        - Docker
        - Systemctl
        - AI Assistants
        - History Expansion
        - Miscellaneous
        - Shell Aliases
    5. Functions Reference
        - File and Directory
        - Navigation
        - Editors and Viewers
        - Git and Version Control
        - Package Management
        - Dependency Management
        - System and Monitoring
        - Terminal Management
        - Clipboard
        - Network
        - Pager and Logging
        - AI and Developer Tools
        - Media and Utilities
        - Miscellaneous
    6. Dependency Catalog
    7. Customization
    8. Components Reference
        - C1 — Command Shadows
        - C2 — Startup Side-Effects
        - C3 — Key and Environment Overrides
        - C4 — Terminal and Tool Integration
        - C5 — Logging and Capture
        - C6 — Greeting and First-Run UI
    9. Fisher Plugins
    10. Installation
    11. Personalization
    12. Function Templates
    13. Troubleshooting
    14. Viewing This Manual
    15. Testing
    16. Contributing
    17. AI Agent Tooling
    18. Attribution
    19. License

---

# 1. CONFIGURATION VARIABLES

These variables are exported from `config.fish` on every interactive session.
Override them in `local.fish` (see Section 10, Personalization).

## Environment Directories (XDG)

| Variable | Value |
|---|---|
| `XDG_CONFIG_HOME` | `~/.config` |
| `XDG_CACHE_HOME` | `~/.cache` |
| `XDG_DATA_HOME` | `~/.local/share` |
| `XDG_STATE_HOME` | `~/.local/state` |

Tools that respect XDG are directed to these paths rather than polluting `$HOME`.

## Tool Homes (XDG-compliant)

| Variable | Value |
|---|---|
| `CARGO_HOME` | `$XDG_DATA_HOME/cargo` |
| `RUSTUP_HOME` | `$XDG_DATA_HOME/rustup` |
| `GOPATH` | `$XDG_DATA_HOME/go` |
| `BUN_INSTALL` | `$XDG_DATA_HOME/bun` |
| `ANDROID_USER_HOME` | `$XDG_DATA_HOME/android` |
| `NPM_CONFIG_PREFIX` | `$XDG_DATA_HOME/npm-global` |
| `NPM_CONFIG_USERCONFIG` | `$XDG_CONFIG_HOME/npm/npmrc` |
| `GNUPGHOME` | `$XDG_CONFIG_HOME/gnupg` |
| `WAKATIME_HOME` | `$XDG_CONFIG_HOME/wakatime` |
| `CODEIUM_HOME` | `$XDG_CONFIG_HOME/codeium` |
| `NVIDIA_SETTINGS_RW_CONFIG_FILE` | `$XDG_CONFIG_HOME/nvidia/settings` |
| `WGETRC` | `$XDG_CONFIG_HOME/wget/wgetrc`, only when that file exists |

A tool that already keeps data in its default place keeps using it: when
`~/.cargo` exists and `$XDG_DATA_HOME/cargo` does not, `CARGO_HOME` stays unset,
and the same goes for `~/.rustup`, `~/go`, `~/.bun`, `~/.android`, `~/.npmrc`,
`~/.gnupg`, `~/.wakatime.cfg`, `~/.codeium` and `~/.nvidia-settings-rc`.
`NPM_CONFIG_PREFIX` stays unset when `npm` reads `~/.npmrc` and that file sets a
`prefix`. To switch such a tool to the XDG path, move its directory there and
open a new shell. When both exist, the XDG path is used.

On a machine with neither, the XDG path is exported, and the `gnupg` directory is
created with mode 700, since `gpg` does not create it. That part belongs to the
C3 environment sub-category: with `__fish_config_op_overrides_environment` off,
only XDG paths that already exist are exported.

## Editor and Pager

| Variable | Value / Notes |
|---|---|
| `EDITOR` | `nvim` (falls back to `vi` if `nvim` is absent) |
| `VISUAL` | unset by default; set a GUI editor via `local.fish` (the `edit` function falls back to a GUI chain when `VISUAL` is empty) |
| `SUDO_EDITOR` | same as `EDITOR` |
| `PAGER` | `ov` (falls back to `less`) |

## Scrollback History

| Variable | Value / Notes |
|---|---|
| `__fish_scrollback_history_dir` | (unset → `~/.terminal_history`) |
| `__fish_scrollback_history_max_files` | (unset → `100`) |
| `SCROLLBACK_HISTORY_DIR` | `~/.terminal_history` (exported mirror) |
| `SCROLLBACK_HISTORY_MAX_FILES` | `100` (exported mirror) |

The `__fish_scrollback_history_*` universal variables are the fish-style source
of truth — set them via `config-settings` → Paths, or `set -U` directly.
`config.fish` exports the `SCROLLBACK_HISTORY_*` mirrors from them, because the
POSIX wrapper scripts (`paru`/`yay`/`tmux`/`zellij` logging and `_prune_terminal_logs`)
read the exported names from the environment. When the `__fish_` vars are unset,
the documented defaults are exported. `config.fish` deliberately does not create
a global source var, which would shadow the universal and stop live edits from
taking effect.

Scrollback logs accumulate in `SCROLLBACK_HISTORY_DIR` as timestamped files.
When the count exceeds `SCROLLBACK_HISTORY_MAX_FILES` the oldest are pruned
automatically on exit. Use `logs` to browse them interactively.

The directory is kept private: created `700`, with the log files `600`,
regardless of umask. A looser existing directory is tightened silently on its
next use. See the C5 reference in Section 8.

## Colour Output (NO_COLOR)

| Variable | Value / Notes |
|---|---|
| `NO_COLOR` | unset by default. Set to any non-empty value (`1`, `true`, ...) to turn colour off in this configuration's own command output; an empty value does not count |

`NO_COLOR` follows the convention at [no-color.org](https://no-color.org). With it set, the
shared output palette (`__fish_palette`) hands every function empty colour
roles, and the functions that colour their output directly (through
`__fish_color`, a `NO_COLOR`-aware `set_color`) print no escape sequences
either. That covers `--help` text, errors and warnings, `fish-deps` status,
`config-help`, `gi`, `scrub` and the rest of the user-facing functions. The
status marks become words, since without colour a `✔` and a `✘` are easy to
confuse and a screen reader or `grep` cannot tell them apart: `✔`/`✓` print
as `[ok]`, `✘`/`✗` as `[error]` and `⚠` as `[warn]`.

The `config-settings` interface switches to its `mono` style: no colour, with
the selected row in reverse video. Its values are always spelled out (`ON`,
`OFF`, `DEFAULT`), so nothing is lost. A `contrast` style is also available
for low-contrast terminals or low vision: it keeps the colours, replaces the
dim grey and blue with white, and bolds every line. Pick one explicitly with
`config-settings --style color|mono|contrast`, which takes precedence over
`NO_COLOR`.

What it does not change: your prompt and theme, fish's syntax highlighting
(the `fish_color_*` variables), the vendored `fzf`, autopair, done and puffer
plugins, and the output of external tools that colour themselves. Export it from your environment, or put
`set -gx NO_COLOR 1` in `local.fish`, to apply it everywhere.

## Other

| Variable | Value | Notes |
|---|---|---|
| `GPG_TTY` | `$(tty)` | ensures GPG passphrase prompts work; interactive shells with a tty only |
| `CLAUDE_CODE_NO_FLICKER` | `1` | suppress terminal flicker in Claude Code (C3 overrides) |
| `CDPATH` | `. ~/projects ~` | interactive shells only and not exported, so scripts and other programs never see it |
| `__fish_ctrl_arrow_motion` | (unset → token) | set `-U` to `word` for Ctrl+Left/Right stops at each `/` and `.` (see Section 3, Key Bindings) |
| `__fish_empty_enter_git` | (unset → on) | set `-U` to `off` to drop `git status -sb` from the empty-Enter listing in git repos (see Section 3, Key Bindings) |

Opinionated defaults (`CDPATH`, `PAGER`/`MANPAGER`, Vi mode, command shadows,
terminal integrations) can be switched off per category with universal
variables — see Section 7, "Opinionated Components (Minimal Mode)".

## Startup Cache

| Variable | Value | Notes |
|---|---|---|
| `__fish_config_init_cache` | unset (on) | set to `off`/`0`/`false` to stop caching the `fzf --fish` and `direnv hook fish` init output |

Entries live in `$XDG_CACHE_HOME/fish-config/init/` and are invalidated when the
tool binary changes. `__fish_init_cache --clear` removes them. See Section 13,
Troubleshooting.

## Pager Hierarchy

`$PAGER` is set to `ov` when available, falling back to `less`. The `less` wrapper
function extends this into a full chain so anything that calls `less` directly
also benefits:

`$PAGER` → `ov` → `less` → `more` → `cat`

When `bat` is installed, man pages are rendered with syntax highlighting:

| Variable | Value |
|---|---|
| `MANROFFOPT` | `-c` |
| `MANPAGER` | `sh -c 'col -bx \| bat -l man -p'` |

## Integrations

### Zoxide

`cd`, `z`, and `cdi`/`zi` are all mapped to `zoxide`-backed navigation. Tab completions
for `cd` and `z` blend standard directory entries (CWD and `CDPATH`) with frecency
results so both familiar and frequently-visited paths appear in one list. Tab after
`zi` or `cdi` offers the matching directories from the `zoxide` database.

### DirEnv

Automatically loads `.envrc` files on directory change. Takes priority over
the auto-venv logic — if a directory is managed by `direnv`, the auto-venv
activation is skipped entirely.

### Auto Python Venv

When entering a directory that contains a `.venv/`, the virtualenv is activated
automatically and deactivated when you leave the project tree.

### WakaTime

Every shell command is reported to WakaTime for time-tracking, but only when
the `wakatime` CLI (on `$PATH`, or `~/.wakatime/wakatime-cli`) is found. It is
looked up once; with no CLI the hook is never registered and costs nothing.

For each command the hook sends two things: the command word (for example
`git`, never its arguments) as the entity, and a project name. Variable
assignments in front of the command are skipped, so `LANG=C git log` is sent as
`git`, and a word that fish does not know as a command is sent as `unknown`.
Inside a git repository the project is the repository directory name;
elsewhere it is `Terminal`.

Opt-outs:

    FISH_WAKATIME_DISABLED=1    Disable without removing the plugin
    DO_NOT_TRACK=1              Honoured by the hook; the C3 privacy block
                                sets it (and DISABLE_TELEMETRY=1) by default
    DISABLE_TELEMETRY=1         Honoured by the hook
    FISH_WAKATIME_PROJECT=name  Send this constant project name instead of
                                the repository directory name
    FISH_WAKATIME_IGNORE_DNT=1  Override: keep reporting even though
                                DO_NOT_TRACK / DISABLE_TELEMETRY are set

Because the C3 privacy block exports `DO_NOT_TRACK=1` by default, the hook is
silent out of the box while that block is active. To keep WakaTime reporting
on a machine where you want it, set the override once:

    set -U FISH_WAKATIME_IGNORE_DNT 1

This affects only the WakaTime hook. `DO_NOT_TRACK` and `DISABLE_TELEMETRY`
stay exported and keep applying to every other tool. `FISH_WAKATIME_DISABLED`
still switches the hook off regardless of the override. (Alternatively, disable
the C3 privacy block or unset both variables after startup.)

### Tailscale

Full tab completion for the `tailscale` CLI is provided via
`completions/tailscale.fish`, which on the first `tailscale<TAB>` loads
the completions generated by the installed binary
(`tailscale completion fish`), so they always match its version.

### Done Notifications

Desktop notifications fire when a command takes longer than 10 seconds and
the terminal window is not focused. Configured via fish universal variables:

| Variable | Value |
|---|---|
| `__done_min_cmd_duration` | `10000` ms |
| `__done_notification_urgency_level` | `low` |

### Scrollback History

When running inside Kitty, closing a shell session via `exit` saves a timestamped
scrollback snapshot to `SCROLLBACK_HISTORY_DIR`. Files are named:

`scrollback_YYYY-MM-DD_HH-MM-SS.log`

The `paru` and `yay` wrappers (auto-generated in `~/.local/bin/`) run the command
inside a PTY via `script(1)` so download progress bars are preserved on screen,
then render the captured terminal animation down to a clean static log via
`scripts/clean_progress_log.py` (a small terminal-screen emulator that replays
cursor movements, collapses repainted progress frames to their final state,
and preserves ANSI color). If `python3` is unavailable the wrapper falls back to
dropping only the `script(1)` header/footer. Output is saved to:

- `paru_YYYY-MM-DD_HH-MM-SS.log`
- `yay_YYYY-MM-DD_HH-MM-SS.log`

Before pruning, `_scrollback_prune_junk` silently removes empty files, files
with only a single meaningful line (e.g. bare `[exited]` captures), and Kitty
tab-rename prompt captures. Use `exit --no-log` (or `exit -n`) to skip capture.

---

# 2. PATH SETUP

Directories prepended to PATH in this order (first wins):

| Directory | Purpose |
|---|---|
| `~/.local/bin` | Standard user-local executables |
| `~/Applications` | User-installed standalone apps |
| `~/scripts` | Personal shell scripts |
| `$CARGO_HOME/bin` | Cargo binaries (appended — lowest priority) |
| `$GOPATH/bin` | Go binaries from `go install` (appended — lowest priority) |
| `$BUN_INSTALL/bin` | Bun runtime and global packages |
| `$NPM_CONFIG_PREFIX/bin` | Global `npm` packages |
| `~/.lmstudio/bin` | LM Studio CLI |
| `~/.resend/bin` | Resend CLI |
| `~/.fzf/bin` | `fzf` binary (git-installed) |

Where a tool home is unset because the tool already uses its default place (see
Section 1, Tool Homes), that place is used instead: `~/.cargo/bin`, `~/go/bin`,
`~/.bun/bin` and `~/.npm-global/bin`.

Cargo and Go binaries are intentionally appended (lowest priority) to avoid
shadowing system-installed Rust and Go tools.

NOTE: While these directories are merged with your system's existing `$PATH` values, any executables in the prepended directories above will override (shadow) system binaries of the same name.

TIP: This standard PATH setup is gated behind the opinionated component overrides toggle. If you prefer to manage your PATH completely manually, you can disable it by setting `__fish_config_op_overrides` to `0` (or toggle it off in the `config-settings` menu).

---

# 3. KEY BINDINGS

The shell uses Vi key bindings (`fish_vi_key_bindings`). All custom bindings
are active in Insert, Normal, and Visual modes unless noted.

    Binding         Action
    ─────────────────────────────────────────────────────────────────────
    Ctrl+G          Insert the head of the previous command's last path
                    argument. Equivalent to !$:h in Bash.
                    Example: previous = "cd /usr/local/bin"
                             Ctrl+G inserts "/usr/local"

    Ctrl+F          Interactive history substitution. Type old/new then
                    press Ctrl+F to apply s/old/new/ to the previous
                    command. Equivalent to !!:s/old/new/ in Bash.
                    Example: previous = "echo this is a test"
                             type "this is/that was", press Ctrl+F
                             result = "echo that was a test"

    Ctrl+Alt+U      Strip the first token of the current command line,
                    leaving arguments in place with the cursor at the
                    start. Useful for quickly retyping the command. On
                    an empty command line, first recalls the most recent
                    history entry (like Up), then strips its first token.
                    Example: "mkdir new_folder" -> " new_folder"
                    Example: empty line after "cd /home/me" -> " /home/me"

    Ctrl+Alt+W      Remove the last argument of the current command line
                    and leave the cursor where it was, ready to retype.
                    Repeat to pop consecutive arguments. Quoted arguments
                    pop as one token. The command word is never removed
                    (use Ctrl+Alt+U for that). On an empty command line,
                    first recalls the most recent history entry.
                    Example: "cp a b c" -> "cp a b " -> "cp a " -> "cp "

    Ctrl+Alt+=      Evaluate the current command line buffer with
                    Qalculate! (qalc) and print the result inline.
                    Requires qalc to be installed.
                    Example: type "150 * 1.08", press Ctrl+Alt+=
                             prints 162

    Enter           On an empty command line, list the directory: runs
                    ls, or ls; git status -sb inside a git work tree.
                    The command is written into the line first, so it
                    shows on screen and lands in history. Press Space
                    then Enter for a bare fresh prompt instead. In the
                    completion pager or history search, Enter keeps its
                    usual meaning.
                    To run plain ls in git repos too:
                        set -U __fish_empty_enter_git off
                    Erase it to bring the git status back:
                        set -Ue __fish_empty_enter_git

    Ctrl+Enter      Smart execute: runs commands instantly without
                    pressing Enter a second time for certain fast-path
                    commands (speedtest-fast, etc.).

    @@              FZF inline picker. Type @ twice anywhere on the
                    command line to open an fzf picker and replace the
                    @@ with the selection. The @@ must be typed as its
                    own token: "cat @@" triggers it, but "cat@@" does
                    not.

    Ctrl+Left       Move the cursor one whole token (argument) at a
    Ctrl+Right      time, so a path like ~/.claude/AGENTS.md is a single
                    stop. Ctrl+Right at the end of the line accepts the
                    autosuggestion one token at a time.
                    For finer stops at each / and . (and accepting an
                    autosuggestion one directory segment at a time),
                    switch both directions to word motion:
                        set -U __fish_ctrl_arrow_motion word
                    Erase it to return to token motion:
                        set -Ue __fish_ctrl_arrow_motion
                    Takes effect in new shells, or run
                    fish_user_key_bindings in the current one.

    Alt+Left        Move by word, stopping at each / and . so a path
    Alt+Right       is walked one segment at a time (stock fish).
                    Alt+Right at the end of the line accepts the
                    autosuggestion one segment at a time. On an empty
                    command line they step back/forward through the
                    directory history (prevd/nextd) instead.

    Ctrl+Backspace  Delete backwards to the stop Ctrl+Left would move
                    to: one whole token, or one word when
                    __fish_ctrl_arrow_motion is set to word.
                    Example: "cat ~/Documents/test.txt" -> "cat "

    Alt+Backspace   Delete backwards one word, the stop Alt+Left would
                    move to.
                    Example: "cat ~/Documents/test.txt"
                             -> "cat ~/Documents/test."

    Ctrl+Shift+Backspace
    Alt+Shift+Backspace
                    Undelete: restore the most recent Ctrl+Backspace or
                    Alt+Backspace deletion, cursor included. Repeat to
                    restore earlier ones in reverse order. Does nothing
                    once the line has changed in any other way, or on a
                    new command line.
                    Example: "cat " -> "cat ~/Documents/test.txt"

## FZF Bindings

Bundled from `PatrickF1/fzf.fish`.

    Ctrl+R          Search command history
    Ctrl+Alt+F      Search git-tracked files
    Ctrl+Alt+L      Search git log
    Ctrl+Alt+S      Search git status
    Ctrl+V          Search shell variables
    Ctrl+Alt+P      Search running processes

---

# 4. ABBREVIATIONS

Abbreviations expand when you press Space or Enter. They are terminal-aware:
some expand differently in Kitty vs WezTerm vs other terminals.



## 4.1 Editors

    Abbreviation  Description
    ───────────────────────────────────────────────────────────────────
    n               nvim
    nv              nvim
    neovim          nvim
    cdnv            cd ~/.config/nvim
    cdnvn           cd ~/.config/nvim; nvim
    k               kate
    e               edit
    se              sudoedit

## 4.2 Navigation and Listing

    Abbreviation  Description
    ───────────────────────────────────────────────────────────────────
    l               ls
    lS              lss (sort by size)
    lsR             lsr (sort by time, oldest first)
    lX              lx (sort by extension)
    lT              lt (tree, depth 2)
    lsT             lstree (full recursive tree)

## 4.3 Git

    Abbreviation  Description
    ───────────────────────────────────────────────────────────────────
    lg              lazygit
    g               git
    gitig           generate .gitignore
    git-ignore      generate .gitignore

## 4.4 Terminal Windows, Tabs, and Panes

These abbreviations control the terminal emulator. Each has a Kitty
variant and a WezTerm variant; the correct one is inserted based on
`$TERM` or `$TERM_PROGRAM`.

    Abbreviation  Description
    ───────────────────────────────────────────────────────────────────
    editt           Open new tab with nvim (terminal-aware)
    :q              Close current pane/window
    :Q              Close current tab
    :w              New OS window
    :wv             Split pane horizontally (new pane below)
    :wh             Split pane vertically (new pane to the right)
    :wo             Detach current window to its own OS window
    :wot            Move current pane to a new tab
    :t              New tab
    :tl             Set tab title
    :tw             Set window title
    :twk            Rename workspace (WezTerm only)
    :tp             Focus previous tab
    :tn             Focus next tab
    :tgk            New tab at ~/.config/kitty
    :tgn            New tab at ~/.config/nvim
    :tgf            New tab at ~/.config/fish
    :tgh            New tab at ~
    :tgcz           New tab at ~/.local/share/chezmoi
    :tgcm           New tab at ~/.config/chezmoi
    :tgp            New tab at ~/projects
    :tgr            New tab at / (root)
    :wgk            New OS window at ~/.config/kitty
    :wgn            New OS window at ~/.config/nvim
    :wgf            New OS window at ~/.config/fish
    :wgh            New OS window at ~
    :wgzd           New OS window at ~/.local/share/chezmoi
    :wgcz           New OS window at ~/.config/chezmoi
    :wgp            New OS window at ~/projects
    :wgr            New OS window at / (root)
    :wvgk           Split bottom at ~/.config/kitty
    :wvgn           Split bottom at ~/.config/nvim
    :wvgf           Split bottom at ~/.config/fish
    :wvgh           Split bottom at ~
    :wvgcz          Split bottom at ~/.local/share/chezmoi
    :wvgcm          Split bottom at ~/.config/chezmoi
    :wvgp           Split bottom at ~/projects
    :wvgr           Split bottom at / (root)
    :whgk           Split right at ~/.config/kitty
    :whgn           Split right at ~/.config/nvim
    :whgf           Split right at ~/.config/fish
    :whgh           Split right at ~
    :whgcz          Split right at ~/.local/share/chezmoi
    :whgcm          Split right at ~/.config/chezmoi
    :whgp           Split right at ~/projects
    :whgr           Split right at / (root)
    :cdk            cd ~/.config/kitty
    :cdkn           cd ~/.config/kitty; nvim
    :cdn            cd ~/.config/nvim
    :cdnn           cd ~/.config/nvim; nvim
    :cdf            cd ~/.config/fish
    :cdfn           cd ~/.config/fish; nvim
    :cdh            cd ~
    :cdhn           cd ~; nvim
    :cdcz           cd ~/.local/share/chezmoi
    :cdczn          cd ~/.local/share/chezmoi; nvim
    :cdcm           cd ~/.config/chezmoi
    :cdcmn          cd ~/.config/chezmoi; nvim
    :cdp            cd ~/projects/...
    :cdpn           cd ~/projects; nvim
    :cdw            cd ~/.config/wezterm
    :cdwn           cd ~/.config/wezterm; nvim
    :sw             spwin (spawn new OS window)

## 4.5 Chezmoi

    Abbreviation  Description
    ───────────────────────────────────────────────────────────────────
    cm              chezmoi
    cmcd            chezmoi cd
    czcd            chezmoi cd
    cdcm            chezmoi cd
    cdcz            chezmoi cd
    cme             chezmoi edit
    cze             chezmoi edit
    cmad            chezmoi add
    czad            chezmoi add
    cmap            chezmoi apply
    czap            chezmoi apply
    cmrm            chezmoi forget
    cmf             chezmoi forget
    czrm            chezmoi forget
    czf             chezmoi forget
    cmi             chezmoi init
    czi             chezmoi init

## 4.6 Docker

    Abbreviation  Description
    ───────────────────────────────────────────────────────────────────
    dcl             docker context use default
    lzd             ld (lazydocker)
    dcls            docker context ls

## 4.7 Systemctl

    Abbreviation  Description
    ───────────────────────────────────────────────────────────────────
    sc              systemctl
    ssc             sudo systemctl
    scu             systemctl --user
    st              systemctl status
    scs             systemctl start
    scr             systemctl restart
    ssct            sudo systemctl status
    sscs            sudo systemctl start
    sscr            sudo systemctl restart

## 4.8 AI Assistants

    Abbreviation  Description
    ───────────────────────────────────────────────────────────────────
    v               antigravity-ide
    s               wezterm ssh (WezTerm only)
    ag              agy
    ag.             agy .

## 4.9 History Expansion

Bash-style history expansions trigger on Space or Enter. Some are implemented
as abbreviations (e.g. `!*`), while others (`!!`, `!$`, `!.`) are implemented
as keybindings, but they all serve the same purpose.

    Abbreviation  Description
    ───────────────────────────────────────────────────────────────────
    !^              Expand to the first argument of the previous command
    !*              Expand to all arguments of the previous command
    ^old^new^       Interactive typo substitution (replace 'old' with 'new' in previous command)
    !string         Expand to the most recent command starting with 'string'
    !?string?       Expand to the most recent command containing 'string'
    !-n             Expand to the nth-previous command
    !!              Expand to the previous command
    !$              Expand to the last argument of the previous command
    !.              Expand .. to ../.. and so on

## 4.10 Miscellaneous

    Abbreviation  Description
    ───────────────────────────────────────────────────────────────────
    sudu            sudo -s
    kt              kitty (Kitty only)
    c               cat
    /exit           exit
    speedtest-fast  fast-cli
    bl              bd list
    bs              bd sync
    bC              bd create --title
    bsh             bd show
    lb              lazybeads
    open-repo       repo-open
    url-open        open-url

## 4.11 Shell Aliases

These aliases are defined in `conf.d/tricks.fish` via alias (which creates Fish
functions). They are active in all interactive sessions.

    Abbreviation  Description
    ───────────────────────────────────────────────────────────────────
    ..              cd ..
    ...             cd ../..
    ....            cd ../../..
    .....           cd ../../../..
    ......          cd ../../../../..
    dir             dir --color=auto
    vdir            vdir --color=auto
    grep            grep --color=auto
    fgrep           fgrep --color=auto
    egrep           egrep --color=auto
    tarnow          tar -acf
    untar           tar -zxvf
    tb              nc termbin.com 9999
    jctl            journalctl -p 3 -xb

# 5. FUNCTIONS REFERENCE

## 5.1 File and Directory

### cat

    Synopsis:  cat [args...]

    Enhanced cat replacement. Wraps bat for files, giving syntax highlighting
    and line numbers; passes directories to ls; falls back to raw cat for
    ANSI-colored log files, and finally to /usr/bin/cat if bat is not
    installed.

    Arguments:
      args...  Files or directories to display

    Example:
    cat README.md
    cat ~/projects/myapp

**Dependencies:** `bat`

**Classification:** `uses-shadow(ls)`, `bypasses-shadow(cat)`

### copy

    Synopsis:  copy <source> <dest>

    Wrapper for cp that strips trailing slashes from source directories,
    preventing unwanted nested copies when the destination already exists.

    Arguments:
      source  Source file or directory
      dest    Destination path

    Example:
    copy ./mydir/ ~/backup
    copy ./mydir/ ~/backup    # copies mydir INTO backup, not backup/mydir/

**Classification:** `bypasses-shadow(cp)`

### cp

    Synopsis:  cp [args...]

    Wraps cp so it asks before overwriting: it passes -i, as the old
    cp -i alias in conf.d/tricks.fish did. A flag you pass after it, such
    as -f or -n, still wins.

    It is a function rather than an alias because an alias is itself a
    function named cp and would shadow this one.

    Opinionated component (C1): when disabled via __fish_config_op_aliases
    or its aliases/filesystem sub-category (__fish_config_op_aliases_filesystem),
    behaves exactly like bare command cp, with no -i.

    Arguments:
      args...  Arguments forwarded to standard cp

    Exit Status:
      Standard cp exit status.

    Example:
    cp notes.txt notes.bak

**Classification:** `bypasses-shadow(cp)`

### du

    Synopsis:  du [--disk|--dir|--dua] [args...]

    Smart disk-usage dispatcher. Without flags, routes to the most appropriate
    tool by context; explicit flags force one. Falls back to system du when the
    preferred tool is not installed.

    Arguments:
      --disk   Force duf  (disk-level free/used overview)
      --dir    Force dust (per-directory tree breakdown)
      --dua    Force dua  (fast interactive space analyzer)
      args...  Files/directories or flags forwarded to the selected tool

    Example:
    du ~/Downloads
    du --disk

**Dependencies:** `duf`, `dust`, `dua`

**Classification:** `bypasses-shadow(du)`

### dusize

    Synopsis:  dusize [dir]

    Shows a human-readable disk usage summary using du -sh. Defaults to the
    current directory if no argument is given.

    Arguments:
      dir  Directory to summarize (defaults to current directory)

    Example:
    dusize ~/Downloads
    dusize ~/Videos

**Classification:** `uses-shadow(du)`

### lD

    Synopsis:  lD [args...]

    Lists only directories in long format with icons and hyperlinks. Uses eza,
    falls back to lsd, then to system ls.

    Arguments:
      args...  Arguments forwarded to the listing command

    Exit Status:
      Exit status of eza, lsd, or ls, whichever ran

    Example:
    lD ~/projects

**Dependencies:** `eza`, `lsd`

**Classification:** `bypasses-shadow(ls)`

### ls

    Synopsis:  ls [args...]

    Lists all files in long format with icons and hyperlinks. With eza, also
    shows a header row, octal permissions, Git status, extended attributes,
    and line counts (eza 0.23.5+), with gradient size coloring. Falls back to
    lsd, then to system ls.

    Scripts and other non-interactive shells get system ls unchanged, so its
    output can be parsed and it never reads the script's stdin.

    Arguments:
      args...  Arguments forwarded to the listing command

    Example:
    ls ~/projects
    ls
    ls -a ~/projects

**Dependencies:** `eza`, `lsd`

**Classification:** `bypasses-shadow(ls)`

### lsr

    Synopsis:  lsr [args...]

    Lists files sorted by modification time in reverse (oldest first), one
    per line with icons. Uses eza, falls back to lsd, then to system ls.

    Arguments:
      args...  Arguments forwarded to the listing command

    Exit Status:
      Exit status of eza, lsd, or ls, whichever ran

    Example:
    lsr ~/projects

**Dependencies:** `eza`, `lsd`

**Classification:** `bypasses-shadow(ls)`

### lss

    Synopsis:  lss [args...]

    Lists all files sorted by size in long format with gradient color scaling.
    Uses eza, falls back to lsd, then to system ls.

    Arguments:
      args...  Arguments forwarded to the listing command

    Exit Status:
      Exit status of eza, lsd, or ls, whichever ran

    Example:
    lss ~/downloads

**Dependencies:** `eza`, `lsd`

**Classification:** `bypasses-shadow(ls)`

### lstree

    Synopsis:  lstree [args...]

    Displays a full recursive tree of the current directory with icons.
    Uses eza, falls back to lsd, then to system ls -R.

    Arguments:
      args...  Arguments forwarded to the listing command

    Exit Status:
      Exit status of eza, lsd, or ls, whichever ran

    Example:
    lstree ~/projects/myapp

**Dependencies:** `eza`, `lsd`

**Classification:** `bypasses-shadow(ls)`

### lt

    Synopsis:  lt [args...]

    Displays a directory tree limited to depth 2 with icons. Uses eza,
    falls back to lsd, then to system ls -R.

    Arguments:
      args...  Arguments forwarded to the listing command

    Exit Status:
      Exit status of eza, lsd, or ls, whichever ran

    Example:
    lt ~/projects

**Dependencies:** `eza`, `lsd`

**Classification:** `bypasses-shadow(ls)`

### ltr

    Synopsis:  ltr [args...]

    Lists all files sorted by modification time in reverse (oldest first) in
    long format with age-based gradient color scaling. With eza, timestamps
    are relative (e.g. "2 hours"). Falls back to lsd, then to system ls.

    Arguments:
      args...  Arguments forwarded to the listing command

    Exit Status:
      Exit status of eza, lsd, or ls, whichever ran

    Example:
    ltr ~/projects

**Dependencies:** `eza`, `lsd`

**Classification:** `bypasses-shadow(ls)`

### lx

    Synopsis:  lx [args...]

    Lists all files sorted by file extension in long format with icons. Uses
    eza, falls back to lsd, then to system ls -lX.

    Arguments:
      args...  Arguments forwarded to the listing command

    Exit Status:
      Exit status of eza, lsd, or ls, whichever ran

    Example:
    lx ~/projects

**Dependencies:** `eza`, `lsd`

**Classification:** `bypasses-shadow(ls)`

### mkcd

    Synopsis:  mkcd [-s | --silent] <dir>

    Creates a directory (including any missing parent directories) and
    immediately changes into it. Prints a tree of created directories by
    default, or suppresses output with -s. Delegates creation to
    _fish_mkdir_p.

    Arguments:
      -h, --help    Show usage help
      -s, --silent  Suppress directory creation output
      <dir>         Directory to create and enter

    Exit Status:
      0  Directory created (or already existed) and entered successfully
      1  Directory creation or cd failed

    Example:
    mkcd ~/projects/myapp
    mkcd ~/projects/newapp/src

**Dependencies:** `_fish_mkdir_p`

**Classification:** `bypasses-shadow(cd)`

### mkdir

    Synopsis:  mkdir [args...]

    Interactive wrapper around mkdir that calls _fish_mkdir_p for each
    directory argument to display created path components. Falls back to
    command mkdir -p when flags (e.g. -m 755) are present, and to plain
    command mkdir in non-interactive contexts.

    Arguments:
      args...  Directories to create, or flags passed through to command mkdir

    Example:
    mkdir ~/projects/myapp/src

**Dependencies:** `_fish_mkdir_p`

**Classification:** `bypasses-shadow(mkdir)`

### mv

    Synopsis:  mv [args...]

    Wraps mv to automatically collapse nested directories of the same name.
    When extracting archives results in redundant structures (e.g.,
    themes/themes/), calling mv themes/themes themes will gracefully
    move the inner contents up one level and remove the empty outer shell.

    Also owns the confirmation prompt: it passes -i, so mv asks before
    overwriting. A flag you pass after it, such as -f or -n, still wins, as
    it did with the old mv -i alias in conf.d/tricks.fish.

    Opinionated component (C1): when disabled via __fish_config_op_aliases
    or its aliases-tricks sub-category (__fish_config_op_aliases_filesystem),
    behaves exactly like bare command mv, with no -i.

    Arguments:
      args...  Arguments forwarded to standard mv

    Exit Status:
      0   Operation succeeded
      >0  Standard mv failure, or failed to collapse directory

    Example:
    mv ~/.config/btop/themes/themes ~/.config/btop/themes

**Classification:** `bypasses-shadow(mv)`

### poke

    Synopsis:  poke <file> [file...]

    Creates files using touch, automatically creating any missing parent
    directories via _fish_mkdir_p with tree output.

    Arguments:
      file  One or more file paths to create

    Exit Status:
      0  Files created
      2  No file argument provided

    Example:
    poke ~/projects/new/src/main.fish

**Dependencies:** `_fish_mkdir_p`

### rg

    Synopsis:  rg [args...]

    Wraps ripgrep with --hyperlink-format=kitty when running inside Kitty
    terminal, enabling clickable file links in search results. Falls back
    to plain rg on other terminals.

    Arguments:
      args...  Arguments forwarded to ripgrep

    Example:
    rg "TODO" src/
    rg "fish_greeting" ~/.config/fish/
    rg -l "TODO" ~/projects/myapp

**Classification:** `bypasses-shadow(rg)`

### rm

    Synopsis:  rm [-e [options] | -S | args...]

    Enhanced rm that routes deletions through trash when safe. With no
    arguments, lists current trash contents and their total size, with
    the files/info breakdown. -e/--empty empties the trash
    (with optional trash-empty sub-arguments). -S/--secure permanently
    deletes via rm -rf and triggers fstrim. Plain paths and -r/-R are sent
    to trash put; any other flags fall back to system rm.

    Opinionated component (C1): when disabled via __fish_config_op_aliases
    (or the __fish_config_opinionated master), behaves exactly like bare
    command rm — no wrapper, no trash, no trapping.

    Arguments:
      (none)              List current trash contents and total size
      -e, --empty [opts]  Empty the trash; opts forwarded to trash empty
      -S, --secure        Permanently delete targets and run fstrim (irreversible)
      -r, -R, --recursive Forwarded to trash put alongside path arguments
      args...             Files or paths to trash or remove

    Exit Status:
      0  Operation succeeded
      1  trash put failed or file not found

    Notes:
      Falls back to /usr/bin/rm when trash is unavailable.

    Example:
    rm file.txt
    rm -e
    rm -S sensitive_key.pem

**Dependencies:** `trash`, `__rm_trash_size`

**Classification:** `bypasses-shadow(rm)`, `destructive`

### scrub

    Synopsis:  scrub [-a] [-d] [-h]

    Recursively finds and removes OS metadata, editor artifacts, compiler
    garbage, and dev caches from the current directory using fd. Routes
    deletions through the custom rm function, trashy, trash-cli, or system
    rm -rf in that priority order. Aggressive mode adds node_modules, logs,
    IDE directories, and AI tool artifacts.

    Arguments:
      -a, --aggressive  Also purge node_modules, *.log, .cache, .idea, AI artifacts
      -d, --dry-run     Show targets without deleting
      -h, --help        Show usage help

    Exit Status:
      0  Sweep completed (or dry run shown)
      1  fd not found
      2  Unknown argument

    Example:
    scrub
    scrub -a
    scrub -d

**Dependencies:** `fd`, `trash`

**Classification:** `uses-shadow(rm)`, `bypasses-shadow(rm)`, `destructive`

### wget

    Synopsis:  wget [args...]

    Wraps wget so it resumes a partial download: it passes -c, unless you
    name the output file with -O or --output-document. There wget would
    append to whatever the file already holds; without -c it replaces it.

    Opinionated component (C1): when disabled via __fish_config_op_aliases
    or its aliases/filesystem sub-category (__fish_config_op_aliases_filesystem),
    behaves exactly like bare command wget, with no -c.

    Arguments:
      args...  Arguments forwarded to standard wget

    Exit Status:
      Standard wget exit status.

    Notes:
      With -c, a complete file is kept rather than fetched again. To replace
      one that changed on the server, name it with -O or run command wget.

    Example:
    wget https://example.com/image.iso
    wget -O settings.conf https://example.com/settings.conf

**Classification:** `bypasses-shadow(wget)`, `network`

## 5.2 Navigation

### cdi

    Synopsis:  cdi [query]

    Alias for zi — opens zoxide's interactive directory picker for jumping to
    frequently-visited directories using fzf.

    Arguments:
      query  Optional search term to pre-filter the directory list

    Example:
    cdi myproject

**Dependencies:** `zoxide`

### clone

    Synopsis:  clone [args...]

    Alias for clone-in-kitty that clones a repository into a new Kitty terminal
    window. Only works inside the Kitty terminal.

    Arguments:
      args...  Arguments forwarded to clone-in-kitty (typically a repo URL)

    Exit Status:
      0  Repository cloned
      1  Not running inside Kitty terminal, or clone-in-kitty isn't available

    Example:
    clone https://github.com/user/repo.git

**Dependencies:** `clone-in-kitty`

### clonet

    Synopsis:  clonet [args...]

    Alias for clone-in-kitty --type=tab that clones a repository into a new
    Kitty terminal tab. Only works inside the Kitty terminal.

    Arguments:
      args...  Arguments forwarded to clone-in-kitty (typically a repo URL)

    Exit Status:
      0  Repository cloned
      1  Not running inside Kitty terminal, or clone-in-kitty isn't available

    Example:
    clonet https://github.com/user/repo.git

**Dependencies:** `clone-in-kitty`

## 5.3 Editors and Viewers

### edit

    Synopsis:  edit [-V|-t] [-e EDITOR] [-c] [-x TEXT] [-n] [-v|-s] [FILE...]

    Opens files in a text editor, choosing a terminal or GUI editor and
    resolving a rich chain of fallbacks. With no --visual/--terminal flag the
    mode is auto-detected: interactive terminals get the terminal editor
    ($EDITOR), while detached invocations (desktop shortcuts) get the GUI
    editor ($VISUAL). Clipboard contents and literal strings can be opened as
    throwaway temp files. Editor output is suppressed unless --verbose.

    GUI fallback chain:      zed → antigravity-ide → code → kate → kwrite →
                             gnome-text-editor → gedit
    Terminal fallback chain: nvim → vim → micro → nano → vi

    Arguments:
      FILE...           Files to open (any number)
      -V, --visual      Force the GUI editor ($VISUAL or fallbacks)
      -t, --terminal    Force the terminal editor ($EDITOR or fallbacks)
      -e, --editor=X    Use a specific editor binary X
      -c, --clipboard   Open the clipboard contents (as a temp file)
      -x, --text=STR    Open STR as the contents of a new temp file
      -n, --new         Force a new window/instance (best-effort, where supported)
      -v, --verbose     Print the launch command and let editor output through
      -s, --silent      Suppress all output, including the editor's
      -h, --help        Show this help message

    Exit Status:
      0  Editor launched successfully
      1  No editor found, or clipboard read failed
      2  Unknown option, or conflicting flags

    Example:
    edit notes.txt
    edit --visual ~/.config/fish/config.fish
    edit --terminal --new todo.md
    edit --editor=code --clipboard
    edit --text="hello world"

**Dependencies:** `p`, `nano`, `nvim`

**Classification:** `bypasses-shadow(rm)`

### fc

    Synopsis:  fc [command_prefix]

    Edits the last shell command -- or the most recent one matching a
    prefix -- in $EDITOR, then executes the result. Bash-style fc
    behaviour. $EDITOR may carry arguments (e.g. "code --wait"); falls back
    to vi when unset. Multi-line commands keep their newlines, the scratch
    file is private (mode 600) and always removed. An empty buffer, or an
    editor that exits with an error (:cq in vim), aborts without executing.
    Earlier fc calls are never offered for editing.

    Arguments:
      command_prefix   Edit the newest command that starts with this

    Exit Status:
      0  The edited command was queued for execution
      1  History lookup found nothing, the editor failed, or the buffer was
         left empty

    Example:
    fc
    fc git

**Classification:** `bypasses-shadow(rm)`, `self-limiting(cat)`

### less

    Synopsis:  less [args...]

    Pager wrapper that tries $PAGER, then ov, then less, then more, then cat
    as fallbacks in that order.

    Arguments:
      args...  Files or options forwarded to the pager

    Example:
    less /var/log/syslog

**Dependencies:** `ov`, `more`

**Classification:** `bypasses-shadow(cat,less)`

### md

    Synopsis:  md [-r] [--foreground] [marktext-args...] [FILE...]

    Opens files in MarkText, detached from the terminal so the shell stays
    usable and the editor survives closing the window that launched it.

    Every argument is forwarded to marktext untouched except the two flags
    below, which md consumes itself. marktext's own flags (--new-window,
    --safe, --disable-gpu, ...) therefore work exactly as documented in
    marktext --help.

    Flags whose entire purpose is terminal output -- --version, -v/--verbose
    and --debug -- imply --foreground, since backgrounding them would send
    the output you asked for to /dev/null.

    --read-only sandboxes the editor with firejail so saving fails instead of
    overwriting the file. MarkText has no read-only mode of its own.

    Arguments:
      FILE...            Markdown files to open
      -r, --read-only    Open sandboxed, with every named file bound read-only
      --foreground       Run in the foreground; do not detach
      -h, --help         Show this help message

    Exit Status:
      0  MarkText launched (or, with --foreground, exited successfully)
      1  --read-only was requested without firejail or without an existing file

    Notes:
      This file is autoloaded, so it never shadows an md function or alias
      defined elsewhere -- fish only looks here when nothing named md exists.
      A real md *binary* would be shadowed, so md hands off to it verbatim
      whenever marktext is not installed.

    Example:
    md README.md
    md --read-only NOTES.md
    md --foreground --debug draft.md
    md --new-window one.md two.md

**Dependencies:** `marktext`, `firejail`, `bkg`

**Classification:** `uses-shadow(mkdir)`

### rawfish

    Synopsis:  rawfish [args...]

    Launches a Fish shell with NO_TMUX=1 set, bypassing any tmux
    auto-attach or session management hooks.

    Arguments:
      args...  Arguments forwarded to fish

    Example:
    rawfish

**Dependencies:** `fish`

### view

    Synopsis:  view [args...]

    Opens files in nvim read-only mode (-R). Falls back to less if nvim
    is not installed.

    Arguments:
      args...  Files or options forwarded to nvim -R or less

    Example:
    view /etc/fstab

**Dependencies:** `nvim`

**Classification:** `uses-shadow(less)`

## 5.4 Git and Version Control

### auto-pull

    Synopsis:  auto-pull [list]
               auto-pull add [PATH]
               auto-pull remove <NAME|PATH>
               auto-pull status

    Manages the auto-pull registry: the list of repositories that are
    background fast-forwarded when you enter them (see conf.d/auto-pull.fish
    and _auto_pull_sync). The fish-config repo is always covered as a baseline
    and does not need to be added. The registry is a plain text file, one
    absolute git-toplevel path per line, stored machine-locally at
    $__fish_user_dots_path/auto-pull.list (defaults to
    ~/.config/.user-dots/fish/auto-pull.list) and never committed.

    Registry management works regardless of the C2 auto-execution guard; only
    the background sync itself is gated by __fish_config_op_autoexec.

    Arguments:
      list               Show registered repos (default when no subcommand given)
      add [PATH]         Register PATH's git root; defaults to the current repo
      remove <NAME|PATH> Unregister by basename or exact path
      status             Show enabled/disabled state, repo count, and registry path
      help, -h, --help   Show this help message

    Exit Status:
      0  Subcommand succeeded, or help was shown
      1  Target is not a git repo, or target not registered
      2  Unknown subcommand, or remove without a NAME|PATH

    Example:
    cd ~/src/qmk_firmware; and auto-pull add
    auto-pull add ~/work/api
    auto-pull list
    auto-pull remove qmk_firmware

**Dependencies:** `git`

### branch

    Synopsis:  branch <branch_name>

    Switches to a local git branch, creating it if it does not already
    exist. Extra arguments are forwarded to git checkout.

    Arguments:
      branch_name   Branch to switch to or create

    Exit Status:
      0  Branch checked out or created
      1  Not inside a git work tree

    Example:
    branch feature/new-ui

**Dependencies:** `git`

### gi

    Synopsis:  gi [-h] [-b] [-p] [-o] [-s] [-f] [-c TEMPLATE] [-l] [targets...]

    Generates .gitignore content by querying the gitignore.io API. Appends
    results to the repository's .gitignore with MD5-based deduplication —
    patterns already present are not re-appended — or prints to stdout with
    -o/--stdout. Boilerplate mode uses $GITIGNORE_BOILERPLATE if set, a
    -c/--custom template if given, or falls back to the bundled standard
    template (data/gi/boilerplate.gitignore) when neither is configured.
    Supports generic boilerplate and interactive prompt modes.

    Arguments:
      -h, --help         Show help message
      -d, --description  Show the function description
      -l, --list         List all supported targets from the API
      -b, --boilerplate  Append boilerplate (implied by -c)
      -p, --prompt       Prompt for patterns to append
      -o, --stdout       Print generated content to stdout instead of .gitignore
      -s, --silent       Suppress progress output (errors and prompts still show)
      -f, --force        Bypass prompts, proceeding with the default action
      -c, --custom PATH  Use PATH as the boilerplate template instead of
                          $GITIGNORE_BOILERPLATE
      targets            Comma- or space-separated list of language/tool names

    Exit Status:
      0  Patterns appended, or resolved with -o/--stdout or -l/--list
      1  Not in a git repository, API fetch failed, or curl is not installed
      2  Unknown option

    Returns:
      With -o/--stdout, the fetched .gitignore pattern text, printed to stdout.
      With -l/--list, the supported target list, printed to stdout.

    Example:
    gi python,venv
    gi -b -p
    gi -o node > .gitignore
    gi -f              # skip prompt, proceed with no patterns
    gi -c ~/my-template.gitignore

**Dependencies:** `curl`, `md5sum`, `md5`, `gitignore-scrub`

**Classification:** `self-limiting(grep,cat)`, `network`, `blocking-prompt`

### git-clean

    Synopsis:  git-clean [-h] [-f]

    Deprecated: use git-sweep. Prints a notice on stderr, then runs
    git-sweep --local-only, which keeps git-clean's old scope (it never
    touched remote branches) with git-sweep's merge detection. Branches are
    now also deleted when fully merged, not only when their remote branch
    is gone, and rebase and squash merges count as merged.

    Not the built-in git clean, which deletes untracked files.

    Arguments:
      -h, --help   Show help message
      -f, --force  Passed on as git-sweep --force

    Exit Status:
      0  Cleanup complete
      1  A branch could not be deleted
      2  Unknown option or unexpected argument

    Example:
    git-clean --force
    git-clean

**Dependencies:** `git-sweep`

**Classification:** `network`, `destructive`

### git-sweep

    Synopsis:  git-sweep [-n] [-f] [-l] [-r <remote>] [-k <branch>]...

    Sweeps up after merged work. Fetches and prunes the remote,
    fast-forwards the local default branch, and deletes every branch whose
    content is already in the default branch:

      - Local branches merged into <remote>/<default>, by any strategy:
        merge commit, fast-forward, rebase, or squash.
      - Local branches whose remote branch is gone. Gone branches with
        unmerged commits are kept unless -f is given.
      - Remote branches merged into <remote>/<default>, unless they are the
        head of an open pull request (a local branch tracking one is kept
        too).

    Open pull requests are listed with whatever is available: gh, gt or
    glab, else curl with a token from the environment that belongs to the
    remote's host, else anonymous curl for a public repository. If none of
    them works, remote branches are listed but not deleted. Local cleanup
    never needs any of them.

    Never deleted: the default branch, main, master, develop, dev, trunk,
    staging, production, gh-pages, release/*, any -k branch, branches
    checked out in another worktree, local branches created but never
    committed to, and any branch with unmerged commits whose remote branch
    still exists. Unmerged remote branches are never deleted, even with -f.

    If the current branch is deleted, git-sweep switches to the default
    branch first. In a linked worktree, when the default branch is checked
    out in another one, it detaches this worktree at <remote>/<default>
    instead and leaves the other alone. The branch is kept if tracked files
    have uncommitted changes, or if git refuses to switch.

    If the fetch fails, git-sweep carries on offline against the last
    fetched state and skips remote deletion: anything merged into a stale
    <remote>/<default> is merged into the current one too.

    Every local deletion prints the branch's last commit, so it can be
    restored with git branch <name> <sha>.

    Arguments:
      -n, --dry-run        Print the plan; fetch, but change nothing else
      -f, --force          Also delete gone local branches with unmerged commits
      -l, --local-only     Never delete remote branches
      -r, --remote NAME    Remote to sync and prune (default: origin)
      -k, --keep BRANCH    Never delete BRANCH, local or remote; repeatable
      -h, --help           Show this help message

    Exit Status:
      0  Cleanup complete, or a dry run (-n) finished
      1  A deletion failed (e.g. branch protection on the remote)
      2  Unknown option, unexpected argument, not a git work tree, or no
         default branch could be found

    Notes:
      The same checks drive the prune-it skill in rootiest-ai, so an agent
      and this function make the same decisions.

    Example:
    git-sweep --dry-run
    git-sweep
    git-sweep --force --keep wip/experiment

**Dependencies:** `git`, `_git_sweep_merged`, `_git_sweep_open_prs`

**Classification:** `network`, `destructive`

**Used by:** `git-clean`

### gitignore-scrub

    Synopsis:  gitignore-scrub [-h] [-r] [-w | -f | -i]

    Finds files that are tracked by git but now match a .gitignore pattern
    (git ls-files -ci --exclude-standard) and offers to untrack them. In the
    default interactive mode, prompts once for all matches and runs
    git rm --cached on confirmation; a decline is remembered per-path in the
    repo's local git config (gitignore-scrub.skip) so the same file is not
    asked about again. -w/--warn is read-only: prints a Warning line per
    match and makes no changes, meant for non-interactive callers such as a
    git hook. -f/--force skips the prompt and untracks every match
    immediately. -i/--individual prompts once per file instead of once for
    the whole group. -w, -f, and -i are mutually exclusive. -r/--reset
    clears the repo's skip list first (combinable with any mode), so
    previously declined files are reconsidered. Silently does nothing on a
    repo with more tracked files than $GITIGNORE_SCRUB_LIMIT (default
    5000), to avoid adding latency to huge repos.

    Arguments:
      -h, --help        Show help message
      -r, --reset       Clear the remembered skip list before checking
      -w, --warn        Read-only: print warnings instead of prompting, make no changes
      -f, --force       Untrack every match immediately, no prompt
      -i, --individual  Prompt once per file instead of once for the whole group

    Exit Status:
      0  Clean, or a prompt/force run was handled
      1  Not a git repository, or (-w only) unconfirmed matches were found
      2  Unknown option, or more than one of -w, -f and -i

    Example:
    gitignore-scrub
    gitignore-scrub --warn
    gitignore-scrub --force
    gitignore-scrub --individual
    gitignore-scrub --reset

**Dependencies:** `git`

**Classification:** `blocking-prompt`

**Used by:** `gi`

### gitui

    Synopsis:  gitui [args...]

    Launches gitui with the Catppuccin Frappe theme (frappe.ron), passing any
    additional arguments through to the gitui command.

    Arguments:
      args...  Arguments forwarded to the gitui command

    Exit Status:
      1  gitui is not installed
      *  Exit status of gitui otherwise

    Example:
    gitui

**Dependencies:** `gitui`

**Used by:** `gitui`

### gitup

    Synopsis:  gitup [args...]

    Fetches updates from the remote and shows git status. Extra arguments
    are forwarded to git fetch.

    Arguments:
      args...   Forwarded verbatim to git fetch

    Exit Status:
      0  Fetch and status succeeded
      1  Not inside a git work tree

    Example:
    gitup
    gitup --all

**Dependencies:** `git`

**Classification:** `network`

### hist

    Synopsis:  hist

    Searches fish history interactively using fzf, inserts the selected command
    into the command line, and copies it to the clipboard via wl-copy, xclip,
    or win32yank (WSL2).

    Exit Status:
      0  Command selected and inserted, or fzf was cancelled
      1  Disabled by __fish_config_op_integrations, or fzf is not installed
      2  Unexpected argument (takes none)

    Example:
    hist

**Dependencies:** `fzf`, `_fish_clipboard_copy`

### mkrep

    Synopsis:  mkrep [--cd | --no-cd] [--mkdir | --no-mkdir] [--git | --no-git]
                     [-c | --clean | --no-clean] [--strict] [-l | --local]
                     [-v | --verbose] [-s | --silent] [--template <path>]
                     [--branch <name>] [--remote <url>] [--new-remote [<cmd>]]
                     [--server <type>] [--check-existing] [-y | --yes]
                     [--name <name>] [-h | --help] <dir>

    Creates a directory, cds into it, and git-inits it -- mkcd plus a git
    repo in one step. All three actions are on by default and each has a
    --no-* flag to skip it, plus a same-named flag to force it back on. If
    both a flag and its --no- counterpart are given, --no- wins.

    --clean removes an existing target directory before recreating it,
    for a guaranteed-fresh start; --strict instead refuses to proceed if
    the directory already exists. The two compose: --clean runs first, so
    --clean --strict together is not a contradiction -- strict sees an
    empty slot because clean just emptied it.

    -l/--local forces strictly local action: any flag or environment
    variable that would link to, create, or check a remote (--remote,
    --new-remote, --server, --check-existing, $GIT_SERVER, $GITEA_URL,
    $GITEA_HOST, $GITLAB_URL, $GITLAB_HOST, $MKREP_REMOTE_CMD) is
    overridden and ignored. Even when passed alongside conflicting remote
    flags like --server or --remote, -l/--local takes precedence and
    proceeds with local directory creation and git initialization without
    erroring or contacting any forge.

    --remote links an already-existing remote (git remote add origin
    <url>) -- it does not create anything. Linking is idempotent: an origin
    already pointing at that URL is reported and accepted, so rerunning
    mkrep against the same target, or pointing it at a checkout that is
    already linked, succeeds instead of failing on "remote origin already
    exists". An origin pointing somewhere else is an error, not a silent
    repoint. --new-remote creates one first
    by running a shell command template in the new repo directory, then
    nothing further is needed since the template itself does the linking
    (e.g. gh repo create {name} --source=. --remote=origin --push).
    Three placeholders are substituted in a template: {name} (--name, or
    the target directory's basename), {user} ($USER), and {server} (the
    resolved server base URL, gitea/gitlab only). Since --server cannot be
    combined with --new-remote, {server} there comes from $GIT_SERVER plus
    its _URL/_HOST variable; a template using {server} with no base URL
    resolved is an error rather than a literal {server}. Each value is
    shell-escaped as it is inserted, so a directory named a;touch X reaches
    the command as the literal text a;touch X and runs nothing extra; for the
    same reason a template must not put quotes around a placeholder. Pass a
    command after --new-remote (--new-remote <cmd> or --new-remote=<cmd>) to
    use it for this call only; with no command it falls back to
    $MKREP_REMOTE_CMD. The space form is recognized when exactly two
    operands follow, the first being the command; a bare --new-remote
    followed by a single operand treats that operand as <dir>. --remote and
    --new-remote are mutually exclusive, and either requires --git.

    --server <type> (gitea, gitlab, or github) picks a host without an
    explicit --remote/--new-remote: resolve its base URL from
    $GITEA_URL/$GITEA_HOST (gitea) or $GITLAB_URL/$GITLAB_HOST (gitlab),
    preferring the _URL form when both are set. _URL is used as-is and
    must include its scheme (https://git.example.com); _HOST is bare
    (git.example.com) and gets https:// prepended. Then run
    $MKREP_REMOTE_CMD or that type's built-in default template. With no
    --server, --remote, or --new-remote, $GIT_SERVER picks the type the
    same way (invalid values are rejected the same as an invalid
    --server) -- $GITEA_URL/$GITEA_HOST/$GITLAB_URL/$GITLAB_HOST only ever
    supply the base URL, never the type on their own, so setting one for
    an unrelated tool (an API token helper, say) can't turn a plain mkrep
    call into a remote-creating one. This auto-detect path is silent (no
    error) under --no-git; --server itself still requires --git, and
    --server together with --remote or --new-remote is an error. Either
    way, before creating anything mkrep checks whether
    <user>/<name> already exists on that host: if so, it links to the
    existing repo instead of creating one; if not, it creates the repo
    and reports the new remote's URL. --check-existing runs just that
    check and reports the result without creating or linking anything; it
    requires a resolved server and is mutually exclusive with --remote
    and --new-remote.

    Creating a repository on a live forge is the only outward-facing thing
    mkrep does, and on the $GIT_SERVER path an exported variable is all it
    takes to reach it -- so a plain mkrep call, which reads as purely
    local, would otherwise make a repo on a server without ever saying so.
    That case therefore asks for confirmation first, defaulting to no.
    Declining leaves the local repo in place with no remote and still
    exits 0. Linking an existing repo is not affected, and neither is an
    explicitly requested remote: --server, --remote and --new-remote all
    say outright what they are going to do, so none of them prompts. Pass
    --yes to skip the question. Where it cannot be asked -- a script, a
    pipe, any non-interactive shell -- creation is skipped rather than
    assumed, with a note on stderr naming the flags that would allow it.

    Arguments:
      <dir>            Directory to create and enter
      --cd, --no-cd    Change into <dir> (default: --cd)
      --mkdir, --no-mkdir
                       Create <dir>, including missing parents (default: --mkdir)
      --git, --no-git  Run git init in <dir> (default: --git)
      -c, --clean      Remove <dir> first if it already exists
      --no-clean       Leave an existing <dir> alone (default)
      --strict         Fail if <dir> already exists (checked after --clean)
      -l, --local      Force local-only operation; overrides and ignores any
                       remote flags (--remote, --new-remote, --server,
                       --check-existing) and remote environment variables
      -v, --verbose    Print each step as it runs
      -s, --silent     Suppress all output; overrides --verbose
      --template <path>
                       Passed through as git init --template=<path>
      --branch <name>  Passed through as git init -b <name>
      --remote <url>   Link an existing remote: git remote add origin <url>
      --new-remote [<cmd>]
                       Create + link a remote by running <cmd> (or
                       $MKREP_REMOTE_CMD) in the new repo directory
      --server <type>  Auto-create/link a remote on gitea, gitlab, or github
      --check-existing Report whether the repo exists on the resolved
                       server; creates or links nothing
      -y, --yes        Create the remote without confirming, on the
                       $GIT_SERVER path that would otherwise ask
      --name <name>    {name} substitution for --new-remote/--server
                       (default: <dir>'s basename)
      -h, --help       Show this help message

    Exit Status:
      0  All requested steps completed, or a $GIT_SERVER remote-create was
         declined at the prompt (the local repo is still set up)
      1  A step (mkdir, cd, git init, remote) failed
      2  Bad arguments: unknown option, not exactly one directory,
         conflicting flags, or an unknown --server type

    Example:
    mkrep ~/projects/my-new-repo
    mkrep --clean --strict ~/projects/scratch
    mkrep -l ~/projects/my-local-repo
    mkrep --remote git@git.example.com:me/foo.git ~/projects/foo
    set -Ux MKREP_REMOTE_CMD 'gh repo create {name} --private --source=. --remote=origin --push'
    mkrep --new-remote ~/projects/foo
    mkrep --new-remote 'gh repo create {name} --public --source=. --remote=origin' ~/projects/foo
    mkrep --new-remote='gh repo create {name} --public --source=. --remote=origin' ~/projects/foo
    set -gx GITEA_URL https://git.example.com
    set -gx GIT_SERVER gitea
    mkrep ~/projects/foo        # asks before creating the remote
    mkrep --yes ~/projects/foo  # creates it without asking
    mkrep --server gitlab --check-existing ~/projects/foo

    Starting points for $MKREP_REMOTE_CMD, one per host CLI -- each assumes
    that tool is already installed and authenticated, creates a private
    repo under the caller's own account, and pushes it if there is
    already a commit to push (mkrep itself only runs git init, so a
    freshly created repo has none yet -- pushing an unborn HEAD is a
    guaranteed error regardless of the remote, so the push is skipped
    rather than attempted). These are also mkrep's built-in defaults for
    --server/$GIT_SERVER when $MKREP_REMOTE_CMD is unset. gh supports a
    one-shot --source/--remote/--push; glab's and gt's create commands are
    chained with the git commands that do the linking instead, so the remote
    URL and the guarded push work the same for both:
      GitHub (gh):   gh repo create {name} --private --source=. --remote=origin --push
      GitLab (glab): glab repo create {name} --private --skipGitInit && git remote add origin {server}/{user}/{name}.git && if git rev-parse --verify -q HEAD >/dev/null 2>&1; git push -u origin HEAD; end
      Gitea (gt):    gt repo create {name} --private --host {server} && git remote add origin {server}/{user}/{name}.git && if git rev-parse --verify -q HEAD >/dev/null 2>&1; git push -u origin HEAD; end

**Dependencies:** `_fish_mkdir_p`, `__fish_palette`, `__fish_mark`, `_mkrep_say`, `_mkrep_add_origin`, `_mkrep_default_remote_cmd`, `_mkrep_expand_template`, `_mkrep_remote_url`, `_mkrep_repo_exists`, `git`

**Classification:** `bypasses-shadow(cd)`, `self-limiting(rm)`, `destructive`, `network`

## 5.5 Package Management

### cleanup

    Synopsis:  cleanup

    Identifies and removes Arch Linux orphan packages using pacman. Logs
    package names and versions to ~/.removed_orphans before removal.

    Exit Status:
      0        No orphans found, or orphans removed successfully
      2        Unexpected argument (takes none)
      Nonzero  sudo pacman -Rns failed

    Example:
    cleanup

**Dependencies:** `pacman`

**Classification:** `self-limiting(grep)`

### parur

    Synopsis:  parur

    Presents an fzf picker of all installed packages (via pacman -Qqs) with
    pacman -Qi previews, then removes the selected packages using paru or yay.
    Arch Linux only.

    Exit Status:
      0  Packages removed or none selected
      1  No AUR helper (paru or yay) found, or fzf is not installed
      2  Unexpected argument (takes none)

    Example:
    parur

**Dependencies:** `fzf`, `pacman`, `paru`, `yay`

**Classification:** `network`

### pkg

    Synopsis:  pkg [-h] [-i|-u] <package> [package...]

    Installs or removes packages using the system's available package manager.
    Supports paru, yay, pacman, apt, dnf, zypper, yum, brew, and pkg.
    In auto mode (no flag), detects whether each package is installed and
    toggles it — installing if absent, removing if present.

    The package-installed check uses the correct query for each manager:

      pacman/paru/yay  pacman -Qi
      apt              dpkg -s
      dnf/zypper/yum   rpm -q
      brew             brew list
      pkg              pkg info

    Arguments:
      -h, --help       Show help message
      -i, --install    Force install mode
      -u, --uninstall  Force uninstall mode
      package          One or more package names to install or remove

    Exit Status:
      0  Operation completed
      1  No supported package manager found, or package operation failed
      2  Unknown flag

    Example:
    pkg firefox
    pkg -i ripgrep fd-find
    pkg -u cowsay

**Dependencies:** `_fish_deps_detect_pm`, `pacman`, `paru`, `yay`

**Classification:** `network`

### search

    Synopsis:  search [args...]

    Delegates to paru or yay for interactive AUR package search and
    installation. Falls back to yay if paru is not installed. Arch Linux only.

    Arguments:
      args...  Arguments forwarded to paru or yay

    Exit Status:
      0  AUR helper ran successfully
      1  No AUR helper (paru or yay) found

    Example:
    search neovim

**Dependencies:** `paru`, `yay`

**Classification:** `network`

### upgrade

    Synopsis:  upgrade

    Runs a full system upgrade via paru or yay with --noconfirm. Falls
    back to yay if paru is not installed. Arch Linux only.

    Exit Status:
      0  Upgrade completed successfully
      1  No AUR helper (paru or yay) found
      2  Unexpected argument (takes none)

    Example:
    upgrade

**Dependencies:** `paru`, `yay`

**Classification:** `network`

## 5.6 Dependency Management

### fish-deps

    Synopsis:  fish-deps [status|install|update|sync|help] [--optional] [--terminals] [--all] [--yes] [TOOL...]

    Unified command for managing all tools this configuration depends on,
    dispatching to subcommand handlers. Defaults to status when no subcommand
    is given.

    Install method priority (highest to lowest):
      1. git+cargo source build (fish shell itself)
      2. cargo (Rust tools — gets latest crate version)
      3. system PM (paru/apt/brew/etc.)
      4. git clone (fzf)
      5. curl installer (starship, fisher, uv)

    When multiple methods are available you are prompted to choose.

    gt and gh come from the system package manager where it has them; the
    latest upstream release, verified against the SHA-256 digest published
    with it, is offered as the alternative and installed to ~/.local/bin.
    update refreshes a copy installed that way from the latest release, and
    leaves a packaged copy to the package manager.

    What install does: it walks the catalog and, for each tool that is
    missing, asks Install <tool>? [Y/n/q]. Enter or y installs it, n skips
    that tool, and q (or Ctrl+C or Ctrl+D) stops the whole run, so nothing
    further is offered. Nothing is installed without your say-so, and sudo
    asks for its own password where the system package manager needs it.
    Tools it installs are put on this shell's PATH straight away; only fish
    itself needs a restart to take effect.

    Naming tools after install, update or sync restricts the run to those
    catalog entries, whatever their tier: fish-deps install kitty offers
    kitty without --terminals. A name that is not in the catalog is a usage
    error (exit 2), reported before anything is done.

    install also puts this configuration's Starship prompt config
    (data/starship.toml) at $STARSHIP_CONFIG, else ~/.config/starship.toml,
    once starship is installed and no config is there yet. An existing
    config is never touched by that. To replace one, name starship-config
    (install or sync only): fish-deps install starship-config renames the
    current file to <name>.bak-YYYYMMDD-HHMMSS, then writes the default.

    For scripts, --yes answers every fish-deps prompt with its default
    without reading input: each tool is installed through its first
    (preferred) method, falling back to the next method in the list when
    one fails, and prerequisites are installed when a method needs them.
    Prompts that belong to other programs, such as sudo's password,
    still appear. A bootstrap script can run
    fish -c 'fish-deps install --yes gt' unattended.

    Prerequisites are offered only once a chosen method needs them: a C
    compiler for cargo builds (build-essential, base-devel or gcc), a default
    Rust toolchain when cargo is a bare rustup shim, unzip for the wakatime-cli
    download, and Go for ov on distros that do not package it. Rust tools are
    built with cargo install --locked, so they use the dependency versions
    their authors published rather than whatever is newest. paru and yay are
    only offered on Arch-based systems.

    Dependencies are grouped into five tiers:

      Required            fish, fzf
      Recommended         cargo, starship, uv, zoxide, direnv, paru, yay,
                          eza, lsd, bat, ov, ripgrep, trash, python3
      Optional            btop, dust, duf, prettyping, go, lazygit,
                          lazydocker, docker, yt-dlp, screen — single-purpose
                          wrapper conveniences that only matter if you
                          already use that tool; skipped by install/sync
                          unless --optional (or --all) is passed
      Terminal Emulators  kitty, wezterm — only matter if one of them is
                          your actual terminal; skipped by install/sync
                          unless --terminals (or --all) is passed
      Integrations        wakatime, tailscale, gt, gh

    Arguments:
      status       Report installed/missing deps (default)
      install      Install missing deps interactively
      update       Update all installed deps
      sync         Install missing deps, then update all
      --optional   With install/sync: also offer Optional-tier deps
      --terminals  With install/sync: also offer Terminal-Emulator-tier deps
      --all        With install/sync: shorthand for --optional --terminals
      -y, --yes    With install/sync: take every default without asking
      TOOL         With install/update/sync: only these catalog entries
      starship-config  With install/sync: replace the Starship config with the
                   default, keeping a backup of the current one
      help, -h, --help  Show this help

    Exit Status:
      0    Subcommand completed, or help was shown
      1    install had one or more failed installs, or update (or the update
           half of sync) had one or more failed updates
      2    Unknown subcommand or option, or a TOOL that is not in the catalog
      130  install (or the install half of sync) was cancelled with q, Ctrl+C
           or Ctrl+D; sync does not go on to update

    Example:
    fish-deps sync
    fish-deps
    fish-deps install
    fish-deps install --optional
    fish-deps install --terminals
    fish-deps install --all
    fish-deps install gh
    fish-deps install --yes gt
    fish-deps install starship-config
    fish-deps update
    fish-deps update gt gh

**Dependencies:** `_fish_deps_status`, `_fish_deps_install`, `_fish_deps_update`

### fzf-update

    Synopsis:  fzf-update

    Installs or upgrades fzf from git HEAD into ~/.fzf. Pulls the latest
    changes if ~/.fzf already exists, or clones the repository if not.

    Exit Status:
      0        fzf installed or updated successfully
      2        Unexpected argument (takes none)
      Nonzero  git or the fzf install script failed

    Example:
    fzf-update

**Dependencies:** `git`, `fzf`

**Classification:** `network`

## 5.7 System and Monitoring

### limine-edit

    Synopsis:  limine-edit

    Opens /boot/limine.conf in sudoedit, then re-enrolls the config hash,
    runs CachyOS boot hooks (limine-mkinitcpio), and re-signs all Secure Boot
    files tracked by sbctl. Combines the edit and sign steps into a single
    command.

    Exit Status:
      0  Individual step failures are not propagated
      2  Unexpected argument (takes none)

    Example:
    limine-edit

**Dependencies:** `sbctl`

### lock

    Synopsis:  lock

    Locks the current desktop session using loginctl lock-session.

    Exit Status:
      1  loginctl is not installed
      2  Unexpected argument (takes none)
      *  Exit status of loginctl lock-session otherwise

    Example:
    lock

**Dependencies:** `loginctl`

### ports

    Synopsis:  ports

    Lists all active TCP listeners on the system using lsof, showing
    port numbers and addresses without hostname resolution.

    Exit Status:
      1  lsof is not installed
      2  Unexpected argument (takes none)
      *  Exit status of lsof otherwise

    Example:
    ports

**Dependencies:** `lsof`

### sbver

    Synopsis:  sbver [--brief]

    Verifies Secure Boot signatures on all EFI binaries tracked by sbctl,
    filtering out "invalid PE header" noise. Color-codes each file as
    verified (green ✓) or unsigned (red ✗) and prints a final summary
    count.

    Arguments:
      --brief  Suppress per-file output; show only the final summary

    Exit Status:
      0  Every binary verified
      1  sbctl is not installed, an image is unsigned, or nothing was verified
      2  Any argument other than --brief

    Example:
    sbver
    sbver --brief

**Dependencies:** `sbctl`

**Classification:** `self-limiting(grep)`

### screensleep

    Synopsis:  screensleep

    Turns off the display after a 1-second delay by invoking the KDE
    PowerDevil "Turn Off Screen" global shortcut via busctl.

    Exit Status:
      1  busctl is not installed
      2  Unexpected argument (takes none)
      *  Exit status of busctl otherwise

    Example:
    screensleep

**Dependencies:** `busctl`

### session-env

    Synopsis:  session-env COMMAND [ARGS...]
               session-env install [GROUP...] [--var NAME]... [--except NAME]... [--now]
               session-env add|remove ITEM... [--now]
               session-env sync [--now] | apply | preview [GROUP...] | uninstall
               session-env select [--now] | status | list | setup | dismiss | help
               session-env desktop install|uninstall|preview NAME | status

    Exports fish-config variables to the whole login session, not just fish.
    Variables set in config.fish only reach processes started from fish;
    anything launched from the desktop (IDEs, systemd user services)
    never sees them. install writes the selected
    variables from data/session-env.tsv to
    ~/.config/environment.d/fish-config.conf, which systemd applies to
    the user session at the next login. uninstall removes that file. The
    name has no numeric prefix so it sorts after numbered files such as
    99-environment.conf (/etc/environment, which may set an absolute PATH).

    With no groups, install uses the catalog's default groups (only xdg,
    the XDG base directories). Each install replaces the whole file, so
    name every group you want each time. Entries that copy a fish value
    (value "-" in the catalog) write fish's resolved value, and are skipped
    when fish does not export that variable. Every other entry falls back
    to a value already present in the session, so it never overrides one
    set elsewhere.

    Selection is per variable. A group is shorthand for all its variables;
    --var adds one variable to an install and --except leaves one out.
    add and remove change what is installed by variable or group and keep
    the rest. The file records the choice in its header: "# groups:" names
    the groups that have a selected variable, and a "# vars:" line (written
    only when some group is partly selected) is the exact variable list.
    status, list, sync and every later add or remove read the same header,
    so the selection round-trips. A file with only "# groups:", as written
    before per-variable selection, means every variable of those groups.

    A copied value is a snapshot taken at install time. status compares the
    file with what install would write now and lists every difference
    (a copied value that changed, a variable fish stopped exporting, an
    entry the catalog gained); sync rewrites the file from its own
    selection to refresh it, without resetting to the default groups.

    environment.d is read at login. With --now (or the apply command)
    session-env also pushes the selection into the running user manager
    (systemctl --user set-environment) and the D-Bus activation
    environment (dbus-update-activation-environment), so programs started
    afterwards see it without a re-login. Each is used only when
    installed, nothing runs at shell startup, and programs already running
    keep their environment. A catalog value is applied only when the
    session does not already have the variable, like the file's fallback.

    An interactive shell with no environment.d file yet is told once, at
    startup, that setup exists (conf.d/session-env-offer.fish, part of the
    C6 first-run greeting). setup asks whether to install the default
    group, never blocks without a terminal, and records the answer;
    dismiss records "no" without asking.

    desktop manages user-level copies of .desktop launchers whose Exec
    lines start with "env -u VAR ...", for apps that must not see some of
    the exported variables. The motivating case is the privacy group:
    DO_NOT_TRACK and DISABLE_TELEMETRY switch off claude-code's feature
    flags, so the Claude desktop app's launcher needs them unset. Only
    files in $XDG_DATA_HOME/applications (~/.local/share/applications) are
    written, never the system copy, and each starts with a marker line so
    uninstall removes exactly what install added and never a launcher you
    edited yourself.

    Arguments:
      install [GROUP...]  Write the given groups (default groups when none)
      --var NAME          install: include one more variable (repeatable)
      --except NAME       install: leave a variable out (repeatable)
      add ITEM...         Add variables or groups to the installed selection
      remove ITEM...      Remove variables or groups from the installed selection
      sync                Rewrite the file from its own selection
      apply               Push the installed selection into the running session
      --now               install, sync, add, remove: also apply immediately
      preview [GROUP...]  Print what install would write, without writing it
      uninstall           Remove the managed file
      select              Pick variables in a checkbox list (needs a terminal)
      status              Show the file, its selection and whether it is stale
      list                Show every group and variable, marking the selection
      setup               Ask once whether to install the default group
      dismiss             Record that setup is not wanted
      desktop install NAME [--var VAR]... [--group GROUP]...
                          Create the override (default: unset the privacy group)
      desktop uninstall NAME   Remove the override
      desktop preview NAME     Print the override without writing it
      desktop status           List overrides this tool manages
      help, -h, --help    Show this help

    Exit Status:
      0  Success, or help was shown
      1  Missing catalog, nothing installed, or a write or apply failure
      2  Unknown command, group or variable, or a usage error

    Notes:
      Known limits. environment.d applies at login only; --now reaches
      programs started after it, not running ones. Hooks and MCP servers
      that claude spawns do not get the privacy variables: the
      CLAUDE_CODE_SHELL_PREFIX helper covers only the Bash tool, and putting
      the variables in claude's own environment (settings.json env, or the
      session) is what disables its feature flags. There is no central
      setting for spawned hooks and MCP servers, so set them where they are
      spawned: the "env" map of each stdio server in .mcp.json (or
      claude mcp add --env NAME=value), and an "env NAME=value" prefix in a
      hook's command string.

    Example:
    session-env install
    session-env install xdg xdg-tools editor
    session-env install xdg privacy --except DISABLE_TELEMETRY
    session-env add CARGO_HOME GOPATH
    session-env remove telemetry
    session-env status
    session-env sync --now
    session-env desktop install claude-desktop
    session-env desktop uninstall claude-desktop

**Dependencies:** `__session_env_apply_now`, `__session_env_desktop`

**Classification:** `bypasses-shadow(mkdir,mv,rm)`

### sudo-toggle

    Synopsis:  sudo-toggle

    Toggles the sudo NOPASSWD rule on and off via
    /etc/sudoers.d/nofail-toggle. Useful for automated tasks that would
    otherwise require a password entry. Clears the sudo credential cache
    when re-enabling, so the lockdown takes effect immediately.

    Exit Status:
      0  Rule toggled
      2  Unexpected argument (takes none)

    Example:
    sudo-toggle

### swapstat

    Synopsis:  swapstat

    Displays a colorized memory report showing kernel swappiness,
    zRAM compression ratio, zRAM device details (via zramctl), and
    active swap priority (via swapon).

    Exit Status:
      0  Report shown
      1  sysctl, zramctl or swapon is missing (the rest of the report is shown)
      2  Unexpected argument (takes none)

    Example:
    swapstat

**Dependencies:** `sysctl`, `zramctl`, `swapon`

### top

    Synopsis:  top [args...]

    Wraps btop as a modern replacement for top. Falls back to system top
    if btop is not installed.

    Arguments:
      args...  Arguments forwarded to btop or system top

    Example:
    top

**Dependencies:** `btop`

**Classification:** `bypasses-shadow(top)`

## 5.8 Terminal Management

### bkg

    Synopsis:  bkg <command> [args...]

    Launches a command in the background, fully detached from the terminal
    using nohup. All stdout and stderr output is discarded. Simpler than
    detach; no --version flag.

    Arguments:
      command  The command to run detached
      args...  Additional arguments for the command

    Exit Status:
      0  Command launched successfully
      1  nohup is not installed
      2  No command provided

    Example:
    bkg firefox

**Dependencies:** `nohup`

**Used by:** `md`

### detach

    Synopsis:  detach [-h] [--version] [--] <command> [args...]

    Runs a command in the background using nohup, fully detached from the
    terminal with stdout/stderr discarded. The command survives the current
    session.

    detach reads its own options only before the command. The first other
    word is the command's name, and it and everything after it are passed
    on unchanged, so options meant for the command (even -h or --version)
    reach it. Use -- to run a command whose name starts with -.

    Arguments:
      -h, --help   Show help message
      --version    Show version information
      --           End detach's options
      command      The command to run detached
      args...      Additional arguments for the command

    Exit Status:
      0  Command launched or help/version shown
      1  nohup is not installed
      2  No command provided, or an unknown option before the command

    Example:
    detach rsync -a ./data remote:/backup/
    detach ls -la

**Dependencies:** `nohup`

### fish_mode_prompt

    Synopsis:  fish_mode_prompt

    Empty override. Suppresses fish's built-in vi-mode prefix ([N]/[I]/etc.)
    that would prepend to the prompt line and break the two-line nim layout.
    Vi-mode display is handled inside fish_prompt itself.

    Exit Status:
      0  Always (function body is empty)

    Example:
    # Rendered automatically by fish; not called directly.

### fish_prompt

    Synopsis:  fish_prompt

    Catppuccin Mocha fallback prompt (nim-style, two-line). Active whenever
    the starship prompt is not available — either starship is not installed or
    C3 overrides are disabled. Has no external dependencies; uses only fish-provided functions
    (set_color, fish_git_prompt, prompt_pwd, prompt_hostname).

    Exit Status:
      0  Always

    Returns:
      The rendered two-line prompt, printed to stdout

    Example:
    # Rendered automatically by fish; not called directly.

### fish_right_prompt

    Synopsis:  fish_right_prompt

    Renders the right-side prompt. Always shows a dim timestamp. When the last
    command failed, prefixes it with a red ✘ and the exit code. When docker
    and starship are both installed and C3 overrides are enabled, also shows
    the active Docker context (if non-default).

    Exit Status:
      0  Always

    Example:
    # Rendered automatically by fish; not called directly.

**Dependencies:** `docker`, `starship`

### jobrunner

    Synopsis:  jobrunner [-t <tool>] [<subcommand>] [<name>] [<command>...]
               jr [-t <tool>] [<subcommand>] [<name>] [<command>...]

    Runs, lists, inspects, re-attaches to, and terminates named background
    jobs using tmux or GNU screen as the process engine. Unlike bkg and
    detach, which discard output, a jobrunner job keeps a live terminal you
    can return to later — it survives closing the shell, and attach
    restores it in any subsequent session.
    Run and manage named background jobs. Jobs are detached from the shell
    and backed by tmux (preferred) or GNU screen.

    If the job name is omitted when starting a new job (e.g. jobrunner sleep 1),
    a memorable, random name (like sleepy-badger) will be generated.

    Exit Status:
      0    Command succeeded, help was shown, or no jobs are running
      1    The named job does not exist, is already running, or failed
      2    Unknown subcommand or job, invalid tool or name, or missing argument
      127  neither tmux nor screen is installed

    Notes:
      Detach from an attached job with Ctrl-A then D; the job keeps running.
      Commands are executed directly rather than through a shell, so pipes and
      redirections must be wrapped explicitly, e.g.
      jobrunner run sync fish -c 'a | b'.
      A -h or --help anywhere shows this help instead of starting a job, so
      separate a command that takes one with --, e.g.
      jobrunner run -- make --help.

    Example:
    jobrunner run -n build make -j8
    jobrunner sleep 1000
    jobrunner -t screen run -n backup rsync -a ./data remote:/backup/
    jobrunner list
    jobrunner logs build
    jobrunner build
    jobrunner kill build

**Dependencies:** `tmux`, `screen`, `__jobrunner_sessions`

**Classification:** `bypasses-shadow(cat,rm)`

**Used by:** `jr`

### jr

    Synopsis:  jr [<subcommand>] [<name>] [<command>...]

    Shorthand for jobrunner. Accepts the same subcommands, flags, and
    shorthands, and inherits its completions.

    Arguments:
      See jobrunner --help for the full argument reference.

    Exit Status:
      Same as jobrunner.

    Example:
    jr run build make -j8
    jr list

**Dependencies:** `jobrunner`

### split

    Synopsis:  split [-h | -v] [command...]

    Opens a new pane split in Kitty or WezTerm, optionally running a
    command in it. Defaults to a horizontal (bottom) split. The new pane
    inherits the current working directory.

    Arguments:
      -h, --horizontal  Open a horizontal split (default)
      -v, --vertical    Open a vertical split
      command...        Command to run in the new pane; opens a bare fish
                        shell if omitted

    Exit Status:
      0  Pane opened successfully
      1  Not running inside Kitty or WezTerm

    Example:
    split
    split -v nvim README.md

**Dependencies:** `kitty`, `wezterm`

### spwin

    Synopsis:  spwin [args...]

    Spawns a new terminal OS window in Kitty (via spawn-window.sh if
    present, otherwise kitty @ launch) or WezTerm (via wezterm cli spawn).

    Arguments:
      args...  Arguments forwarded to the spawn command

    Exit Status:
      0  Window opened successfully
      1  Not running inside Kitty or WezTerm

    Example:
    spwin

**Dependencies:** `kitty`, `wezterm`

### ssh

    Synopsis:  ssh [options] destination [command [argument ...]]
               ssh -h | --help

    Runs interactive logins through kitten ssh inside Kitty, for its
    terminal integration (terminfo on the far side, shell integration,
    connection reuse, clipboard). Everything else goes to the system ssh
    unchanged, because kitten ssh only suits a login on a terminal:

      - a remote command:          ssh host uptime
      - a non-interactive option:  -N -f -n -T -s -G -V -W -O -Q
      - stdin that is not a terminal (piped or redirected)
      - a terminal other than Kitty, or no kitten installed

    -h or --help before the destination prints this page, followed by
    OpenSSH's own usage. After the destination they belong to the remote
    command (ssh host ls -h). Run bare, ssh prints the same page on stderr
    and returns 255, as OpenSSH does.

    Arguments:
      options      Any OpenSSH option
      destination  [user@]host, or ssh://[user@]host[:port]
      command      Run on the remote host instead of a login shell

    Exit Status:
      0    -h or --help
      255  No destination given, or an ssh connection error
      *    Otherwise, the status of kitten ssh or ssh

    Example:
    ssh user@host               # kitten ssh in Kitty
    ssh user@host df -h         # system ssh: remote command
    ssh -N -L 8080:localhost:80 user@host   # system ssh: tunnel only

**Dependencies:** `kitten`, `__ssh_classify`, `__ssh_help`

**Classification:** `bypasses-shadow(ssh)`, `network`

### tab

    Synopsis:  tab [args...]

    Opens a new tab in Kitty, WezTerm, or Konsole using the current
    working directory (or $cdto if set). Arguments are forwarded to the
    terminal's tab-open command.

    Arguments:
      args...  Arguments forwarded to the terminal's launch command

    Exit Status:
      0  Tab opened successfully
      1  No supported terminal found

    Example:
    tab

**Dependencies:** `kitty`, `wezterm`, `konsole`

## 5.9 Clipboard

### p

    Synopsis:  p [args...]

    Outputs clipboard contents to stdout. Uses wl-paste on Wayland, xclip on
    X11, or win32yank on WSL2. Supports -h/--help for usage info.

    Arguments:
      -h, --help  Show usage help
      args...     Arguments forwarded to the clipboard tool

    Exit Status:
      0  Clipboard contents read successfully
      1  No supported clipboard tool found

    Returns:
      The clipboard contents, printed to stdout

    Example:
    p | grep foo
    p > file.txt

**Dependencies:** `_fish_clipboard_paste`

**Used by:** `edit`

### y

    Synopsis:  y [text...]

    Copies text to the system clipboard using wl-copy (Wayland), xclip (X11),
    or win32yank (WSL2). Reads from stdin when no arguments are given.

    Arguments:
      text  Text to copy; reads from stdin if omitted

    Exit Status:
      0  Text copied to clipboard
      1  No clipboard provider found

    Example:
    y "hello world"
    ls | y
    cat file.txt | y

**Dependencies:** `_fish_clipboard_copy`

## 5.10 Network

### fast-cli

    Synopsis:  fast-cli [args...]

    Runs a network speed test using the fast.com CLI tool.

    Arguments:
      args...  Arguments forwarded to the fast command

    Exit Status:
      1  fast is not installed
      *  Exit status of fast otherwise

    Example:
    fast-cli

**Dependencies:** `fast`

### gip

    Synopsis:  gip

    Fetches and prints both the public IPv4 and IPv6 addresses using
    icanhazip.com. Shows "Not detected" for any address that times out.

    Exit Status:
      0  Network failures print "Not detected" instead of failing
      1  curl is not installed
      2  Unexpected argument (takes none)

    Example:
    gip

**Dependencies:** `curl`

**Classification:** `network`

### gip4

    Synopsis:  gip4

    Fetches and prints the machine's public IPv4 address using icanhazip.com.

    Exit Status:
      1  curl is not installed
      2  Unexpected argument (takes none)
      *  Exit status of curl otherwise

    Example:
    gip4

**Dependencies:** `curl`

**Classification:** `network`

### gip6

    Synopsis:  gip6

    Fetches and prints the machine's public IPv6 address using icanhazip.com.
    Prints an error message if IPv6 is unavailable on the current network.

    Exit Status:
      0  IPv6 address resolved
      1  IPv6 unavailable or not supported on this network, or curl is not installed
      2  Unexpected argument (takes none)

    Returns:
      The machine's public IPv6 address, printed to stdout

    Example:
    gip6

**Dependencies:** `curl`

**Classification:** `network`

### ping

    Synopsis:  ping [args...]

    Wraps prettyping with --nolegend by default for a cleaner display.
    Pass --legend to show the legend. Falls back to system ping if
    prettyping is not installed.

    Arguments:
      --legend  Show the prettyping legend (overrides default --nolegend)
      args...   Arguments forwarded to prettyping or system ping

    Example:
    ping google.com
    ping --legend google.com

**Dependencies:** `prettyping`

**Classification:** `bypasses-shadow(ping)`

### qr

    Synopsis:  qr [-o | --online] [--] [text...]

    Generates a UTF-8 QR code from the given text or from stdin if no
    argument is provided. Encodes locally with qrencode. When qrencode is
    missing, qr fails with an error rather than sending the text anywhere;
    pass --online to send it to the qrenco.de API via curl instead.

    Arguments:
      -o, --online  Allow the qrenco.de fallback when qrencode is missing.
                    The text leaves the machine: avoid it for passwords,
                    tokens and one-time URLs
      text...       Text to encode, joined with spaces; reads stdin if omitted

    Exit Status:
      0  Success
      1  qrencode is missing and --online was not given
      2  Unknown option
      *  Exit status of qrencode, or of curl with --online

    Returns:
      The QR code on stdout, drawn with UTF-8 block characters

    Notes:
      Options are only parsed before the first text word; use -- to encode
      text that itself starts with a dash.

    Example:
    qr "https://example.com"
    echo "hello" | qr
    qr --online "not a secret"

**Dependencies:** `curl`, `qrencode`

**Classification:** `self-limiting(cat)`, `network`

## 5.11 Pager and Logging

### logs

    Synopsis:  logs [-h] [-c <category>]

    Interactively browses terminal log files (scrollback, paru, yay) sorted
    newest-first using fzf. Supports viewing in $PAGER, editing, and deletion.

    Keybindings inside the fzf browser:
      Enter    Open in $PAGER
      Ctrl+E   Open in $EDITOR
      Ctrl+D   Delete (with confirmation)
      ?        Toggle keybind help overlay

    Paru and yay logs open in ov with syntax highlighting and sticky section
    headers. Scrollback logs open in ov with per-command sticky prompt headers
    based on OSC 133 markers.

    Arguments:
      -h, --help           Show help message
      -c, --category cat   Filter to one category: scrollback, paru, or yay

    Exit Status:
      0  File viewed or no file selected
      1  No log files found, or fzf is not installed
      2  Unknown option

    Example:
    logs -c paru
    logs
    logs -c scrollback

**Dependencies:** `_scrollback_prune_junk`, `fzf`, `nvim`, `ov`

**Classification:** `bypasses-shadow(cat)`, `self-limiting(rm)`, `network`

### smart_exit

    Synopsis:  smart_exit [-h] [-n]

    Closes the shell session. In Kitty, captures the terminal scrollback to a
    timestamped log file in $SCROLLBACK_HISTORY_DIR before exiting.
    Automatically prunes junk and the oldest logs when the count exceeds
    $SCROLLBACK_HISTORY_MAX_FILES.

    The log directory is private (700, tightened silently if an earlier
    version left it laxer) and the log file is written 600 whatever the umask.

    Arguments:
      -h, --help    Show help message
      -n, --no-log  Exit without saving a scrollback log

    Exit Status:
      0  Shell session exited
      2  Unknown option

    Notes:
      The exit builtin is wired to smart_exit for interactive sessions. Typing
      exit or Ctrl+D behaves identically to calling smart_exit directly.

    Example:
    smart_exit
    smart_exit --no-log

**Dependencies:** `kitty`, `ps`, `_private_dir`, `_scrollback_prune_junk`

**Classification:** `self-limiting(rm)`, `destructive`

### sponge_filter_secrets

    Synopsis:  sponge_filter_secrets <command> <exit_code> <previously_in_history>

    Custom sponge filter that prevents commands from being stored in history
    when they contain the literal value of any exported environment variable
    whose name indicates it holds a credential (TOKEN, PASSWORD, SECRET,
    API_KEY, etc.).  This catches shell-expansion leakage where a variable
    value is embedded directly in the command string at execution time — a
    case that static regex patterns cannot cover.

    Any variable whose name matches the sensitive-name heuristic and whose
    value is longer than 8 characters is checked.  List-valued variables are
    handled: every element is checked.  Values that are an existing file or
    directory path (a leading ~/ is expanded) are skipped; a value that merely
    starts with / or ~ but is not an existing path is still treated as a
    credential.  The value is escaped for literal regex matching before
    comparison.

    The sensitive-name heuristic is shared with the session-start registration
    (conf.d/sponge_privacy.fish) and includes any extra names listed in
    $__fish_sponge_extra_sensitive.

    Arguments:
      command                The exact command that was entered
      exit_code               Exit code of the command (unused)
      previously_in_history   "true"/"false" flag (unused)

    Exit Status:
      0  Command contains a secret value — filter out of history
      1  No secret value found — keep in history

    Example:
    # Register with sponge (done automatically by conf.d/sponge_privacy.fish):
    set -U -a sponge_filters sponge_filter_secrets

**Dependencies:** `__fish_sponge_sensitive_pattern`

## 5.12 AI and Developer Tools

### agents-cleanup

    Synopsis:  agents-cleanup [-n | --dry-run] [--drop-extras] [-f | --force] [--marker-file]
                              [-v | --verbose] [-q | --quiet] [-s | --silent] [-h | --help]

    Reverses agents-init in the current project, and marks the project so
    agents-init -- and therefore every claude/agy launch -- leaves it
    alone from then on.

    Every symlink that resolves into AGENTS/ is replaced by the real file
    or directory it points to. When two links share a target (docs/plans
    and docs/superpowers/plans, from older versions), the shallower one
    receives the content and the other is removed; a link to a target
    holding only .gitkeep, a
    dangling link, or a link to AGENTS/ itself is removed with nothing put
    in its place. Inside a git repository, dangling links are removed even
    when AGENTS/ is already gone; outside git with no AGENTS/ the links are
    not inventoried at all, because the current directory is only a guess
    at the project root. An AGENTS.md that is exactly the stub agents-init
    writes, or one an older version wrote, is deleted; any other AGENTS.md
    loses only the note that pointed agents at AGENTS/AGENTS.md (older
    versions wrote it as a SYSTEM DIRECTIVE blockquote).
    No CLAUDE.md is recreated.

    In a public-mode project the public AGENTS.md files are the project's
    own and are never touched. Each AGENTS.local.md link is restored like
    any other (deleted instead when it is exactly agents-init's local stub,
    and stripped of its edit note otherwise), and because the agents-init
    .gitignore blocks are removed, a restored AGENTS.local.md is kept
    ignored by a standalone line: it holds private instructions. The
    AGENTS/<dir>/AGENTS.md links that point back out at the public files
    are not counted as unlinked files.

    Before anything is moved, pending AGENTS/ changes are committed and
    the full history is written to a verified git bundle under
    $XDG_STATE_HOME/agents-cleanup/ (default ~/.local/state). AGENTS/ is
    then removed, along with docs/superpowers/ and docs/ if left empty,
    and every "Added by agents-init" block is stripped from .gitignore.
    Nothing is committed to the outer repository.

    A damaged AGENTS/.git (present but not a valid repository, e.g. HEAD
    gone with the objects left) cannot be bundled, so the cleanup refuses
    before anything changes: repair it, or pass --force to remove AGENTS/
    without an archive. With --force the damaged .git is treated as "not a
    repository" and removed with AGENTS/, and a warning on stderr says that
    its history is not archived (suppressed by --silent only). --dry-run
    refuses the same way, unless --force is also given.

    Files inside AGENTS/ that no project symlink points to -- other than
    agents-init's own .version, .agents-tools/ and .gitkeep files -- stop
    the cleanup before anything changes. They are listed; --drop-extras
    discards them instead. A nested git repository inside AGENTS/ is always
    refused, --drop-extras or not: the bundle keeps only a pointer to it, so
    move it out first. One inside a directory a kept link restores travels
    out with it, but only if it has a commit: a nested repository with no
    commits (and not ignored by AGENTS/) cannot be recorded by the final
    AGENTS/ commit, so it is refused by path too -- commit something in it,
    or remove its .git. --dry-run refuses the same way.

    The disabled marker is the per-clone git config key
    agents-init.disabled, set on every run. --marker-file also writes
    .agents-disabled in the project root, which agents-init honors too and
    which may be committed to opt every clone out; it is the only marker
    available outside a git repository, where the project root is taken to
    be the current directory -- run it from there. In a project with no
    AGENTS/, the marker is set -- a pre-emptive opt-out -- and, inside git,
    any dangling AGENTS/ links and agents-init .gitignore blocks are removed
    as well; outside git there is no link inventory, so only the marker and
    any .gitignore blocks are touched. agents-init --enable
    clears the git key again.

    Re-running is safe: an interrupted cleanup resumes where it stopped,
    and a finished one only confirms the marker.

    Arguments:
      -n, --dry-run    Print the plan and change nothing
      --drop-extras    Discard unlinked files in AGENTS/ instead of refusing
      -f, --force      Remove AGENTS/ even though its .git is damaged (no archive)
      --marker-file    Also write .agents-disabled (required outside git)
      -v, --verbose    Print all per-step output (default)
      -q, --quiet      Print one summary line only if changes were made
      -s, --silent     Suppress all output; errors only
      -h, --help       Show this help message and exit

    Exit Status:
      0  Cleanup finished, or nothing was left to do
      1  Refused (outside git without --marker-file, unresolved rebase in
         AGENTS/, unlinked files or a nested repository in AGENTS/, a nested
         repository with no commits inside a restored directory, a damaged
         AGENTS/.git without --force) or a step failed
      2  Unknown option

    Notes:
      Restore an archived AGENTS/ from the project root: delete
      .agents-disabled if present, git clone <bundle> AGENTS, drop the clone's
      origin (git -C AGENTS remote remove origin), delete every path the
      cleanup reported as "Restored" -- agents-init will not replace a real
      file that differs from its AGENTS/ copy, and a restored AGENTS.md always
      differs -- then agents-init --enable. The full write-up -- what is
      kept, what is removed, and how the markers interact -- is in
      docs/manual/17-agent-tooling.md. Update that section in the same
      change whenever this function's behavior changes.

    Example:
    agents-cleanup --dry-run
    agents-cleanup
    agents-cleanup --marker-file

**Dependencies:** `_agents_init_find`, `_agents_init_strip_note`, `_agents_init_stub`, `_agents_repo_slug`, `_agents_repo_sync`

**Classification:** `destructive`, `self-limiting(rm,mkdir,grep)`, `bypasses-shadow(mv)`, `manual-section(17-agent-tooling)`

**See also:** 17. AI AGENT TOOLING (`docs/manual/17-agent-tooling.md`)

### agents-init

    Synopsis:  agents-init [-e | --enable] [--public | --private] [--pull]
                           [-v | --verbose] [-q | --quiet] [-s | --silent] [-h | --help]

    Scaffolds an AGENTS/ sub-repository inside a project directory. Creates
    a self-contained git repo for agent specifications, moves any existing
    agent-related files into it, and replaces them with symlinks so the
    outer project never tracks agent files directly. This applies at the
    project root and, automatically, to any subdirectory that carries its
    own scoped AGENTS.md or CLAUDE.md -- discovered by scanning the tree,
    not a hardcoded list. The scan prunes dot-directories (.git/, .claude/,
    ...), nested repos, AGENTS/ itself, node_modules/, and generated-output
    directories (build/, dist/, out/, target/).

    A real instruction file that the project deliberately tracks -- in
    git's index, in a project whose .gitignore is non-empty -- is left
    exactly where it is, with a warning, rather than moved into AGENTS/ and
    replaced by a symlink. See _agents_init_path_is_protected. A tracked
    symlink that does not point into AGENTS/ (CLAUDE.md -> AGENTS.md, say) is
    the project's own too, and is neither removed nor repointed. See
    _agents_init_link_is_protected.

    Scaffolding runs only inside a git repository, or in a directory that
    already has an AGENTS.md, CLAUDE.md, or AGENTS/. Elsewhere it is a
    no-op, so running an agent CLI in an arbitrary directory does not
    create a repository there.

    A project marked disabled is skipped entirely. agents-cleanup sets the
    per-clone git config key agents-init.disabled; a .agents-disabled file
    in the project root, which a team may commit, has the same effect.
    Either one turns every wrapper launch into a silent no-op there.
    --enable clears the git key and scaffolds; the file has to be deleted
    by hand, because it is a decision shared with every clone. --enable only
    clears the repository-local key: if the key is still in effect from
    another scope (global, system, include), it names that origin on stderr,
    exits 1 and does not scaffold.

    A linked git worktree (git worktree add) uses the AGENTS/ of the main
    worktree: AGENTS/ and the private instruction files become links to it,
    kept out of git status, and nothing else is changed or committed. Edits
    made through them are committed by the next run in the main worktree.
    This needs a main worktree that is scaffolded, and does not touch an
    AGENTS/ directory the linked one already has. See
    _agents_init_link_worktree.

    Two modes, recorded in AGENTS/.mode. In both, each real file lives in
    the repository whose visibility matches it, and the other side holds a
    symlink:

      public (default for a new project inside git)
        <root>/AGENTS.md                 real, tracked by the project
        <root>/AGENTS.local.md           → AGENTS/AGENTS.local.md (gitignored)
        AGENTS/AGENTS.local.md           private instructions (real file)
        AGENTS/AGENTS.md                 → ../AGENTS.md
      private (every project scaffolded before modes existed)
        the layout below, unchanged.

    The public starter AGENTS.md points agents at AGENTS.local.md, both as
    an @ import (Claude Code expands it) and as a plain sentence (agents
    that do not expand imports still follow it). A real public AGENTS.md is
    never moved or rewritten. A project with no AGENTS/.mode is private.
    --public on a private project migrates it: each private AGENTS.md is
    renamed to AGENTS.local.md inside AGENTS/ (history kept) and replaced in
    the project by a public starter, so nothing private is published.
    Nothing is committed in the project; review and commit it yourself.
    --private on a public project is refused: what was published is already
    in history. Wrapper launches pass no mode flag and never change modes.
    A checkout without AGENTS/ whose .gitignore block from agents-init lists
    AGENTS.md is a clone of a private project: it is scaffolded in private
    mode, with a warning that the instructions themselves are missing.

    File layout after setup (private mode):
      AGENTS/AGENTS.md          canonical root agent spec (real file)
      AGENTS/<subdir>/AGENTS.md canonical spec for any subdir with its own
                                scoped instructions (real file, discovered
                                automatically -- see above)
      <root>/AGENTS.md          → AGENTS/AGENTS.md
      <root>/<subdir>/AGENTS.md → AGENTS/<subdir>/AGENTS.md
      AGENTS/devlogs            agent development logs (real dir, .gitkeep)
      AGENTS/.version           MAJOR.MINOR.PATCH structure version (seed 1.0.0)
      AGENTS/.agents-tools/     committed version-bump script + git hook shims

    No CLAUDE.md survives anywhere in a managed tree: claude-code reads
    AGENTS.md natively when CLAUDE.md is absent, so CLAUDE.md exists here
    purely as a retirement target -- any found (root or subdirectory, real
    file or leftover symlink) is folded into the AGENTS.md-only shape
    above by _agents_init_sync_instructions.

    Older versions also wired docs/ to AGENTS/ for the superpowers plugin:
    docs/superpowers/{plans,specs}, plus docs/plans, docs/specs and
    docs/devlogs where a project already had them. That wiring is retired
    and every run takes it apart (see "Retired docs/ wiring" in
    docs/manual/17-agent-tooling.md):
      docs/superpowers/<tgt>  removed whenever it is a link into AGENTS/
      docs/<tgt>              removed when it links to an AGENTS/<tgt> that
                              holds nothing but .gitkeep
      docs/superpowers/, docs/  removed only if left completely empty
      AGENTS/plans, AGENTS/specs  removed when they hold nothing but
                              .gitkeep and no kept docs/ link points there
    Anything in AGENTS/plans or AGENTS/specs is kept. Each .gitignore line of the old
    "agents-init --plugins" block goes once its path is gone, and the
    block with its last line. These project changes are left uncommitted,
    for the next commit to pick up.

    Each AGENTS repo carries a self-contained version bumper wired via
    core.hooksPath: a pre-commit hook bumps AGENTS/.version on every commit
    (MINOR when the tracked directory set changes, PATCH otherwise; MAJOR is
    manual-only), and a prepare-commit-msg hook appends "(vX.Y.Z)" to the
    commit subject. Each shim then chains (execs) to the global/system
    core.hooksPath hook of the same name, so this local override does not
    shadow global hooks (e.g. ggshield, Git LFS). The script/hooks are
    version-managed from scripts/agents-tools/ and refreshed when their marker
    is stale.

    Downstream tooling can read AGENTS/.version directly — a changed MINOR
    field signals a structure change.

    Managed paths are added to .gitignore. At the end
    of every invocation any uncommitted changes inside the sub-repo are
    auto-committed so agent-made edits are captured automatically. Fully
    idempotent: a second run produces no output and no new commits.

    The commit is local only. Nothing here fetches or pushes: the wrappers
    call this synchronously before starting an agent, and a network round
    trip there blocks the launch until an unreachable remote times out and
    can prompt for credentials with nobody watching. A sub-repo that has an
    upstream is pulled by hand, on the user's own schedule: --pull does it
    on request. It pulls with a rebase after the local commit, cannot
    prompt, and is capped at 20 seconds (see _agents_repo_net_git); a
    conflicting rebase is aborted and the sub-repo is left at its local
    HEAD. A sub-repo with no upstream is not an error. The wrappers never
    pass it.

    Called automatically by the claude and agy wrappers on every invocation.

    Arguments:
      -e, --enable   Clear the git key agents-cleanup set, then scaffold as
                     normal (refused while .agents-disabled exists)
      --public       New project: scaffold public mode (the default inside git).
                     Private project: migrate it to public mode.
      --private      New project: scaffold private mode. Refused on a public
                     project.
      --pull         After the local commit, pull the AGENTS/ sub-repo from
                     its upstream (rebase, no prompts, 20 second cap)
      -v, --verbose  Print all per-step output (default)
      -q, --quiet    Print one summary line only if changes were made
      -s, --silent   Suppress all output; errors only (standard UNIX convention)
      -h, --help     Show this help message and exit

    Exit Status:
      0  Setup completed successfully
      1  Fatal error (git init failed, move failed, the AGENTS/ commit was
         rejected, or an unresolved rebase blocked it), --enable refused
         because .agents-disabled exists, a migration precondition failed,
         or --private given for a public project, or --pull or a mode change
         asked for in a linked worktree; also --enable when
         unsetting the git key failed or the key is still
         in effect from another scope (global/system), which is reported on
         stderr with its origin
         or --pull could not reach the remote, hit a rebase conflict (aborted),
         or has no timeout(1) to bound it
      2  Unknown option, or both --public and --private given

    Notes:
      This header covers usage only. The full concept/behavior/purpose
      write-up -- the AGENTS.md convention, the AGENTS/ sub-repository, the
      discovery and safety model, and a complete scenario-by-scenario
      reference table -- lives in its own manual section:
      docs/manual/17-agent-tooling.md. Update that section in the same
      change whenever this function's behavior changes; see "Dedicated
      manual sections for complex subsystems" in CONTRIBUTING.md.

    Example:
    agents-init
    agents-init --quiet
    agents-init --public
    agents-init --pull

**Dependencies:** `_agents_init_main_worktree`, `_agents_init_link_worktree`, `_agents_init_find`, `_agents_init_sync_instructions`, `_agents_init_sync_public`, `_agents_init_migrate_public`, `_agents_repo_install_tools`, `_agents_repo_sync`, `_agents_init_ensure_gitignore`, `_agents_init_prune_gitignore`, `_agents_init_pull`

**Classification:** `self-limiting(rm,mkdir,grep)`, `bypasses-shadow(mv)`, `manual-section(17-agent-tooling)`

**Used by:** `agy`, `claude`

**See also:** 17. AI AGENT TOOLING (`docs/manual/17-agent-tooling.md`)

### agents-vault

    Synopsis:  agents-vault [--link] [--push] [--push-bg] [--restore] [--status]
                            [--dismiss-hint]
                            [--adopt=SLUG] [--remote=URL]
                            [-v | --verbose] [-q | --quiet] [-s | --silent]
                            [-h | --help]

    Tracks curated agent memory in a host-scoped git repository so it
    survives losing a machine. Complements agents-init, which scaffolds the
    per-project AGENTS/ repo: that holds the shareable agent specification,
    while this holds the personal memory an agent accumulates.

    Memory does not live in any project tree. Claude keeps it under
    ~/.claude/projects/<mangled-path>/memory/ (the project path with every
    character that is not a letter or digit replaced by a dash) and agy
    keeps its knowledge store under ~/.gemini/antigravity-cli/, both outside
    every repository.

    Entries are keyed by normalized git remote URL rather than by path, so
    the key survives a machine change or a directory rename. The live
    memory directory becomes a symlink into the vault, which makes backup
    and restore the same operation: on a new machine, clone the vault once
    and the first agents-vault run in any project relinks its memory
    automatically. No manifest and no batch restore step are involved.

    When a live directory and the vault both hold memory (an agent was
    started without the wrapper, say), linking keeps both sides: a live file
    that differs from the vault's is saved beside it under a timestamped name
    (MEMORY.copy-20260102-030405.md) and named in a warning, which --silent
    does not hide. The live directory is only replaced after that succeeded.

    Only curated memory is tracked. Session transcripts are excluded (tens
    of megabytes per project, growing per session). Paths are allowlisted,
    never denylisted, so nothing new upstream adds can leak in. The
    allowlist runs all the way down, not just at the top: inside agy's
    knowledge store only *.md and *.json files are copied, so a credential
    file or a conversation database appearing there is left behind by the
    same rule rather than by being known about in advance. Symlinks found
    inside the store are neither followed nor copied, so the allowlist
    bounds whose files it collects and not merely what kind.

    A project's devlogs are tracked too. AGENTS/devlogs/ holds handoff
    documents and, beside them, the backups a job saved before changing a
    live system; the AGENTS/ sub-repo has no remote, so without this they
    last as long as the machine. They are copied into the project's entry
    under agents/devlogs/ and committed with the memory. Unlike agy's
    store this copy is bounded by location, not by file type: backups are
    zone dumps, client lists and original scripts, and an extension rule
    would drop exactly those. Symlinks are not followed, dot-led names are
    skipped, and a file over 1 MiB is left behind so a stray database dump
    cannot bloat a history that keeps every version.

    Global state that belongs to no project is tracked as well. Claude's
    global memory directory (~/.claude/memory) is symlinked into the vault
    exactly like per-project memory, and is only linked when one side or
    the other already holds something, since that path does not exist by
    default. agy's knowledge store and settings.json are copied rather
    than symlinked: agy partitions by conversation UUID rather than by
    workspace, so it has no per-project slice, and its store sits beside
    SQLite databases whose WAL sidecars must never be live-tracked inside
    a git worktree. A failed copy is reported but is not fatal, because an
    incomplete backup still leaves the agent working.

    The vault is private: its root directory is created with mode 700
    whatever the umask, since it holds personal agent memory and config. A
    vault that is laxer than that (made by an earlier version, or by a manual
    clone) is tightened on the next run, silently, together with the regular
    files directly in the root; the files it writes there itself (.version,
    .gitignore, README.md) are created 600. The git object store and the entries below
    the root are not touched; the 700 root is what keeps them out of reach.

    Because the slug is derived from the remote, gaining, losing, or
    rewriting a project's origin changes it. Each run detects this by
    reading the previous slug straight off the live memory symlink's
    target (no guessing) and migrates that entry to the new slug before
    relinking, so memory accumulated under the old key is never orphaned.
    If both the old and new entries already hold content the migration is
    ambiguous and is refused; resolve it with --adopt=SLUG. An entry that
    is already at the new key but holds no memory -- the shape a fresh
    clone always produces, since git cannot track an empty directory -- is
    moved aside, not deleted, and its origin log is folded into the
    migrated entry, so a clone's provenance survives the rename. The
    rename is atomic: a failure at any point leaves the vault exactly as
    it was and reports it.

    Run with no flags, the command scaffolds the vault, syncs global state,
    links the current project, and commits. The other modes are exclusive
    and each returns as soon as it is done:

    --status is a report and mutates nothing at all. It is answered before
    the vault is even scaffolded, so asking what the vault looks like never
    creates it, never copies agy state into it, and never claims
    ~/.claude/memory. A missing vault is reported rather than built.

    --restore walks every vault entry and relinks the live memory directory
    of each one whose recorded origin path still exists, naming the rest so
    they can be rebound by hand. It is a convenience: the ordinary per-
    project run restores a cloned vault's memory on its own.

    --adopt=SLUG rebinds the current project's entry to SLUG, which is how
    a machine-specific local-* key or an ambiguous migration is resolved.
    SLUG must match [a-z0-9._-]+ and be neither "." nor ".." -- the charset
    the slug formula itself emits -- since it is interpolated into a vault
    path and handed to git mv. The rename and the relink are atomic: if the
    live memory directory cannot be repinned onto the new entry the rename
    is rolled back, so an ordinary run still finds the original entry.

    --remote=URL points the vault at a remote; --push commits, pulls, and
    then pushes there. The pull happens only on this path. Committing needs
    no remote at all, and both wrappers run this command synchronously
    before starting an agent, so a fetch on the ordinary run would block
    every launch for as long as an unreachable remote takes to time out --
    and would take the local commit down with it, leaving an offline
    machine with no backup at all.

    --push-bg is what the claude and agy wrappers pass. After the ordinary
    commit it starts a detached worker that pushes the vault to its remote
    and returns immediately; the launch never waits on the network. It is
    started only when something is actually unpushed, the worker is
    bounded to 60 seconds, never prompts, never runs twice at once, and
    backs off for ten minutes after a failure. It only pushes: it does not
    pull or rebase, so a remote that has moved on makes it fail and
    --push is the way to reconcile. The outcome of the last attempt is
    kept in .git/agent-vault-bgpush.state and shown by --status, which is
    how a failure nobody was watching gets noticed. Set
    __fish_agent_vault_bgpush to 0 to switch it off.

    A vault with no remote prints a hint once per interactive shell
    session (from a verbose or --quiet run, so the claude wrapper shows
    it) saying how to add one. It stops when a remote is set or after
    --dismiss-hint, and never appears in scripts or with --silent.

    Arguments:
      --link         Scaffold the vault and link this project's memory; skip
                     the final commit
      --push         Commit, pull, then push to the vault remote
      --push-bg      Commit, then push from a bounded background worker
      --restore      Walk the vault, relink what is possible, report the rest
      --status       Show entries, link health, remote state, and orphans
      --dismiss-hint Stop the no-remote hint (sets a universal variable)
      --adopt=SLUG   Bind the current project to an existing vault entry
      --remote=URL   Set the vault remote
      -v, --verbose  Print all per-step output (default)
      -q, --quiet    Print one summary line only if changes were made
      -s, --silent   Suppress all output; errors only
      -h, --help     Show this help message and exit

    Exit Status:
      0  Completed successfully
      1  Fatal error (vault unavailable, git failure, ambiguous migration,
         nothing committed, or a push that did not reach the remote)
      2  Unknown option, --remote without a URL, or an invalid --adopt slug

    Returns:
      --status prints its report on stdout: the vault path, the remote and
      how far ahead of it the vault is, a warning for an unresolved rebase,
      then one line per entry reading "linked" or "orphan", the slug, and the
      file count, then one "not backed up" line per Claude memory directory
      that has files and is not linked into the vault. Every other mode
      prints only verbosity-gated progress lines, and nothing at all when
      there was nothing to do.

    Notes:
      Set __fish_agent_vault_dir to relocate the vault. Set
      __fish_agent_vault_autopush to 1 to also push on wrapper launch; it
      defaults to off because that push is synchronous and so delays every
      launch. With it on, the pull and the push are each capped at 20
      seconds, since git has no connect timeout of its own and an
      unreachable remote otherwise blocks for minutes. An explicit --push
      is left uncapped: it is watched, and it must report what a real
      transfer really did. The cap is timeout(1); on a system that somehow
      lacks it, autopush says so on stderr and does not push at all, since
      an unbounded network call in front of a launch is the one outcome the
      cap exists to prevent. --push still works there.

      Over ssh the cap is delivered by setting GIT_SSH_COMMAND, which would
      silently outrank the user's own configuration -- so it is not set at
      all when GIT_SSH_COMMAND is already exported or git's core.sshCommand
      is configured. A vault remote reachable only through a particular
      identity file or ssh wrapper therefore keeps it, uncapped, rather than
      failing to authenticate for the sake of a timeout.

      --adopt rebinds an entry; it does not pin its name. The slug is
      re-derived from the project on every run, so the next ordinary run
      migrates the adopted entry straight back to the canonical key, carrying
      the memory and the live link with it. That is the point rather than a
      wart: adopting is how a mismatched or ambiguous binding is repaired, not
      how an entry is given a permanent name of its own.

      An entry's origin file records the project path once, when the entry is
      created, and is never refreshed. A project that later moves on disk
      therefore keeps a stale path there and --restore degrades to reporting
      it as unplaceable rather than relinking the wrong directory. Rebind
      such an entry from the project itself with --adopt=SLUG.

      The agy knowledge copy is a mirror: a note deleted from agy's
      knowledge store is removed from the vault's global/agy/knowledge on
      the next run, so a restore or a fresh clone does not bring it back.
      Only that one directory is ever pruned. Nothing is removed when the
      store is missing, unreadable, or holds nothing the vault has a
      counterpart for (an unmounted or emptied store is not a deletion), nor
      after a copy that failed in part; deleting the very last note upstream
      therefore needs a by-hand removal from the vault. Earlier commits keep
      the deleted file in the vault's history.

      The vault's .gitignore is created when absent and line-merged when it
      exists: each rule the vault relies on (*.db and its two sidecars, and
      the /.adopt-stash and /.migrate-stash fallbacks) that is not already
      there as a whole line is appended in one commented block. Lines of
      your own are never reordered or removed, and a file that is already
      complete is not touched, so a vault scaffolded by an earlier version
      gains a rule added later without any manual step.

      The devlog copy, unlike the knowledge mirror, is merge-only, and it
      only ever goes one way. A log deleted or moved in AGENTS/devlogs/ stays in the
      vault, and an ordinary run never copies back out, because that would
      resurrect a file removed on purpose. To bring devlogs back on a new
      machine, copy the entry's agents/devlogs/ over AGENTS/devlogs/ without
      overwriting (cp -rn). A file over 1 MiB is skipped, and only a
      verbose run says so. The vault's *.db ignore still applies, so a
      SQLite file in a backups folder is never committed. Nothing is
      scanned for secrets: the devlog rules (no secret values, scanned
      backups) are what keep them out, and the copy trusts them.

      Three further variables exist only so the test suite can run against
      throwaway directories instead of the real home, and are not meant for
      everyday use. __fish_agent_vault_claude_root overrides Claude's
      per-project directory (~/.claude/projects), which is where the
      per-project memory directories live. __fish_agent_vault_claude_home
      overrides Claude's home directory (~/.claude), whose memory
      subdirectory holds the global memory. Those two name different paths
      and setting one has no effect on the other.
      __fish_agent_vault_agy_root overrides agy's state directory
      (~/.gemini/antigravity-cli), which is only ever read from.

      The last two are not optional niceties. Without them, a test run on a
      machine that has a real global memory directory would move it into a
      throwaway directory and leave a dangling symlink behind, which is
      strictly worse than having had no backup at all.

      This header covers usage only. The full concept/behavior/purpose
      write-up -- how this relates to the per-project AGENTS/ repository
      agents-init manages, and where each kind of agent state actually lives
      -- is in docs/manual/17-agent-tooling.md. Update that section in the
      same change whenever this function's behavior changes; see "Dedicated
      manual sections for complex subsystems" in CONTRIBUTING.md.

    Example:
    agents-vault
    agents-vault --status
    agents-vault --remote=https://git.rootiest.dev/rootiest/agent-vault.git
    agents-vault --push
    agents-vault --quiet --push-bg
    agents-vault --adopt=git.rootiest.dev-rootiest-fish-config
    agents-vault --restore

**Dependencies:** `_agents_vault_dir`, `_agents_repo_slug`, `_agents_repo_local_slug`, `_agents_repo_ensure_symlink`, `_agents_repo_merge_dir`, `_agents_vault_warn_kept`, `_agents_vault_claude_dir`, `_agents_repo_sync`, `_agents_repo_install_tools`, `_agents_vault_bgpush`, `_agents_vault_prune_agy`, `_private_dir`, `_agents_vault_ensure_gitignore`, `git`, `hostname`

**Classification:** `self-limiting(rm,mkdir)`, `manual-section(17-agent-tooling)`

**Used by:** `agy`, `claude`

**See also:** 17. AI AGENT TOOLING (`docs/manual/17-agent-tooling.md`)

### agy

    Synopsis:  agy [ARGS...]

    Wrapper for the agy Antigravity AI CLI that ensures the AGENTS/
    sub-repository is initialized and any agent-made changes are committed
    before launch. Delegates all scaffold and commit logic to agents-init
    --quiet (full setup), which ensures AGENTS.md (root and every scoped
    subdirectory) is symlinked into AGENTS/ in the current project.

    Also syncs the host-scoped agent memory vault (agents-vault). agy has
    no session-end hook, so its memory is captured on the next launch
    rather than at session end; the same launch starts the vault's
    background push (agents-vault --push-bg) when something is unpushed.

    Arguments are forwarded verbatim to the real agy binary, except for
    -r/--resume which use different syntax in agy than claude: bare
    -r/--resume (no session id following) translate to -c/--continue
    (resume most-recent session); -r/--resume given a session id (via
    =id or a following bare word) translate to --conversation(=id)
    (open that specific session).

    Opinionated component (C1): when disabled via __fish_config_op_aliases
    (or the __fish_config_opinionated master), the command is passed through
    to the real agy binary unchanged.

    Arguments:
      ARGS  Arguments forwarded to the underlying agy binary (-r/--resume
            translate to -c/--continue or --conversation, see DESCRIPTION)

    Exit Status:
      Exit status of the underlying agy binary

    Example:
    agy
    agy --resume
    agy --resume=5fffb251-2cd6-4cfe-8dac-b5e913a86db6
    agy -i "initial prompt"
    agy models

**Dependencies:** `agents-init`, `agents-vault`

### antigravity-ide

    Synopsis:  antigravity-ide [args...]

    Wrapper for the antigravity-ide command that filters a known noisy warning
    about an unrecognized 'app' option from stderr.

    Arguments:
      args...  Arguments passed through to the antigravity-ide command

    Example:
    antigravity-ide

**Classification:** `self-limiting(grep)`

### claude

    Synopsis:  claude [ARGS...]

    Wrapper for the claude CLI that ensures the AGENTS/ sub-repository is
    initialized and any agent-made changes are committed before launch.
    Delegates all scaffold and commit logic to agents-init --quiet (full
    setup), which ensures AGENTS.md (root and every scoped subdirectory)
    is symlinked into AGENTS/ in the current project. claude-code reads
    AGENTS.md natively, so no CLAUDE.md is created or maintained.

    Also syncs the host-scoped agent memory vault (agents-vault), which
    tracks curated memory living outside the project tree. The vault
    commits on launch and, when the vault has a remote and something new
    to send, starts a detached, time-bounded push in the background
    (agents-vault --push-bg); the launch never waits on the network. An
    explicit agents-vault --push still pushes synchronously. With no vault
    remote configured, the launch prints a one-per-session hint saying how
    to set one.

    All arguments are forwarded verbatim to the real claude binary.

    When the C3 privacy override is active, DO_NOT_TRACK and
    DISABLE_TELEMETRY are removed from the claude process environment
    only. claude-code turns off feature-flag evaluation when either is
    set, and Remote Control (/remote-control, --remote-control) is gated
    on a feature flag, so the global opt-out otherwise disables it. This
    applies even when the C1 wrapper behavior is disabled.

    The commands claude runs still get the opt-out: the wrapper points
    CLAUDE_CODE_SHELL_PREFIX at scripts/claude-shell-prefix, which puts
    both variables back for every Bash tool command. An existing
    CLAUDE_CODE_SHELL_PREFIX is left alone, and those commands then run
    without the opt-out. Hooks and MCP servers are not covered by the
    prefix and run without it either way.

    Opinionated component (C1): when disabled via __fish_config_op_aliases
    (or the __fish_config_opinionated master), the command is passed through
    to the real claude binary unchanged.

    Arguments:
      ARGS  Any arguments forwarded verbatim to the underlying claude binary

    Exit Status:
      Exit status of the underlying claude binary

    Example:
    claude
    claude --resume
    claude "Explain the recent changes"

**Dependencies:** `agents-init`, `agents-vault`

**Classification:** `bypasses-shadow(claude)`

### claude-docs

    Synopsis:  claude-docs

    Invokes Claude Code to analyze recent repository changes and update
    README.md, ensuring all features and examples are accurate and pruning
    obsolete content.

    Exit Status:
      2  Unexpected argument (takes none)
      *  Exit status of the claude invocation otherwise

    Example:
    claude-docs

**Classification:** `uses-shadow(claude)`

### claude-pr

    Synopsis:  claude-pr

    Invokes Claude Code to perform a full PR workflow: create a kebab-case
    branch, write a Conventional Commit, run verification, push, and open a
    pull request with a manual verification checklist.

    Exit Status:
      2  Unexpected argument (takes none)
      *  Exit status of the claude invocation otherwise

    Example:
    claude-pr

**Classification:** `uses-shadow(claude)`

### docker

    Synopsis:  docker [subcommand] [args...]

    Wrapper for docker that intercepts the ps subcommand and redirects it to
    the dops function for enhanced container listing. All other subcommands,
    and a bare invocation with no subcommand, are passed through to the real
    docker binary.

    Arguments:
      subcommand  Docker subcommand (ps is redirected to dops)
      args...     Arguments forwarded to docker or dops

    Exit Status:
      Exit status of dops (for ps), or of the real docker binary otherwise

    Example:
    docker ps
    docker

**Dependencies:** `dops`

**Used by:** `dockup`, `dops`, `fish_right_prompt`, `ld`

### dops

    Synopsis:  dops [args...]

    Enhanced container listing: runs docker ps with a clean custom table
    (Names, Image, Status, Ports) instead of docker's noisier default
    columns. Extra arguments (e.g. -a) are forwarded to docker ps.

    Arguments:
      args...  Arguments forwarded to docker ps

    Exit Status:
      Exit status of docker ps

    Example:
    dops
    dops -a

**Dependencies:** `docker`

**Used by:** `docker`

### qc

    Synopsis:  qc [prompt...]

    Quick-chat wrapper around the aichat LLM CLI that defaults to the "cli"
    role — a system prompt tuned for concise, terminal-friendly output.
    Resolves the aichat config directory (honoring $XDG_CONFIG_HOME), creates
    it if missing, and on first use installs the bundled role by symlinking
    scripts/cli-agent.md to $XDG_CONFIG_HOME/aichat/roles/cli.md. Inherits
    every aichat flag and tab completion (--wraps aichat); passing --role/-r
    overrides the default role, so qc forwards to aichat unchanged. The
    function is only defined when aichat is installed. Run qc --help for
    aichat's full flag reference with the command name rewritten to qc.

    Arguments:
      prompt...     Prompt forwarded to aichat
      -h, --help    Show usage help

    Exit Status:
      aichat's exit status.

    Example:
    qc "how do I list open ports on linux?"
    qc -m ollama:llama3 "explain this error"
    qc --role coder "refactor this function"

**Dependencies:** `aichat`

## 5.13 Media and Utilities

### dng2avif

    Synopsis:  dng2avif [-h] [-i <file>] [-o <file>] [-q <n>] [-s <n>] [input.dng]

    Converts a DNG raw image to a 10-bit HDR AVIF using a three-step pipeline:
    develop with ImageMagick, encode with ffmpeg+avifenc, sync metadata with
    exiftool. Requires magick, ffmpeg, avifenc, and exiftool.

    Arguments:
      -i, --input FILE    Input DNG file
      -o, --output FILE   Output AVIF file (defaults to input basename)
      -q, --quality N     Encoding quality 0-100 (default: 92)
      -s, --speed N       Encoder speed 0-10 (default: 3, 0 = slowest)
      -h, --help          Show help message

    Exit Status:
      0  Conversion complete
      1  File not found, missing dependency, or encode step failed
      2  Unknown option

    Example:
    dng2avif photo.dng
    dng2avif -q 85 -s 5 -i shot.dng -o out.avif

**Dependencies:** `magick`, `ffmpeg`, `avifenc`, `exiftool`

**Classification:** `self-limiting(rm)`

### gpg-compact

    Synopsis:  gpg-compact [-K | -k] [-l] [-f] [-a] [pattern...]

    Lists GPG keys in a compact layout: one line per key and subkey with
    the algorithm, the short (8-character) key ID, the creation date and
    the capabilities, followed by the key's user IDs. Lists secret keys by
    default.

    Keys held on a smartcard (YubiKey, Nitrokey, ...) are marked with ">"
    after the key type and tagged with the card's serial number, the same
    number gpg --card-status shows. When a listed key lives on a card, the
    agent is asked which cards are connected, and keys on a connected card
    are tagged "inserted"; keys on a card that is not plugged in are
    dimmed. Secret-key stubs whose private part is offline are marked with
    "#", as gpg itself does.

    Revoked and expired keys, subkeys and user IDs are hidden unless -a is
    given; on a terminal, a note on stderr says how many keys were hidden.
    Expiry dates and disabled keys are flagged.

    Colour is used only when stdout is a terminal, and honours NO_COLOR.

    Arguments:
      -K, --secret        List secret keys (the default)
      -k, --public        List public keys
      -l, --long          Show 16-character key IDs instead of 8
      -f, --fingerprint   Show each primary key's full fingerprint
      -a, --all           Also show revoked and expired keys and user IDs
      pattern...          Only list keys matching these gpg key specifiers
                          (key ID, fingerprint, email or name). Put -- before
                          a pattern that starts with a dash.
      -h, --help          Show this help message

    Exit Status:
      0  Keys listed (an empty keyring lists nothing and still succeeds)
      1  gpg is missing, or gpg failed, e.g. no key matched a pattern
      2  Bad usage (unknown option, or both -K and -k)

    Returns:
      The key listing, printed to stdout

    Notes:
      Short key IDs are for reading, not for trusting: 8 hex digits collide
      easily. Use the full fingerprint (-f) when importing, signing or
      encrypting.

      Card serials are read from the secret-key listing, so they only appear
      with -K, and only for keys whose stubs point at a card gpg has seen.
      The connected-card check is read-only: it asks the agent for card
      serial numbers and never writes key stubs, unlike gpg --card-status.
      It is skipped when no listed key is on a card, and is cut off after 5
      seconds when timeout is available. Without gpg-connect-agent, card
      keys are tagged with their serial but not checked.

    Example:
    gpg-compact                  # secret keys, with card serials
    gpg-compact -k               # public keyring
    gpg-compact -lf alice@example.org
    gpg-compact -ka              # include revoked and expired keys

**Dependencies:** `gpg`, `gpg-connect-agent`

### key-crypt

    Synopsis:  key-crypt [options] <input> [output]
               key-crypt -i <input> -o <output> [options]
               key-crypt --install | --uninstall

    Encrypts or decrypts a file or directory with OpenPGP, choosing the
    recipient/secret key from the connected smartcard (YubiKey etc.) by
    default. Direction is detected from the input: a GPG-encrypted file is
    decrypted (a tar payload is extracted into the output directory),
    anything else is encrypted. Run with --help for the full reference,
    including key selection and output-naming rules.

    Arguments:
      -i, --input PATH    Directory, file, or encrypted file to process
      -o, --output PATH   Where to write the result
      -k, --key KEY       Key ID or fingerprint (repeatable); overrides card detection
      -f, --force         Overwrite an existing output
      -a, --archive       Decrypt: keep the decrypted archive as-is instead of extracting
      -m, --mkdir         Decrypt: create the output directory without asking
      -p, --preset        Hands-off mode: same as --force --mkdir --remove
      -r, --remove        Delete the input after a successful run
          --install       Copy a standalone wrapper to ~/.local/bin and add
                          "Open With" entries for .gpg files and folders.
                          Must be the only argument.
          --uninstall     Remove the installed wrapper and entries. Same rule.
      -h, --help          Show this help message

    Exit Status:
      0  Success
      1  Error (missing input, output exists, gpg or tar failed, no key)
      2  Bad usage

    Notes:
      --remove uses plain rm, not a secure wipe: on SSDs and copy-on-write
      filesystems the old data may remain recoverable. The input is only
      removed after the output is fully written; when decrypting, that means
      the encrypted file is deleted only once gpg has verified and decrypted it.

    Example:
    key-crypt mydir                  # -> mydir.tgz.gpg
    key-crypt mydir.tgz.gpg          # -> extracted into mydir/
    key-crypt -k 0xDEADBEEF mydir    # choose the recipient manually
    key-crypt --install              # register the standalone wrapper + Open With entries

**Dependencies:** `gpg`, `tar`

**Classification:** `bypasses-shadow(rm)`, `destructive`

### play-media

    Synopsis:  play-media [-p|--player <cmd>]
               play-media --help

    Opens an fzf picker (with thumbnail/metadata preview via
    _fzf_preview_media) listing audio and video files under the current
    directory, and plays the selection(s) in the best available media
    player. Supports multi-select (Tab) to queue several files at once.

    Player resolution order:
      1. -p/--player <cmd>   (explicit override, validated as a command)
      2. $play_media_player  (explicit override, validated as a command)
      3. xdg-mime default handler for the first selected file's mimetype
      4. First known player binary found in a built-in list (mpv, vlc)

    The player is launched backgrounded and detached, mirroring open-url,
    so the shell is never blocked.

    Arguments:
      -p, --player <cmd>   Force a specific player command
      -h, --help           Print usage and exit

    Exit Status:
      0  Player launched (or the picker was cancelled)
      1  No media files found, invalid --player/$play_media_player, or no
         player found
      2  Unknown option

    Example:
    play-media
    play-media --player mpv

**Dependencies:** `_fzf_preview_media`, `_fzf_wrapper`, `fd`, `fdfind`, `file`, `xdg-mime`, `mpv`, `vlc`

### spark

    Synopsis:  spark [--min=<n>] [--max=<n>] [numbers...]

    Renders a Unicode sparkline bar chart for a sequence of numbers.
    Reads numbers from arguments or from stdin if none are provided.
    Optional --min and --max clamp the scale range.

    Arguments:
      --min=<n>   Minimum value for scale (default: list minimum)
      --max=<n>   Maximum value for scale (default: list maximum)
      numbers...  Space-separated numbers to chart; reads stdin if omitted
      -v, --version  Print version
      -h, --help     Show usage help

    Example:
    spark 1 1 2 5 14 42
    seq 64 | sort --random-sort | spark
    echo "3 7 2 9 1" | spark

### steam-dl

    Synopsis:  steam-dl

    Launches Steam with systemd-inhibit to prevent the system from idling
    or sleeping during active downloads.

    Exit Status:
      1  systemd-inhibit or steam is not installed
      2  Unexpected argument (takes none)
      *  Exit status of steam (via systemd-inhibit) otherwise

    Example:
    steam-dl

**Dependencies:** `systemd-inhibit`, `steam`

### yt-dlp

    Synopsis:  yt-dlp [args...] URL [URL...]

    Wraps yt-dlp, injecting sane embedding + SponsorBlock defaults
    (--sponsorblock-remove all, --embed-subs, --embed-metadata,
    --embed-thumbnail). Each default is suppressed if the user already
    passes that flag, its alias, or its negation (e.g. --no-embed-thumbnail
    drops our --embed-thumbnail; --no-sponsorblock or your own
    --sponsorblock-remove drops ours). All other arguments pass through
    untouched. --help and friends fall through to real yt-dlp.

    Opinionated component (C1): when disabled via __fish_config_op_aliases
    (or the __fish_config_opinionated master), passes straight through to
    the system yt-dlp with no defaults injected.

    Arguments:
      args...  Arguments forwarded to yt-dlp (defaults prepended)
      --no-embed-thumbnail  Skip thumbnail embedding for this run

    Exit Status:
      1  yt-dlp is not installed
      *  Exit status of yt-dlp otherwise

    Example:
    yt-dlp dQw4w9WgXcQ
    yt-dlp --no-embed-thumbnail dQw4w9WgXcQ   # drops our thumbnail default

**Classification:** `network`

## 5.14 Miscellaneous

### bash

    Synopsis:  bash [args...]

    Switches the current shell session to bash, loading config from the XDG
    config directory. Resets $SHELL back to fish on exit.

    Arguments:
      args...  Arguments passed through to the bash command

    Example:
    bash

**Classification:** `bypasses-shadow(bash)`

### bashrun

    Synopsis:  bashrun [--] <code>

    Runs a snippet of Bash code in a child bash attached to the terminal, so
    output streams live and interactive programs work, then carries its
    exported-variable changes and its final directory back into the current
    Fish session. Unlike replay, nothing is buffered, but Bash aliases and
    functions are not carried back.

    Enter calls this automatically for a command line that Fish cannot
    parse but Bash can (see __bashrun_execute), rewriting the line to
    bashrun '<code>' first so the history entry shows what actually ran.

    Bash's $? starts as the status of the Fish command run just before.

    Arguments:
      code  Bash code to run; several arguments are joined with spaces
      -h, --help  Show usage help (only as the sole argument)

    Exit Status:
      The exit status of the Bash code
      2  No code given, an unknown option, or bash is not installed

    Example:
    bashrun 'for f in *.log; do gzip "$f"; done'
    bashrun 'export FOO=bar; cd /tmp'

**Classification:** `bypasses-shadow(bash)`

### bd-pull

    Synopsis:  bd-pull [--push] [-h | --help] <owner/repo>

    Fetches unlinked issues from a Gitea repository, creates corresponding local
    Beads entries, and updates the Gitea issue titles to include the new Bead IDs.
    Requires $GITEA_TOKEN and $GITEA_URL to be set.

    Only open issues are considered: the query asks for type=issues and
    state=open, and pull requests or closed entries that still slip through
    are dropped. The issues endpoint is paginated (50 per page); pages are
    followed until one comes back empty or shorter than the first, up to a
    fixed upper bound of 200 pages.

    Every HTTP request uses curl -f, so an error status (a bad token, a wrong
    URL, a missing repository) is reported on stderr and the response body is
    never handed to jq. Nothing is created locally or on Gitea when listing
    the issues fails. The API token is never placed on a command line: it is
    written to a mode 600 curl config file in a private temporary directory
    that is removed on exit. The title update payload is built with jq
    --arg, so quotes and backslashes in a title cannot break or alter it.

    An issue whose Bead ID cannot be determined is skipped with a warning on
    stderr; its Gitea title is left untouched.

    After linking, the Beads store is synced and ONLY .beads/issues.jsonl is
    committed (anything else already staged is left alone). The commit is
    not pushed unless --push is given.

    Arguments:
      owner/repo  The repository path in owner/name format
      --push      Push the commit after creating it (default: do not push)
      -h, --help  Show this help

    Exit Status:
      0  Issues linked and synced (or no unlinked issues found)
      1  GITEA_TOKEN or GITEA_URL not set, a required tool (curl, jq, bd, git)
         is missing, the Gitea API request failed, or an issue could not be
         linked, committed or pushed
      2  Missing or malformed repository argument, or an unknown option

    Example:
    bd-pull myuser/myproject
    bd-pull --push rootiest/fish-config

**Dependencies:** `__fish_palette`, `curl`, `jq`, `bd`, `git`

### cffetch

    Synopsis:  cffetch [args...]

    Clears the screen, then runs ffetch (fastfetch with a custom config if
    available, falling back to neofetch).

    Arguments:
      args...  Additional arguments forwarded to ffetch

    Example:
    cffetch

**Dependencies:** `ffetch`

### cheat

    Synopsis:  cheat <topic> [args...]

    Displays colorized cheatsheets using cheat -c. Falls back to tldr, then
    man, if cheat is not installed.

    Arguments:
      topic   The command or topic to look up
      args... Additional arguments forwarded to cheat, tldr, or man

    Example:
    cheat tar
    cheat git

**Dependencies:** `cheat`, `tldr`, `man`

**Used by:** `cheat`

### config-help

    Synopsis:  config-help [section]
               config-help --html
               config-help [section] --man
               config-help --help

    Opens the offline fish shell configuration manual in the best available
    pager. Falls back through ov -> bat -> man -> less -> cat.
    If a section keyword is provided, the pager opens at the first heading
    that matches the keyword. Lookup order: docs/fish-config.index (exact
    keyword aliases), then a normalized heading scan as fallback.
    When opened with ov a sticky navigation hint is shown at the top of the
    screen. Section matching is case-insensitive. Pass --html / -w to open
    the published documentation website (https://fish.rootiest.fyi/)
    in the default browser via xdg-open — deep links to a section aren't
    supported there, so if a keyword is given a note points you to the site's
    search box instead. Pass --man / -m to open the compiled man page
    (docs/fish-config.1) via man -l; if a section keyword is given, the
    pager opens at the nearest match. Pass --help or -h for usage and the
    navigation key reference.

    Arguments:
      section     Optional keyword to jump to a matching section heading
      -w, --html  Open the published documentation website in the default browser
      -m, --man   Open the compiled man page via man -l
      -h, --help  Print usage and navigation reference, then exit

    Exit Status:
      0  Manual displayed
      1  Documentation file not found, or required tool not available
      2  Unknown option

    Returns:
      With -h/--help, the usage and navigation reference, printed to stdout.
      Otherwise, the manual is shown via the resolved pager (not captured stdout).

    Notes:
      The preferred invocation is help config [...] — this function is
      registered as a handler in the help wrapper so that syntax works
      transparently. Direct config-help calls are also valid.

    Example:
    config-help
    config-help keybindings
    config-help pkg
    config-help fish-deps
    config-help --html
    config-help --man
    config-help keys --man
    config-help --help
    config-help pkg --man

**Dependencies:** `xdg-open`, `man`, `ov`, `bat`

**Classification:** `self-limiting(grep)`, `bypasses-shadow(less)`

### config-settings

    Synopsis:  config-settings [-s | --style color|mono|contrast] [-h | --help]

    Opens an interactive full-screen TUI for managing fish config settings
    across four pages, without having to type or remember variable names:

      Universal — opinionated-category toggles (C1–C6) + master, persistent (set -U)
      Session   — the same toggles, current shell only (set -g)
      Sponge    — sponge history-scrubbing settings: delay, successful exit
                  codes, purge-only-on-exit, allow-previously-successful, and
                  extra sensitive variable-name tokens
      Paths     — scrollback log directory, scrollback max files, the user-dots
                  path, and the user-dots convenience symlink toggle (Dots link)

    Toggle rows use ← / → (or h / l) to step OFF ← DEFAULT → ON; DEFAULT erases
    the variable so the master switch / built-in default applies. On the
    Universal/Session pages, Enter on a category row (C1–C6) opens that
    category's sub-category drill-down page, which leads with the category's
    own toggle; Escape backs out. Value rows (Sponge, Paths) use Enter to edit
    inline and ← / h to reset to the row default; committing a blank edit does
    the same. List rows (e.g. Extra secret, OK codes) accept values separated
    by commas and/or whitespace — "A, B", "A,B" and "A B" all yield the same
    two entries. Tab / Shift-Tab cycle through pages.

    / filters the current page on label and description. On the Universal and
    Session pages the filter also reaches into every category's sub-categories,
    listing hits as "Category › Sub", so a sub-category can be toggled without
    drilling into its parent first.

    Edits are collected while the TUI runs and applied in one batch when it
    exits, via __config_settings_apply and __config_settings_set_value. The
    status bar shows a pending count. This is a deliberate consequence of the
    renderer being a child process: a child cannot reach into its parent shell
    to set a global, so the Session page's edits come back as a fish script the
    function sources on exit, and the Universal page rides the same path for
    consistency. Always available regardless of __fish_config_opinionated state.

    The Sponge and Paths pages always write universal variables — these are
    persistent, set-and-forget settings with no per-session scope. Editing a
    scrollback row updates both the __fish_scrollback_history_* source-of-truth
    variables and the exported SCROLLBACK_HISTORY_* mirrors, so the AUR/tmux/
    zellij log wrappers (which read the exported names) see the change in the
    running session. Editing Dots link re-runs __fish_user_dots_link.

    The panel is drawn by scripts/config-settings-tui.py using Python's stdlib
    curses module, which owns the cell arithmetic, the alternate screen and the
    redraw diffing. It resizes with the terminal and needs no width tiers.

    Three display styles: color (the default), mono and contrast. mono draws
    in the terminal's own colours only, marking the selection with reverse
    video; values always read as text (ON / OFF / DEFAULT), so nothing is lost
    without colour. contrast keeps the colours but replaces the dim grey and
    blue with white, bolds every line and marks the selection in reverse
    video. NO_COLOR set to a non-empty value (https://no-color.org) selects
    mono unless --style says otherwise.

    Navigation:
      ↑ ↓ / k j     Move cursor
      ← → / h l     Toggle rows: OFF ← DEFAULT → ON
      ←  / h        Value rows: reset to default
      Enter         Category rows: open the sub-category page.
                    Value rows: edit inline
      /             Filter, sub-categories included
      Escape        Back out of a sub-category page, or clear the filter
      Tab / S-Tab   Next / previous page
      ?             Help overlay
      q             Apply pending edits and exit

    Arguments:
      -s, --style <name>  Display style: color, mono or contrast (default:
                          mono when NO_COLOR is set, color otherwise)
      -h, --help          Print usage and exit

    Exit Status:
      0  Exited normally
      1  No TTY, or python3/curses unavailable
      2  Unknown flag, or an unknown --style

    Example:
    config-settings
    config-settings --style contrast

**Dependencies:** `__fish_palette`, `__config_settings_state`, `__config_settings_apply`, `__config_settings_set_value`, `python3`

**Classification:** `bypasses-shadow(rm)`

### config-update

    Synopsis:  config-update [-h | --help] [-f | --force] [-n | --dry-run]

    Pulls the latest fish shell configuration from the upstream repository
    into ~/.config/fish. Git output is suppressed; status is reported
    through colored messages. After a successful pull the function prints a
    short summary of changed files; run exec fish to reload the shell.

    The update is only applied to the main branch, and not while a merge is
    in progress. Local edits to tracked files stop it unless --force is
    given; untracked files never do.

    With --force, local edits are stashed first and restored afterwards. Only
    the stash this run made is ever popped, never an older one. If the update
    cannot be merged, the merge is undone and the edits are put back, so the
    configuration is left as it was. If the update goes in but the edits
    conflict with it, the updated configuration is left without them, and
    they stay in the stash; the message says so.

    Arguments:
      -h, --help      Show this help message and exit
      -f, --force     Stash local changes before pulling, then restore them
      -n, --dry-run   Check for upstream changes without applying them

    Exit Status:
      0  Config updated (or already up to date)
      1  Update failed (network error, merge conflict, not a git repo, not on
         main, or local changes without --force); or the update was applied but
         the stashed changes conflict with it and stay in the stash
      2  Unknown option

    Example:
    config-update
    config-update --dry-run
    config-update --force

**Dependencies:** `git`

### dockup

    Synopsis:  dockup [-h] [directory]

    Pulls the latest Docker images and restarts all services in a Docker Compose
    project, then prunes dangling images. Accepts an optional target directory.

    Arguments:
      -h, --help   Show help message
      directory    Path to the compose project (defaults to current directory)

    Exit Status:
      0  Services updated and running
      1  Directory not found, no docker-compose.yml present, or docker missing
      2  docker compose pull/up failed

    Example:
    dockup ~/myapp

**Dependencies:** `docker`

**Classification:** `network`

### ffetch

    Synopsis:  ffetch [args...]

    Alias for fastfetch that loads a custom config from ~/.fastfetch.jsonc when
    present. Falls back to neofetch if fastfetch is not installed.

    Arguments:
      args...  Arguments forwarded to fastfetch or neofetch

    Example:
    ffetch

**Dependencies:** `fastfetch`, `neofetch`

**Classification:** `uses-shadow(ls)`

**Used by:** `cffetch`

### fish-template

    Synopsis:  fish-template [list|info|new|edit|regen|show|ls|help] [ARGS...]

    Builds your own fish functions from templates, without writing code.
    Pick a target (what runs: one command, the first installed of several,
    a sequence of steps, a set of subcommands, a command line with slots
    for your arguments, a command line per host or per operating system,
    or a jump to a directory), stack any modifiers on
    it (how it runs: extra arguments, environment changes, a confirmation
    question, a working directory, retries, a time limit, a log file, a
    desktop notification), and answer a few questions. fish-template
    writes a documented function with its own --help to the user-dots
    functions/ directory, where it autoloads in every shell. Functions can
    call each other, so a sequence can chain functions you made earlier.

    Each generated function keeps its answers (its recipe) as settings at
    the top of its body. edit asks the questions again with those answers
    as defaults; regen rebuilds after fish-template improves; show prints
    the recipe so you can copy it to another machine.

    Arguments:
      list                 List the templates and presets
      info NAME            Show a template's settings and defaults, or a preset
      new [NAME]           Create a function (asks for anything not given)
      edit NAME            Change a function made by fish-template
      regen NAME...|--all  Rebuild functions from their recipes
      show NAME            Print a function's recipe, ready for --from
      ls                   List the functions you made
      help, -h, --help     Show this help

      Options for new and edit:
      -t, --target T       Target: command, fallback, sequence, dispatcher,
                           snippet, per-host, per-os or jump
      -w, --with M[,M]     Modifiers to stack (repeatable)
      -s, --set KEY=VAL    Give a setting. List settings take space-separated
                           words; line settings take one entry per --set
      -f, --from FILE      Read settings from a recipe file (never executed)
      -p, --preset P       Start from a preset (see list)
      -o, --output DIR     Write to DIR instead of the user-dots functions/
      -n, --dry-run        Print the function instead of writing it
      -y, --yes            Ask nothing; unset settings take their defaults
          --force          Replace an existing file

    Exit Status:
      0  Success, or help was shown
      1  Refused (file exists or was not made by fish-template), cancelled,
         or failed
      2  Usage error: unknown subcommand, template or setting, or a bad value

    Notes:
      Templates live in templates/ (targets/, modifiers/, presets/). Output
      goes to $__fish_user_dots_path/functions/, which conf.d puts first on
      $fish_function_path, so your function overrides one of the same name
      from this config. fish-template warns when a name shadows a builtin,
      a function or a command, and never replaces a file it did not make.

      Full guide, with every template's settings: help config templates

    Example:
    fish-template new
    fish-template new claude --preset allow-telemetry --yes
    fish-template new rg --target command --set command_cmd=rg --with args --set args_prepend=--smart-case --yes
    fish-template edit deploy

**Dependencies:** `fzf`

**Classification:** `manual-section(12-function-templates)`

**See also:** 12. FUNCTION TEMPLATES (`docs/manual/12-function-templates.md`)

### fzf_configure_bindings

    Synopsis:  fzf_configure_bindings [--directory=<key>] [--git_log=<key>] [--git_status=<key>]
                                      [--history=<key>] [--processes=<key>] [--variables=<key>] [-h]

    Installs key bindings for fzf.fish in both insert and default vi modes.
    Each binding can be overridden with a custom key or disabled by passing an
    empty string. Only runs in interactive mode.

    Arguments:
      --directory=key   Override the directory search binding (default: Ctrl-Alt-F)
      --git_log=key     Override the git log search binding (default: Ctrl-Alt-L)
      --git_status=key  Override the git status binding (default: Ctrl-Alt-S)
      --history=key     Override the history search binding (default: Ctrl-R)
      --processes=key   Override the processes search binding (default: Ctrl-Alt-P)
      --variables=key   Override the variables search binding (default: Ctrl-V)
      -h, --help        Show help message

    Exit Status:
      0  Bindings installed or help shown
      2  Invalid option or positional argument provided

    Example:
    fzf_configure_bindings --history=ctrl-h

**Dependencies:** `_fzf_search_directory`, `_fzf_search_git_log`, `_fzf_search_git_status`, `_fzf_search_history`, `_fzf_search_processes`, `_fzf_search_variables`

### joplin

    Synopsis:  joplin [args...]

    Runs the Joplin CLI with Node deprecation warnings suppressed via
    NODE_OPTIONS=--no-deprecation.

    Arguments:
      args...  Arguments forwarded to the joplin command

    Exit Status:
      0  Joplin ran successfully
      1  joplin binary not found in PATH

    Example:
    joplin ls

**Dependencies:** `joplin`

**Used by:** `joplin`

### kitty-logging

    Synopsis:  kitty-logging [install | uninstall | status | dismiss | help]

    Manages the fish-config Kitty scrollback watcher that powers C5 logging.
    install symlinks the canonical watcher into the Kitty config dir (so it
    always tracks the source) and wires it into kitty.conf via a
    sentinel-marked managed block. Other scrollback-logging watchers in
    kitty.conf are commented out to avoid double-capture; unrelated watchers
    keep running. uninstall removes the block and the symlink. status reports
    wiring, installed watcher version, and C5 logging state. dismiss silences
    the per-session setup reminder.

    Runtime capture stays governed by the C5 .logging_disabled sentinel, so
    disabling __fish_config_op_logging makes the watcher inert without
    uninstalling. Install affects new Kitty windows only.

    Arguments:
      install    Symlink the watcher and add the managed block to kitty.conf
      uninstall  Remove the managed block and the watcher symlink
      status     Report wiring, watcher version, and C5 logging state
      dismiss    Stop the per-session reminder
      help, -h, --help  Show this help

    Exit Status:
      0  Success, or help was shown
      1  kitty missing, or a write failure
      2  Unknown command

    Example:
    kitty-logging install
    kitty-logging status

**Dependencies:** `kitty`, `__kitty_logging_dir`, `__kitty_logging_version`, `__kitty_logging_watchers`

**Classification:** `bypasses-shadow(grep,mkdir,rm)`

### ld

    Synopsis:  ld

    Launches lazydocker targeting the currently active Docker context by
    resolving the host endpoint from docker context inspect.

    Exit Status:
      1  docker or lazydocker is not installed
      2  Unexpected argument (takes none)

    Example:
    ld

**Dependencies:** `docker`, `lazydocker`

### open-url

    Synopsis:  open-url [-s|--silent] [-v|--verbose] <url>
               open-url --help

    Opens a URL (or file:// URI) in the best available graphical web browser,
    backgrounded so it never blocks the terminal. Resolves a real browser
    binary rather than deferring to xdg-open, whose MIME dispatch can hand
    local text/html files to non-browser apps (e.g. ebook readers).

    Silent by default: prints nothing on success (errors always go to stderr);
    --silent / -s is accepted for explicitness.

    Resolution order:
      1. $fish_help_browser  (explicit override)
      2. $BROWSER            (validated; errors if not a command)
      3. xdg-mime default handler for x-scheme-handler/https
      4. First known browser binary found in a built-in list
      5. xdg-open            (last resort)

    Arguments:
      url            The URL or file:// URI to open (required)
      -s, --silent   Suppress success output (the default)
      -v, --verbose  Print which browser is being launched
      -h, --help     Print usage and exit

    Exit Status:
      0  Browser launched
      1  Invalid $BROWSER, or no browser found
      2  Unknown option, or no URL given

    Notes:
      Typo abbreviation: url-open (expands to open-url on space/enter).

    Example:
    open-url https://git.rootiest.dev/rootiest/fish-config
    open-url -v https://fish.rootiest.fyi/

**Dependencies:** `xdg-mime`, `xdg-open`

**Used by:** `repo-open`

### rand_string

    Synopsis:  rand_string [COMPONENTS/MODIFIERS]...

    Generates a random, memorable string using a sequence of specified word
    categories and formatting modifiers. Words are pulled from curated
    plain-text databases bundled in data/words/.

    Modifiers like --separator and --case are evaluated sequentially and
    apply only to the components that follow them.

    Supported Components:
    <category>      A bundled word list (e.g. adjective, animal, color, name, noun, verb)
    digits=<N>      N random digits (e.g. digits=3 -> 842)
    literal=<text>  A static string component (e.g. literal=TEST)

    Arguments:
      -s, --separator=<sep>   Delimiter for subsequent words (dash, underscore, dot, none, or literal chars)
      -c, --case=<casing>     Casing for subsequent words (lower, upper, title)
      -h, --help              Show usage help

    Exit Status:
      0  String generated successfully
      1  Word lists directory not found
      2  Unknown category

    Notes:
      Falls back to random choice if GNU shuf is missing, but shuf is
      much faster for files with >1000 lines.

    Example:
    rand_string adjective animal
    rand_string --case=title color animal --separator=dot digits=4
    rand_string literal=TEST --separator=underscore verb noun

**Dependencies:** `shuf`

**Classification:** `bypasses-shadow(cat)`

### replay

    Synopsis:  replay <commands>

    Runs the given commands in Bash and replays any resulting environment
    variable, alias, and directory changes back into the current Fish
    session. Useful for sourcing Bash-only scripts.

    Arguments:
      commands  Bash command string to execute and replay

    Exit Status:
      0  Commands ran successfully and changes were replayed
      1  Bash command exited with a non-zero status

    Example:
    replay "source ~/.bashrc"
    replay "export FOO=bar"

**Classification:** `bypasses-shadow(bash,cd)`

### repo-open

    Synopsis:  repo-open [-p|--print] [-r|--root]
               repo-open --help

    Opens the web page for the current repository's origin remote in a
    browser (via open-url). Deep-links to the current branch when it exists
    on the remote, falling back to the remote's default branch (main/master)
    otherwise, and to the current sub-directory when invoked below the repo
    root.

    The remote URL is normalized from both HTTPS and SSH/scp forms
    (git@host:owner/repo.git, ssh://…, https://…). The web path layout is
    provider-specific; the provider is resolved in this order:

      1. git config browse.provider   (per-repo or --global override)
      2. Hostname heuristic           (github / gitlab / gitea / bitbucket;
                                        codeberg → gitea)
      3. Default: github-style layout

    For a self-hosted host the heuristic can't classify (e.g. a Gitea or
    GitLab instance on a custom domain), set the provider once:

      git config browse.provider gitea

    Arguments:
      -p, --print  Print the resolved URL instead of opening it
      -r, --root   Ignore the current sub-directory; link to the repo root
      -h, --help   Print usage and exit

    Exit Status:
      0  URL opened, or resolved with -p/--print
      1  Not a git repo, no origin remote, or browser launch failed
      2  Unknown option, or an unexpected argument

    Returns:
      With -p/--print, the resolved repository URL, printed to stdout

    Notes:
      Typo abbreviation: open-repo (expands to repo-open on space/enter).

    Example:
    repo-open              # open current branch (+ subdir) in browser
    repo-open --print      # just print the URL
    repo-open --root       # repo home page for the current branch

**Dependencies:** `open-url`

### tmux-clean

    Synopsis:  tmux-clean

    Kills all detached tmux sessions. A session that any client is attached
    to keeps running, however many clients it has.

    Exit Status:
      0  Detached sessions killed, or none found
      1  tmux is not installed
      2  Unexpected argument (takes none)

    Example:
    tmux-clean

**Dependencies:** `tmux`

### wake-lock

    Synopsis:  wake-lock <command> [args...]

    Runs a command under systemd-inhibit to prevent the system from idling
    or sleeping for the duration of the command.

    Arguments:
      command  Command to run with sleep inhibition active
      args...  Arguments forwarded to the command

    Exit Status:
      0  Command ran and completed
      1  systemd-inhibit is not installed
      2  No command provided

    Example:
    wake-lock rsync -avz src/ dest/

**Dependencies:** `systemd-inhibit`

# 6. DEPENDENCY CATALOG

`fish-deps` manages these tools. Run `fish-deps` to check status,
`fish-deps install` to install missing Required/Recommended ones, or add
`--optional`, `--terminals`, or `--all` to also include the Optional and/or
Terminal Emulators tiers. Name tools to install only those, from any tier:
`fish-deps install gh gt`. Add `--yes` to take every default without being
asked, for scripts.

## Required

| Tool | Description |
|---|---|
| `fish` | Fish shell >= 4.0 |
| `fzf` | Fuzzy finder; >= 0.48 for its key bindings (`fzf-update` installs the latest) |

## Recommended

| Tool | Description |
|---|---|
| `cargo` | Rust toolchain (via rustup); used by `fish-deps` to install Rust-based tools and to build fish from source. All paths are gated on `type -q cargo` and degrade gracefully. Building needs a C compiler to link; `fish-deps` offers to install one (`build-essential`, `base-devel` or `gcc`) the first time it is needed. |
| `starship` | Cross-shell prompt; loaded via `type -q starship` guard. Without it the Catppuccin nim-style fallback prompt activates. |
| `uv` | Python package and project manager (Astral); used by the fish-from-source build path in `fish-deps`, which has it run the build with Sphinx so fish's man pages are rendered. Any system Python 3 works; `uv` downloads one itself only when the system has none. All consumers degrade gracefully without it. |
| `direnv` | Per-directory environment loading; integration is fully guarded with `type -q direnv`. Without it the `direnv` hook is simply not loaded and auto-venv activates normally. |
| `paru` | AUR helper (Arch only; preferred); guarded throughout — non-Arch systems silently skip AUR-specific paths. `fish-deps` neither offers it nor reports it as missing unless `os-release` identifies an Arch-based system. |
| `yay` | AUR helper (Arch only; fallback to `paru`); same guards apply. |
| `eza` | Modern `ls` replacement |
| `zoxide` | Smart cd with frecency |
| `lsd` | `ls` replacement (fallback to `eza`) |
| `bat` | Syntax-highlighted `cat` |
| `ov` | Modern pager (replaces `less`); also backs the `logs` viewer. Not a Rust crate, despite the name collision with an unrelated `ov` crate on crates.io. Prefers `go install github.com/noborus/ov@latest` when `go` is available (always gets the latest release, and covers distros like Debian/Ubuntu that don't package `ov` in their base repos); falls back to the system PM (AUR on Arch) otherwise. When the system PM has no `ov` and Go is missing, `fish-deps` offers to install Go first and then runs `go install`; a system package method the PM's index does not carry is left out rather than offered only to fail. |
| `ripgrep` | Fast line search |
| `trash` | Safe delete (`trash-cli`); backs the `rm` and `scrub` wrappers. |
| `python3` | Standalone interpreter — used by the `paru`/`yay` log cleaner. Note: `uv` does not provide `python3` on PATH, and Arch's base does not include it, so it is listed separately. All consumers degrade gracefully without it. |

## Optional

Single-purpose tools that back one wrapper function (or less) and only
matter if you already use that specific tool. Skipped by
`fish-deps install`/`sync` unless you pass `--optional`.

| Tool | Description |
|---|---|
| `btop` | Modern resource monitor; backs the `top` wrapper (falls back to system `top`). |
| `dust` | Disk usage tree (Rust); one of two backends for the `du` wrapper (falls back to system `du`). |
| `duf` | Disk usage/free overview; the other backend for the `du` wrapper (falls back to system `du`). |
| `prettyping` | Colorized `ping` wrapper; backs the `ping` wrapper (falls back to system `ping`). |
| `go` | Go toolchain; only used to install `ov` via `go install` (see below), which gets the latest release and doesn't depend on your distro packaging `ov`. `fish-deps` maps the package name per distro (`go` on Arch/Homebrew, `golang-go` on Debian/Ubuntu, `golang` on Fedora) and offers to install Go itself when `ov` needs it, even though this entry is in the Optional tier. A distro's Go may be older than `ov` asks for; from Go 1.21 on, it then fetches the newer toolchain it needs by itself. |
| `lazygit` | Terminal git UI; only referenced by the `lg` abbreviation. |
| `lazydocker` | Terminal docker UI; backs the `ld` wrapper. |
| `docker` | Container runtime; gates the Docker context indicator in the right prompt and backs the `ld` wrapper. Both consumers are guarded with `type -q docker` and degrade gracefully without it. Installing the daemon package does not enable/start the service — do that yourself if you want it running. |
| `yt-dlp` | Video/media downloader; backs the `yt-dlp` wrapper function. The wrapper falls back to the system `yt-dlp` and the rest of the config works without it. |
| `screen` | GNU screen; fallback backend for `jobrunner` when `tmux` is unavailable. |
| `marktext` | Markdown editor; backs the `md` wrapper, which is the only thing that references it. No distro packages it under a common name, so `fish-deps` offers the AUR package (`marktext-bin`) on Arch and otherwise installs upstream's AppImage to `~/.local/bin/marktext`. |
| `firejail` | Sandbox; needed only by `md --read-only`, which uses it to make MarkText unable to save over the file it opened. Every other `md` invocation works without it. |
| `win32yank.exe` | Clipboard bridge for WSL2; backs the `y`/`p`/`hist` clipboard fallback chain when neither `wl-copy`/`wl-paste` nor `xclip` are present. `fish-deps` only offers to install it when WSL2 is detected (`microsoft` in `/proc/sys/kernel/osrelease`), downloading the pinned, checksum-verified `x86_64` release from GitHub to `~/.local/bin`. |

## Terminal Emulators

GPU-accelerated terminal emulators. Only one is ever relevant to a given
user — the one matching `$TERM` — so neither is installed by default.
Skipped by `fish-deps install`/`sync` unless you pass `--terminals` (or
`--all`).

| Tool | Description |
|---|---|
| `kitty` | GPU-accelerated terminal; unlocks kitty-specific abbreviations and `--hyperlink-format=kitty` in the `rg` wrapper when `$TERM = xterm-kitty`. |
| `wezterm` | GPU-accelerated terminal; unlocks WezTerm-specific abbreviations when it's the active terminal. |

## Integrations

Opt-in third-party services that require their own account/setup.

| Tool | Description |
|---|---|
| `wakatime` | Developer time tracking |
| `tailscale` | Mesh VPN client |
| `gt` | The official Gitea command-line client (`gitea-cli`, which replaced the deprecated `gt`). Installed from the system package where there is one (`gitea-cli` on Arch/CachyOS and Homebrew); otherwise, and as the alternative, `fish-deps` downloads the latest release from `dl.gitea.com` to `~/.local/bin/gt`, verified against the `.sha256` file published next to it. |
| `gh` | GitHub command-line client. Installed from the system package (`github-cli` on Arch, `gh` elsewhere) where there is one; otherwise, and as the alternative, `fish-deps` downloads the latest `cli/cli` release tarball, verifies it against the release's `checksums.txt`, and installs its `bin/gh` to `~/.local/bin/gh`. |

The release downloads are for `x86_64` and `aarch64` only. `fish-deps update`
refreshes a copy in `~/.local/bin` from the latest release, and upgrades a
packaged copy through the package manager.

## Install Methods

The install priority for each tool:

| Method | Packages |
|---|---|
| `cargo` | Rust tools (`eza`, `lsd`, `bat`, `dust`, `ripgrep`, `trashy`, `zoxide`, `starship`) — always gets the latest crate version, built with `--locked` |
| `go install` | `ov` — preferred over the system PM when `go` is available; always gets the latest release |
| system PM | `paru` / `apt` / `brew` / `dnf` / etc. — for tools without a crate or `go install` path |
| release download | `gt`, `gh` — the latest upstream release, checksum-verified, to `~/.local/bin`; offered after the system package, and the only method where the package manager has none |
| `git clone` | `fzf` — installed from GitHub to `~/.fzf/` |
| `curl` | `starship` installer, `fisher` bootstrap, `uv` installer |

Every `cargo` install passes `--locked`, so a crate is built against the
dependency versions it was published with. Without it, `cargo` ignores the
crate's lockfile and takes the newest compatible release of everything; that
is what made `eza` fail to compile against a newer `palette`.

Build prerequisites are not catalog entries. `fish-deps` offers them on demand,
once a method you chose needs them, and remembers the answer for the rest of
the run:

| Need | Used for | Packages |
|---|---|---|
| C compiler (`cc`) | linking every `cargo install` | `build-essential` (`apt`), `base-devel` (`pacman`), `gcc` (`dnf`, `yum`, `zypper`) |
| Rust toolchain | `cargo` being a bare rustup shim | `rustup default stable` |
| `unzip` | the `wakatime-cli` release zip | `unzip` |
| Go | `go install` of `ov` | `golang-go` (`apt`), `golang` (`dnf`, `yum`), `go` (others) |

`unzip` is deliberately not a catalog tier: one integration's download needs
it, and a dependency that shows up in every `fish-deps` report for that is
noise. `_fish_deps_wakatime_binary` says plainly when it is missing.

Installer scripts (`rustup`, `uv`, `starship`, `lazydocker`) are downloaded
to a temporary file and run only after the download succeeds; they are never
streamed into `sh`. The rustup installer runs with `--no-modify-path`:
`config.fish` already puts `$CARGO_HOME/bin` on `PATH`, so rustup's own
`conf.d/rustup.fish` would only duplicate it. Downloaded binaries (`wakatime-cli`, `gt`, `gh`,
`win32yank.exe`, the MarkText AppImage) are checked against a SHA-256 digest
before they are made executable: the release's published checksum file for
`wakatime-cli`, `gt` and `gh`, the digest GitHub records for the MarkText
asset, and a pinned digest for `win32yank.exe`, whose upstream publishes none.
A failed download or checksum mismatch aborts that install and reports
failure, and leaves any copy already installed in place.

If [spinbar](https://git.rootiest.dev/rootiest/spinbar) 0.3 or later is
installed, downloads show a spinner. It is optional, and `fish-deps` does not
manage it. Its `SPINBAR_SPINNER` variable picks the spinner's style.

## Unattended installs

`fish-deps install --yes` answers every `fish-deps` prompt with its default
without reading input: each missing tool is installed, through the first
method in its list, and any prerequisite that method needs is installed too.
If that method fails, the next one in the list is tried, and so on; the tool
is reported as failed only when every method has failed. A cancellation (`q`,
`Ctrl+C`) still stops the run at once.
Prompts that belong to other programs still appear, such as the `sudo`
password, or an installer script's own questions. Combined with tool names it
installs exactly what a script needs; from a `bash` bootstrap script:

    fish -c 'fish-deps install --yes gt gh'

A name that is not in the catalog, or an unknown option, is a usage error:
`fish-deps` exits 2 before doing anything. Tool names work the same way with
`fish-deps update` and `fish-deps sync`.

---

# 7. CUSTOMIZATION

This section explains how to adapt the configuration to your specific workflow, including local machine overrides and opinionated component toggles.


## Machine-local Configuration

Place machine-specific settings that should not be committed to git in:

    $__fish_user_dots_path/local.fish

`__fish_user_dots_path` defaults to `~/.config/.user-dots/fish`. Set a
custom location with:

    set -U __fish_user_dots_path /path/to/your/dots/fish

Typical uses: additional PATH entries, local aliases, hostname-specific env
vars, work-specific tool configs.

For convenience, a git-ignored `user-dots` symlink in the fish config
directory tracks `$__fish_user_dots_path` so the overlay can be browsed from
`~/.config/fish/`. It is created if missing and repointed if the path changes.
Opt out by setting `__fish_user_dots_symlink` to a falsy value, or toggling
"Dots link" off on the `config-settings` Paths page — this stops generation and
removes any existing link. It only ever manages a symlink and never clobbers a
real file or directory at that path.


## Secrets and API Keys

    $__fish_user_dots_path/secrets.fish

Store API tokens, GPG keys, private credentials here. This file is never
committed. It is sourced by `local.fish` directly, not by `config.fish`.

`local.fish` is sourced at the end of `config.fish` on every interactive
session, so it and its companion `secrets.fish` can override anything set
earlier.


## Overriding Configuration Variables

Any variable set in `local.fish` after the main config loads takes effect.
Example: to increase the scrollback history limit:

    # in local.fish
    set -gx SCROLLBACK_HISTORY_MAX_FILES 200


## Fish Universal Variables

Some settings (`fzf` colors, theme) are stored in `fish_variables` via
`set -U`. These are machine-local and git-ignored. Do not commit
`fish_variables`.


## Opinionated Components (Minimal Mode)

Every opinionated piece of this config is active by default but can be
switched off through six category opt-out variables, each evaluated via
`__fish_variable_check`. Set a variable to any falsy value (0, false, no,
off, n) to disable its category; erase it or set a truthy value (1, true,
yes, on, y) to re-enable. Unset means enabled — except for C5 logging, which
is opt-in (see below).

An explicit per-category truthy value takes precedence over the master
switch: setting `__fish_config_opinionated`=0 disables all unset categories,
but a category with an explicit truthy value remains enabled regardless.

C5 (logging) is the one exception to "unset means enabled". Because it
writes terminal output to disk, it is opt-in: unset means disabled, and the
master switch cannot enable it. Only an explicit truthy value turns logging
on.

    Variable                        Disables
    ────────────────────────────────────────
    __fish_config_op_aliases        Command shadows and flag injection:
                                    ls->eza, cat->bat, cd->zoxide,
                                    rm->trash, less->ov, top->btop,
                                    ping->prettyping, ssh->kitten,
                                    du->duf/dust, mkdir/bash wrappers,
                                    history timestamps, grep/cp/mv/wget
                                    flag injection, help intercept, claude
                                    AGENTS.md auto-link
    __fish_config_op_autoexec       Startup side-effects: Fisher
                                    bootstrap, theme apply, paru/yay
                                    wrapper generation, auto venv
                                    activation, WakaTime hook
    __fish_config_op_overrides      Key and env overrides: Vi mode,
                                    exit->smart_exit, PAGER/MANPAGER,
                                    CDPATH, XDG tool homes, bang-bang
                                    system, autopair, puffer, starship
                                    prompt, theme colors,
                                    FZF_DEFAULT_OPTS, right prompt
    __fish_config_op_integrations   Terminal/tool coupling: Kitty/
                                    WezTerm window abbreviations, done
                                    notifications, spwin/tab/split,
                                    hist, logs, upgrade, WakaTime
    __fish_config_op_logging        Logging & capture (OPT-IN — this one
                                    is off unless explicitly enabled):
                                    scrollback capture on exit, paru/yay
                                    AUR log wrappers, Kitty watcher
                                    capture; sentinel file coordinates
                                    cross-process state
    __fish_config_op_greeting       Greeting & first-run UI: per-session
                                    fish_greeting override (defines empty
                                    function late in config.fish to
                                    suppress distro greetings such as
                                    CachyOS fastfetch); first-run welcome
                                    banner in conf.d/first_run.fish

Examples:

    # Disable command shadows only (rm becomes plain rm again):
    set -U __fish_config_op_aliases off

    # Turn session logging on (opt-in; off until you do this):
    set -U __fish_config_op_logging on

    # Full minimal mode — disable all six categories at once:
    set -U __fish_config_opinionated 0

    # Re-enable everything (except C5 logging, which stays opt-in):
    set -Ue __fish_config_opinionated

    # Minimal mode but keep the greeting:
    set -U __fish_config_opinionated 0
    set -U __fish_config_op_greeting 1
    # (erase both to go back to full-flavor defaults)

For an interactive alternative to setting these variables by hand, run
`config-settings` — a full-screen TUI that flips any category (including C5
logging) on or off, per session or universally. See its entry in Section 5.

NOTE:
  - Command shadows (rm, cat, ls, ...) react immediately; conf.d-level components (bindings, prompt, abbreviations, hooks) take effect in new shells.
  - With aliases disabled, rm falls back to bare `command rm` — files are deleted permanently, not trashed.
  - Disabled integration commands (`spwin`, `tab`, `split`, `hist`, `logs`, `upgrade`) print an error naming the variable that disabled them.
  - On CachyOS, the distro fish config's own aliases, history override, and bang-bang bindings are stripped per category as well.

### Sub-categories

Each of the six categories further sub-divides into two to six
sub-categories, each with its own `__fish_config_op_<category>_<subcategory>`
variable (e.g. `__fish_config_op_aliases_filesystem`). These follow the
exact same truthy/falsy/unset cascade one level deeper: an explicit
sub-category value overrides the master switch and the parent category's
setting, and an unset sub-category inherits from its parent category (which
in turn inherits from `__fish_config_opinionated`). Run `config-settings` and
press Enter on a category row to browse and toggle its sub-categories
interactively. See Components Reference for the
full sub-category breakdown of every category.


## Agent Memory Vault

    __fish_agent_vault_dir

    Overrides the agent memory vault location. Defaults to
    $XDG_DATA_HOME/agent-vault (or ~/.local/share/agent-vault). The vault
    root is kept private (mode 700, whatever the umask); a laxer existing
    root is tightened silently on the next agents-vault run.

    __fish_agent_vault_autopush

    When set to 1, agents-vault also pushes on wrapper launch. Defaults to
    off: the vault commits locally on every launch and the push happens in
    the background (see __fish_agent_vault_bgpush) or from an explicit
    agents-vault --push. The autopush push is synchronous, so with it on
    the pull and the push are each capped at 20 seconds; an explicit
    --push is left uncapped.

    __fish_agent_vault_bgpush

    Set to 0 to switch off the background push the claude and agy wrappers
    start (agents-vault --push-bg). On by default, and inert until the
    vault has a remote. Also off when auto-execution (C2) is disabled.

    __fish_config_agent_vault_remote_hint_dismissed

    Universal variable set by agents-vault --dismiss-hint. While it is set
    the once-per-session "vault has no remote" hint is not printed. Erase
    it (set -e -U __fish_config_agent_vault_remote_hint_dismissed) to see
    the hint again.

NOTE:
With the background push switched off and autopush off, backups accumulate
locally and never reach the remote. Run `agents-vault --status` to see the
remote and what the last background push did.


## Prompt and Theme

### Starship

The primary prompt is Starship, initialized by `conf.d/starship.fish`.
Configure it via `~/.config/starship.toml` (or the file `$STARSHIP_CONFIG`
names). The default this configuration is designed around ships as
`data/starship.toml`: `fish-deps` install puts it in place when no config
exists, and `fish-deps` install starship-config replaces an existing one,
keeping a timestamped backup. The same file serves every machine: its
leading icon comes from fish through `$STARSHIP_HOST_ICON`, a per-host icon
when one is set, else the distro's (CachyOS shows the Arch icon). See
Section 11, Personalization, "Prompt host icon".

`conf.d/starship.fish` defines a `fish_prompt` wrapper that only activates when
`starship` is in PATH and C3 overrides are enabled (see Opinionated
Components above). It emits OSC 133;A (prompt start) immediately before
Starship renders and OSC 133;B (input start) immediately after, placing
both markers on the prompt line itself. This allows ov to use them as
sticky section headers when browsing scrollback logs. It also prints a
blank line before the prompt, skipped in private mode or on a freshly
cleared screen. Without Starship, fish's built-in prompt handles these
markers automatically.

### Catppuccin Fallback Prompt

When Starship is absent or C3 overrides are disabled, a built-in nim-style
two-line prompt activates from `functions/fish_prompt.fish`. No external
dependencies — fish builtins only.

Layout (a dim job line appears between the two rows for each running
background job):

    ┬─[user@host:~/path] (main)
    │ nvim notes.md
    ╰─>$

Elements:

    Segment           Meaning
    ────────────────────────────────────────────────────────────────
    user              Yellow (Catppuccin Yellow); red if root
    @host             Blue (local) or Teal (SSH)
    ~/path            prompt_pwd abbreviation (Catppuccin Text)
    ─[N/I/R/V/O]      Vi-mode indicator (Normal/Insert/Replace/Visual/Operator);
                      shown only when vi or hybrid key bindings are active
    ─[V:name]         Active Python venv basename; omitted when none
    (main)            Current git branch in Catppuccin Pink, with ↑/↓
                      upstream-tracking arrows when applicable;
                      omitted outside repos
    ┬─ / ╰─>          Connector lines: Catppuccin Green on success,
                      Red on failure

The right prompt (`fish_right_prompt.fish`) always renders, independently of
which left prompt is active:

    Segment           Shown when
    ────────────────────────────────────────────────────────────────
    ✘ <code>          The previous command exited non-zero (red)
    󰡨 <context>       docker and starship are both installed, C3
                      overrides are enabled, and the active Docker
                      context is set and non-default
    <timestamp>       Always (dim, Catppuccin Overlay0)

The exit-status and Docker segments are independent — for example, right
after a failing command with a non-default Docker context active:

    ✘ 1  󰡨 myctx  Fri Jun 12 00:51:21 2026

A successful command with the same Docker context shows the segment too:

    󰡨 myctx  Fri Jun 12 00:51:21 2026

And without Starship (or with C3 disabled, or Docker not installed), only
the exit-status prefix and timestamp ever appear:

    ✘ 1  Fri Jun 12 00:51:21 2026

### FZF

FZF is themed to Catppuccin Mocha via `FZF_DEFAULT_OPTS`, set in
`conf.d/theme.fish` (opinionated; disabled by `__fish_config_op_overrides`,
see Opinionated Components above). The colors applied:

    Hex        Role                     Catppuccin name
    ────────────────────────────────────────────────────────
    #1E1E2E    Background               Base
    #313244    Highlighted background   Surface0
    #45475A    Selected background      Surface1
    #CDD6F4    Foreground               Text
    #F38BA8    Highlight / header       Red
    #CBA6F7    Info / prompt            Mauve
    #B4BEFE    Marker                   Lavender
    #F5E0DC    Spinner / pointer        Rosewater
    #6C7086    Border                   Overlay0

To customize, override `FZF_DEFAULT_OPTS` in `local.fish` — it is sourced after
`conf.d/theme.fish` on every session, so a `set -Ux FZF_DEFAULT_OPTS ...`
there always wins.

### Catppuccin Mocha Syntax Highlighting

The Catppuccin Mocha theme ships with this config as
`themes/catppuccin-mocha.theme`. `conf.d/theme.fish` saves it to universal
variables (`fish_variables`) once, at the first prompt (opinionated; disabled by
`__fish_config_op_overrides`, see Opinionated Components above), and records
that in `__fish_config_theme_saved`; `conf.d/first_run.fish` also applies it
to the very first session. Three other bundled variants are available in
themes/: `catppuccin-latte`, `catppuccin-frappe` and `catppuccin-macchiato`.

`catppuccin-mocha`, `catppuccin-frappe` and `catppuccin-macchiato` are exact
copies of the themes fish ships from 4.4 on; they are bundled so fish versions
without them still have them. Each holds a Latte `[light]` section and its own
`[dark]` section: fish 4.3 and newer pick one to match the terminal background,
older versions use the dark colors. `catppuccin-latte` (which fish does not
ship) always applies Latte. To switch for good (`theme choose` lasts only for
the current session):

    fish_config theme save catppuccin-latte

---

# 8. COMPONENTS REFERENCE

The following tables detail every component in each category. Use this
reference to understand exactly which behaviors change when you toggle a
category variable.

    Category   Description
    ──────────────────────────────────────────────────────────────────────────
    C1         Command Shadows — Wraps destructive commands (rm, cp) to be safe by default
    C2         Startup Side-Effects — Bootstraps Fisher, generates wrappers, auto-activates venvs
    C3         Overrides — Overrides cd, sets Vi mode, binds <CR> to smart_enter
    C4         Integrations — Kitty/Wezterm integrations, starship hooks, fzf theme
    C5         Logging and Capture — Session logs, command duration
    C6         Greeting & First-Run UI — Custom startup banner

Each category further sub-divides into several sub-categories, each with
its own `__fish_config_op_<category>_<subcategory>` toggle -- see that
category's page for its sub-category list.

## Accepted values for guard variables

Every guard variable (`__fish_config_opinionated`, the six
`__fish_config_op_<category>` variables, and every
`__fish_config_op_<category>_<subcategory>` toggle) is read the same way,
case-insensitively:

    Truthy (enable)       1  true  yes  on  y
    Falsy (disable)       0  false  no  off  n

An unset, empty, or unrecognized value is treated as unset: the toggle falls
back to the next level (sub-category to category, category to master switch)
and finally to the category default. Opt-in C5 logging stays off. A value that
is set but unrecognized (a typo such as `disabled` or `ture`) also prints a
one-time warning to stderr per variable per shell session, naming the variable
and the value; the toggle is otherwise still ignored.

## Per-function overrides: `C0`/`always`

Every guarded function or file can also carry a reserved `always/on` or
`always/off` tag in its `# COMPONENT` header, independent of every C1-C6
category and sub-category toggle and invisible to `config-settings`. An
`always/off` tag disables that function unconditionally; an `always/on`
tag enables it unconditionally, ignoring the state of every other tagged
sub-category. This is a per-function escape hatch for cases too granular
or too idiosyncratic to justify a taxonomy entry -- edit the header
directly and run `__fish_config_op_registry_rebuild` to apply the change.

Not every startup action is a component. Adding the user-dots `functions/`
directory to the front of `$fish_function_path`
(`conf.d/user-dots-functions.fish`) and its `completions/` directory to the
front of `$fish_complete_path` (`conf.d/user-dots-completions.fish`) are
deliberately unguarded: each directory exists only if you created it, and
gating them would silently unload your own functions and completions.

## C1 — Command Shadows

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

### Machine-readable list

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

### Sub-categories

`__fish_config_op_aliases` sub-divides into six sub-categories, each with
its own `__fish_config_op_aliases_<slug>` toggle:

### filesystem

`ls`, `cat`, `cd`, `du`, `mkdir`, `rm`, `mv`, `wget`, and `cd`/zoxide navigation --
the everyday filesystem-inspection and -modification shadows.

### search

`rg`, with its Kitty hyperlink formatting.

### network

`ping`, `ssh`, and `yt-dlp` -- shadows that talk to the network.

### monitor

`top` -> `btop`.

### shell-tools

`bash` (XDG bashrc + `$SHELL` reset), `less` (`$PAGER` fallback chain),
the `help config` interception, and `export` (`bash`'s `-p`, `-n` and
`-f` flags; `export PATH=$PATH:/x` keeps every element).

### dev-tools

`claude` (AGENTS/ scaffolding) and `edit` (multi-editor
launcher), plus `agy`.

### For function authors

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

## C2 — Startup Side-Effects

These run automatically without any user action. Disabling
`__fish_config_op_autoexec` prevents all of them.

    Component                  Trigger              What it does
    ───────────────────────────────────────────────────────────────────────────
    Fisher bootstrap           First shell only     Downloads and installs fisher
    Fisher update              After bootstrap      Installs all fish_plugins entries
    Catppuccin Mocha theme     First shell only     Applies theme via fish_config
    paru wrapper               Every startup        Writes ~/.local/bin/paru wrapper
    yay wrapper                Every startup        Writes ~/.local/bin/yay wrapper
    Python venv activation     On every cd          Sources .venv/bin/activate.fish
    WakaTime command hook      On every command     Reports to WakaTime API
    Auto-pull fast-forward     On entering a repo   Background ff-only git pull
    Vault background push      On claude/agy launch Background push of unpushed vault commits
    user-dots symlink          Every startup        Links $__fish_config_dir/user-dots
                                                    to $__fish_user_dots_path

When C2 is disabled: no Fisher install, no theme application, no `paru`/`yay`
wrapper generation, no automatic venv activation, no WakaTime reporting,
no `auto-pull` (the PWD handler is never registered), no background push of
the agent memory vault (`agents-vault --push-bg` still commits), and the user-dots
convenience symlink is not created. The symlink is git-ignored and only ever
managed as a symlink — a real file or directory at that path is left untouched.
The symlink has its own opt-out independent of C2: set `__fish_user_dots_symlink`
to a falsy value (or toggle "Dots link" off on the `config-settings` Paths page)
to stop generating it and remove any existing link — honoured even when C2 is
enabled. Managed by the `__fish_user_dots_link` helper.
The first-run completion marker (`__fish_config_first_run_complete`) is still
set so the init does not re-run on subsequent shells. A failed Fisher bootstrap
is tracked separately (`__fish_config_bootstrap_pending`) and retried at most
once a day while C2 and the `plugin-management` sub-category are enabled.

Python venv activation fires on every directory change. If a directory uses
`direnv` (`.envrc` present), `direnv` takes priority and auto-venv is skipped for
that directory.

Auto-pull fast-forwards opted-in repositories in the background when you cd
into them. The fish-config repo is always covered; other repos are added with
the `auto-pull` command (see its entry in the functions reference). It only
ever fast-forwards a clean repo whose branch has an upstream — never rebases,
merges, or overwrites work — so it is a no-op on dirty trees, divergent
branches, or repos without a remote. Its fetch never prompts for
credentials, passphrases or host keys; a remote that needs them, or cannot
be reached, is skipped quietly (within 10s for `ssh`, 60s overall where
`timeout` is installed). The handler fires once per repo entry
(not on every sub-directory `cd`). The registry is machine-local at
`$__fish_user_dots_path/auto-pull.list` (defaults to `~/.config/.user-dots/fish/auto-pull.list`) and is never committed.

### Sub-categories

`__fish_config_op_autoexec` sub-divides into five sub-categories, each
with its own `__fish_config_op_autoexec_<slug>` toggle:

### plugin-management

Fisher bootstrap on first run.

### pkg-wrappers

`paru`/`yay` wrapper generation.

### venv

Automatic Python virtualenv activation.

### telemetry

The WakaTime hook's startup bootstrap.

### sync

Auto-pull background fast-forward, and the user-dots convenience symlink.

## C3 — Key and Environment Overrides

These change fundamental shell behavior: how keys work, which pager opens,
and what the prompt looks like. Disabling `__fish_config_op_overrides` removes
all of them.

    Override                  What it replaces or sets
    ───────────────────────────────────────────────────────────────────────────
    Vi mode                   fish_vi_key_bindings replaces default Emacs mode
    PATH setup                Prepends custom bin directories to the PATH
    exit → smart_exit         exit wrapper that captures scrollback before closing
    PAGER=ov                  ov used by git, man, and all $PAGER-aware tools
    EDITOR=nvim               nvim fallback to vi for git commit, etc.
    GPG_TTY                   Sets GPG_TTY to current terminal tty (only when one exists)
    CLAUDE_CODE_NO_FLICKER=1  Suppresses terminal flicker in Claude Code
    Tool homes                CARGO_HOME, GNUPGHOME, etc. on XDG paths for new tools
    MANPAGER=bat pipeline     man pages rendered with syntax highlighting
    CDPATH=. ~/projects ~     bare dir names resolve against ~/projects and ~
    Bang-bang system          ! and $ keys expand history; !^, !*, !-N, !?str?,
                              ^old^new abbreviations; six expand_bang_* helpers
    Autopair                  ( [ { " ' auto-close to (), [], {}, "", ''
    Puffer key intercepts     . ! $ * keys intercepted for smart expansion
    Bash fallback on Enter    a line Fish cannot parse but Bash can runs via bashrun
    Listing on empty Enter    an empty line runs ls (+ git status -sb in a repo)
    Starship prompt           fish_prompt replaced by Starship + OSC 133 markers
    Catppuccin theme          bundled catppuccin-mocha saved once (universal)
    FZF_DEFAULT_OPTS          FZF themed to Catppuccin Mocha colors
    Right prompt              fish_right_prompt: exit code (on failure) + dim timestamp; always rendered; Docker context added when starship+C3 active
    DO_NOT_TRACK=1            Universal telemetry opt-out for tools and AI agents
    DISABLE_TELEMETRY=1       Telemetry opt-out for telemetry-aware CLIs

The bang-bang system spans `key_bindings.fish`, `abbr.fish`, `puffer.fish`, and
six `expand_bang_*.fish` functions. All are gated together — disabling C3
removes the entire bang-expansion system at once.

When C3 is disabled, `exit` falls back to `builtin exit` with no scrollback
capture, no Kitty IPC, and no file I/O on exit. The scrollback capture block
is independently controlled by C5 (see below).

### Sub-categories

`__fish_config_op_overrides` sub-divides into four sub-categories, each
with its own `__fish_config_op_overrides_<slug>` toggle:

### key-bindings

Vi mode, autopair, puffer key intercepts, bang-bang history expansion,
the Bash fallback on Enter, the listing on an empty Enter, and
`smart_exit`'s plain-exit path.

### environment

`$PATH`, `$PAGER`/`$EDITOR`/`$GPG_TTY`, `$CLAUDE_CODE_NO_FLICKER`, `$CDPATH`,
and the XDG tool homes (`$CARGO_HOME`, `$GNUPGHOME`, ...) of tools that have no
data yet; an XDG directory already in use stays exported either way.

### prompt

Starship, the right prompt, the Catppuccin theme save, and FZF
theming (`$FZF_DEFAULT_OPTS`) -- all driven by the same guard as a single
unit, not independently toggleable from each other.

### privacy

`$DO_NOT_TRACK` and `$DISABLE_TELEMETRY` environment variables for
telemetry opt-out across CLI tools, runtimes, and AI agents.

NOTE:
The `claude` wrapper removes both variables from the `claude` process
only. claude-code turns off feature-flag evaluation when either is set,
and Remote Control (`/remote-control`, `--remote-control`) depends on a
feature flag. Commands `claude` runs through its Bash tool get both
variables back via `CLAUDE_CODE_SHELL_PREFIX` (unless you set that
yourself); `claude`'s hooks and MCP servers run without them.

The Claude desktop app never goes through that wrapper. It starts a login
shell to read your environment and passes the result to its sessions. When
that shell is fish, `config.fish` recognizes it by
`CLAUDE_DESKTOP_RESOLVING_ENVIRONMENT` and leaves both variables empty, with
the same `CLAUDE_CODE_SHELL_PREFIX`. Restart the app to pick up a change.

## C4 — Terminal and Tool Integration

These features couple the shell to specific external tools. Disabling
`__fish_config_op_integrations` disables all of them.

    Component                  Requires
    ───────────────────────────────────────────────────────────────────────────
    ≈ 60 Kitty/WezTerm abbrs    Active Kitty or WezTerm session
      (:w, :wv, :wh, :t, etc.)
    Done desktop notifications  Graphical desktop with a notification daemon
    spwin                      Kitty or WezTerm
    tab                        Kitty, WezTerm, or Konsole
    split                      Kitty or WezTerm
    hist                       fzf + wl-copy, xclip, or win32yank.exe (WSL2)
    logs                       fzf + ov; reads from ~/.terminal_history/
    upgrade                    paru or yay (Arch Linux only)
    WakaTime hook              wakatime CLI and a configured API key

Disabled integration commands (`spwin`, `tab`, `split`, `hist`, `logs`, `upgrade`) print
a colored error to stderr naming the variable that disabled them rather than
silently failing.

### Sub-categories

`__fish_config_op_integrations` sub-divides into five sub-categories,
each with its own `__fish_config_op_integrations_<slug>` toggle:

### terminal-abbrs

The Kitty/WezTerm abbreviation set.

### window-mgmt

`spwin`, `tab`, `split`.

### notifications

`done`'s completion notifications, and the WakaTime activity hook.

### history-logs

`hist`, `logs`.

### pkg-upgrade

`upgrade`.

## C5 — Logging and Capture

Five components capture shell output to disk. Unlike every other category,
C5 is opt-in: it stays off until `__fish_config_op_logging` is set to an
explicit truthy value, and a truthy master switch does not enable it. While
it is off, all capture is skipped and the logging wrappers are removed.

CAUTION: This configuration is capable of silently recording terminal output and secrets directly to disk. See below for details on how this capture mechanism works, where files are stored, and how to manage its state.

    # Turn it on (persistently, in every shell):
    set -U __fish_config_op_logging on

    # Turn it back off:
    set -U __fish_config_op_logging off     # or: set -Ue __fish_config_op_logging

    Component               What it captures
    ───────────────────────────────────────────────────────────────────────────
    Scrollback capture      Terminal session output saved to:
                            ~/.terminal_history/scrollback_YYYY-MM-DD_HH-MM-SS.log
    tmux pane capture       Continuous pane stream via pipe-pane, saved to:
                            ~/.terminal_history/tmux_<session>-w<win>-p<pane>_YYYY-MM-DD_HH-MM-SS.log
    zellij pane capture     Pane scrollback snapshot on shell exit, saved to:
                            ~/.terminal_history/zellij_<session>-p<pane>_YYYY-MM-DD_HH-MM-SS.log
    paru wrapper            All paru/AUR output captured to:
                            ~/.terminal_history/paru_YYYY-MM-DD_HH-MM-SS.log
    yay wrapper             All yay/AUR output captured to:
                            ~/.terminal_history/yay_YYYY-MM-DD_HH-MM-SS.log
    Kitty watcher           watcher.py captures scrollback when Kitty closes

NOTE: **Logs are private.** The log directory is created with mode 700 and
every log file with mode 600, whatever the umask, so other local users cannot
read them even when the home directory is 755 or 750. A directory left laxer by
an earlier version is tightened to 700 silently the next time logging uses it
(nothing is printed at shell startup), and the logs directly inside it are set
to 600 at that moment; subdirectories are not touched. The logs are still plain
text and can hold anything that was printed to the terminal: command output,
file contents, tokens. To keep them elsewhere or change how many are kept:

    set -U __fish_scrollback_history_dir ~/private/logs   # default: ~/.terminal_history
    set -U __fish_scrollback_history_max_files 50         # default: 100

NOTE: **Turning off logging does not delete any existing logs.**  
They remain in `$SCROLLBACK_HISTORY_DIR` (defaults to: `~/.terminal_history/`)
until you remove them manually.

The `tmux` capture starts automatically when fish launches inside any `tmux`
pane (`$TMUX` is set). It uses `tmux`'s native pipe-pane to stream all pane
output directly to disk without an intermediate process. Each fish shell
session gets its own log file; a new log is created on each shell start
(including exec fish and new splits). Before each new log, the oldest
`tmux_*.log` files are pruned (by modification time) to keep the total within
`SCROLLBACK_HISTORY_MAX_FILES`, matching the `paru`/`yay` wrapper behaviour.

The `zellij` capture works differently: Zellij has no live output-streaming
facility like pipe-pane, so the log is taken as a one-shot snapshot when the
shell exits, via `zellij action dump-screen --full --ansi` (the `--ansi` flag
preserves color). The dump is captured on the fish process's stdout and
written to the log file by fish itself (not via `--path`, which would make the
`zellij` server write the file). A `fish_exit` handler (registered whenever
`$ZELLIJ` is set) writes the pane's full scrollback and then prunes old
`zellij_*.log` files the same way. Because the capture happens at exit, toggling
`__fish_config_op_logging` takes effect on the next exit with no restart or
sentinel coordination needed — the C5 guard is re-checked when the handler
fires.

LIMITATION — `zellij` capture only fires on a clean shell exit (typing `exit`,
`Ctrl-D`, or a logout), because that is when the `fish_exit` handler runs. It does
NOT capture when you close a pane or quit `zellij` through `zellij` itself:

  - Closing a pane signals the shell and tears the pane down concurrently, so
    even if the handler runs, dump-screen may find the pane buffer already
    gone.
  - Quitting `zellij` kills the `zellij` server, and `dump-screen` needs a live
    server to read from — there is nothing left to snapshot.

This is a structural difference from `tmux`, NOT a bug. `tmux` streams pane output
to disk continuously via pipe-pane, so whatever was printed is already saved
no matter how the pane dies. Zellij can only snapshot, and the only reliable
snapshot point from the shell is a clean exit. To guarantee a `zellij` pane is
logged, end the session with `exit` or `Ctrl-D` rather than `zellij`'s close-pane
or quit actions.

The Kitty watcher is managed by the `kitty-logging` command: it symlinks the
watcher (`fish-config-watcher.py`) into the Kitty config directory and wires it
into `kitty.conf` via a managed block. Other scrollback-logging watchers in
`kitty.conf` are commented out; unrelated watchers keep running. Inside Kitty, a
non-blocking per-session reminder points first-time users at
`kitty-logging install` until they install or run `kitty-logging dismiss`; the
reminder is itself gated on C5, so it stays silent until you enable logging.
Unrelated watchers in `kitty.conf` don't hide it. Install affects new Kitty
windows only; runtime disable is still handled by the `.logging_disabled`
sentinel.

Logging coordination via sentinel file

C5 uses a sentinel file to synchronize state between the shell and
out-of-process components (the Kitty watcher and all running shells):

    ~/.config/fish/.logging_disabled

Because C5 is off by default, the sentinel is present on a fresh install —
the startup sync in `conf.d/logging-events.fish` reconciles it on every shell
start, so it appears without any action on your part.

Disabling `__fish_config_op_logging` (or leaving it unset):
  1. Creates the sentinel immediately in every open shell.
  2. Removes `~/.local/bin/paru` and `~/.local/bin/yay` logging wrappers;
     bare /usr/bin/paru and /usr/bin/yay are used instead.
  3. Kitty's `watcher.py` reads the sentinel on each save attempt and
     skips capture — no Kitty restart required.
  4. `smart_exit` stops saving scrollback logs.
  5. Stops `tmux pipe-pane` capture in every open fish shell inside `tmux`.

Enabling `__fish_config_op_logging`:
  1. Removes the sentinel in every open shell.
  2. Regenerates `paru`/`yay` logging wrappers in `~/.local/bin/`.
  3. Kitty watcher resumes capture on the next session exit.
  4. Restarts `tmux` pipe-pane capture in every open fish shell inside `tmux`.

Changes propagate to all running shells through an event handler that fires
whenever `__fish_config_op_logging` changes — no shell restart needed.

Note: C3 and C5 compose independently. C3 controls whether the `smart_exit`
wrapper is active at all; C5 controls only the scrollback-capture block
inside it. With C3 disabled, exit is plain builtin exit regardless of C5.

### Sub-categories

`__fish_config_op_logging` sub-divides into three sub-categories, each
with its own `__fish_config_op_logging_<slug>` toggle (all still opt-in
by default, inherited from C5's own opt-in behavior -- see §3 of the
design spec):

### terminal-capture

Kitty watcher scrollback capture, and `smart_exit`'s logging-guard path.

### multiplexer-capture

`tmux` `pipe-pane` and `zellij` `dump-screen` capture.

### pkg-logs

`paru`/`yay` AUR log wrappers.

## C6 — Greeting and First-Run UI

    Component                  What it shows
    ───────────────────────────────────────────────────────────────────────────
    First-run welcome banner   One-time message on first interactive session
    session-env setup hint     One-time hint (systemd systems, no environment.d
                               file yet) that `session-env setup` exists
    fish_greeting override     Empty function defined late in config.fish to
                               suppress distro greetings (e.g. CachyOS sets
                               fish_greeting to fastfetch by default)

When C6 is disabled, no greeting is printed by this config. Any greeting
set by the distro or other configs runs normally — this config simply does
not override it.

### Sub-categories

`__fish_config_op_greeting` sub-divides into two sub-categories, each
with its own `__fish_config_op_greeting_<slug>` toggle:

### first-run

The first-run welcome banner, and the one-time `session-env setup` hint.
The hint is a single line that never asks a question; it is shown once and
remembered in `__fish_config_session_env_offered`. Erase that variable to see
it again.

### greeting-message

The per-session `fish_greeting` override.

# 9. FISHER PLUGINS

Fisher is bootstrapped automatically on the **first interactive session** via
`conf.d/first_run.fish`. This also applies the Catppuccin Mocha theme and
prints a one-time welcome message (gated by `__fish_config_op_greeting`; set
it to 0 to suppress). Subsequent sessions skip all first-run logic with zero
overhead.

Fisher itself is downloaded from a pinned release tag (`_fisher_ref` in
`conf.d/first_run.fish`), never the floating `main` branch. If the download
fails (offline, HTTP error, empty or invalid body) or `fisher update` fails,
first-run prints an error to stderr and does not report success. The first-run
flag is still set, so the welcome banner and theme step never repeat, but the
failure is recorded in a separate universal variable,
`__fish_config_bootstrap_pending`, which holds the epoch time of the last
attempt. While it is set, a later interactive shell start retries only the
bootstrap step, at most once every 24 hours and at most once per shell session,
with short network timeouts so an offline start is not noticeably delayed.
Non-interactive shells never retry. Starts inside the 24-hour window print a
one-line hint on stderr; a successful retry prints one line and erases the
marker, and a failed retry refreshes the timestamp. To retry on the next start
without waiting, run:

    set -U __fish_config_bootstrap_pending 0

Until Fisher and the sponge plugin are installed, history secret filtering is
inactive, and a notice on stderr says so.

To re-trigger first-run initialization (e.g., after a fresh install or for
testing), run:

    set -Ue __fish_config_first_run_complete

Then open a new shell.

## Fisher-Managed Plugins

The following plugins are fully managed by Fisher. Their files are installed
into the repo directory by Fisher and are listed in `.gitignore` — do not
commit them. Fisher installs and updates them automatically, each at the
release tag pinned in `fish_plugins`.

- [`jorgebucaran/fisher`](https://github.com/jorgebucaran/fisher) — Plugin manager itself
- [`meaningful-ooo/sponge`](https://github.com/meaningful-ooo/sponge) — Remove failed commands from history

## Sponge History Filtering

Sponge removes failed commands from history and, via `conf.d/sponge_privacy.fish`,
also filters privacy-sensitive commands through three layers. Detection is
heuristic — pattern- and variable-name-based — so this reduces the risk of a
credential landing in persistent history; it is not a guarantee that no
secret can ever reach it, and it is not a substitute for rotating a
credential that gets typed in plaintext. Treat it as a safety net, not a
vault.

Sponge works through four event handlers. `conf.d/sponge_privacy.fish` loads
each of them by name at startup, so filtering works the same on every
supported fish version.

Layer 1 — Static patterns (universal, persistent across sessions):
Commands matching any of these structural signatures are never recorded:

- `--password` / `--token` / `--passphrase` / `--api-key` flags with values
- Inline env assignments: `GITHUB_TOKEN=xxx`, `MY_API_KEY=abc`
- Fish set with sensitive names: `set -gx GITHUB_TOKEN xxx`
- URLs with embedded credentials: `https://user:pass@host`, or a token-only `https://TOKEN@host`
- HTTP Authorization headers (any case) in `curl`, `wget` and httpie (`http`/`https`): `curl -H "Authorization: ..."`, `wget --header='Authorization: ...'`
- API-key style headers: `X-API-Key: ...`, `X-Auth-Token: ...`
- Basic auth flags: `curl -u user:pass`
- `sshpass`, `docker login -p`, `openssl -passin/-passout`

Layer 2 — Dynamic secret values (session globals, refreshed each login):
On the first prompt, after `secrets.fish` has loaded, the literal values of
all exported variables whose names suggest credentials (TOKEN, PASSWORD,
SECRET, `API_KEY`, etc.) are collected, regex-escaped, and added as a
session-scoped overlay.  Because globals shadow universals in Fish, the
combined list is what sponge sees.  Every element of a list-valued variable
is collected.  Values of 8 characters or fewer, and values that are an
existing file or directory path, are skipped; a password that merely starts
with / or ~ is still collected.  Rotating a token takes effect on the next
login automatically.

Layer 3 — Per-command filter (`sponge_filter_secrets`):
Catches credentials in variables exported after login, such as tokens
sourced from a project .env file mid-session.

A match is actively deleted from history, not stored and redacted. Sponge
queues a matched command on `fish_postexec` and purges anything past
`sponge_delay` entries on the very next `fish_prompt`, immediately forcing
a `history save`. With this config's (upstream) defaults, that means a
matched command is gone from disk within about one prompt cycle — it is
not left sitting in persistent history for the rest of the session.

This timing depends on `sponge_purge_only_on_exit` staying `false`, which
is sponge's own default and is not overridden here. Turning it on defers
all purging to the `fish_exit` event instead of the next prompt — and
because `fish_exit` does not fire on a killed or crashed session, a
matched command purged only on exit can survive indefinitely if the shell
never exits cleanly. Leave this setting off.

To add your own persistent patterns:

    set -U -a sponge_regex_patterns 'your-regex-here'

To mark additional variable NAMES as credential-bearing (so Layer 2 scrubs
their values), add name tokens — via `config-settings` → Sponge, or directly:

    set -U -a __fish_sponge_extra_sensitive ACME_API VAULT_PW

Tokens are folded into the Layer 2 name match case-insensitively as substrings,
so `ACME_API` also covers `ACME_API_KEY`. (The match uses `--entire` to return the
full variable name, so partial-name tokens dereference the right value.)

The `config-settings` Sponge page also surfaces sponge's own tuning variables —
`sponge_delay`, `sponge_successful_exit_codes`, `sponge_purge_only_on_exit`, and
`sponge_allow_previously_successful` — so they can be changed without typing
variable names.

## Bundled Plugin Functionality

The remaining plugin functionality is bundled directly with this config rather
than managed through Fisher. The bundled versions include customizations for
Fish 4.x compatibility and improved behavior that differ from their upstream
releases. Installing them through Fisher would overwrite these customizations.

Bundled components and their upstream origins:

- [`catppuccin/fish`](https://github.com/catppuccin/fish) → `themes/` + `conf.d/theme.fish`
- [`PatrickF1/fzf.fish`](https://github.com/PatrickF1/fzf.fish) → `functions/_fzf_*.fish` + `conf.d/fzf.fish`
- [`franciscolourenco/done`](https://github.com/franciscolourenco/done) → `conf.d/done.fish`
- [`jorgebucaran/autopair.fish`](https://github.com/jorgebucaran/autopair.fish) → `functions/_autopair_*.fish` + `conf.d/autopair.fish`
- [`nickeb96/puffer-fish`](https://github.com/nickeb96/puffer-fish) → `functions/_puffer_fish_*.fish` + `conf.d/puffer.fish`

Do not run `fisher install` for these — it will overwrite the customized
versions. To update their behavior, edit the relevant bundled files directly.

## fish_plugins Manifest

The `fish_plugins` file at the config root:

- [`jorgebucaran/fisher`](https://github.com/jorgebucaran/fisher) (`@4.4.8`) — Plugin manager itself
- [`meaningful-ooo/sponge`](https://github.com/meaningful-ooo/sponge) (`@1.1.0`) — Remove failed commands from history

Every entry is pinned to a release tag (`owner/repo@tag`), so `fisher update`
installs exactly that tag rather than whatever the default branch holds. A
pinned plugin only changes when someone bumps the pin by hand (below).

To refresh all Fisher-managed plugins, run `fisher update` or
`fish-deps update` which calls it as its first step. This re-fetches the
pinned tags; it does not move to newer releases.

### How to bump a pin

1. Find the new release tag on the plugin's GitHub releases page, or with
   `git ls-remote --tags https://github.com/<owner>/<repo> | sort -V`. Use a
   release tag, not a branch name or `HEAD`.
2. Edit the entry in `fish_plugins` to `<owner>/<repo>@<new-tag>`.
3. For `jorgebucaran/fisher`, also change `_fisher_ref` in
   `conf.d/first_run.fish` to the same tag. The two must match; the test
   suite fails if they differ.
4. Review the upstream `diff` between the old and new tag before accepting it:
   these plugins run in every interactive shell.
5. Apply it with `fisher update` and open a fresh shell. Changing a pin makes
   Fisher treat the new `owner/repo@tag` as a different plugin, so it installs
   the new one and removes the old one.
6. Test: `fish tests/run-tests.fish` must exit 0. For sponge, also confirm
   that a failing command is dropped from history and that a command carrying
   a secret is not recorded.

---

# 10. INSTALLATION

This configuration requires **Fish 4.x or newer**; check with `fish --version`.
A distro-packaged Fish 3.x is too old. The Fish Version Requirement section of
the Troubleshooting chapter lists upgrade steps by distribution, and `fish-deps`
reports an outdated Fish.

This configuration is managed as a git repository. To deploy on a new machine:

    mv ~/.config/fish ~/.config/fish.bak   # back up any existing config
    git clone https://git.rootiest.dev/rootiest/fish-config.git ~/.config/fish

Then open a new Fish shell. Fisher installs automatically on first launch
and the Catppuccin Mocha theme is applied. All other plugin functionality is
bundled directly with this config and requires no additional installation.

On a machine you already use, tools keep the data they have. Cargo, rustup, Go,
Bun, `npm`, GnuPG and others are pointed at XDG directories only when they have
nothing in their default place yet, so an existing `~/.gnupg`, `~/.cargo` or
`~/.npmrc` stays in use. See Tool Homes in Section 1, Configuration Variables.

## Installing the Tools

The shell itself needs nothing more, but much of what makes it useful is a
set of external tools: `starship`, `fzf`, `zoxide`, `eza`, `bat`, `ripgrep`
and others. Every one degrades gracefully when absent, and `fish-deps`
installs them for you. From the first shell:

    fish-deps            # report what is installed and what is missing
    fish-deps install    # install what is missing, one prompt per tool

`fish-deps install` walks the Dependency Catalog
and, for each missing tool, asks `Install <tool>? [Y/n/q]`. Enter or `y`
installs it, `n` skips that tool, and `q` (or `Ctrl+C`, or `Ctrl+D`) stops the
whole run, so nothing further is offered. When a tool can be installed more
than one way, it lists the methods and lets you pick; Enter takes the first,
which is the preferred one. Nothing is installed without your answer, and
`sudo` asks for its own password where the system package manager needs it.

Beyond the individual installs it takes care of the things a fresh server
tends to lack, but only when a method you chose needs them:

- A C compiler (`build-essential`, `base-devel` or `gcc`), before any Rust
  tool is built with `cargo`.
- A default Rust toolchain, when `cargo` is only a rustup shim.
- `unzip`, before the `wakatime-cli` download.
- Go, before installing `ov` on a distro that does not package it.

Starship also gets this configuration's prompt config. Once `starship` is
installed, `fish-deps install` offers the bundled `data/starship.toml` for
`$STARSHIP_CONFIG`, or `~/.config/starship.toml` when that is unset, if no
config is there yet. It does the same on a machine where Starship came from
the package manager. An existing config is never touched. To replace one
with the default, run `fish-deps install starship-config`: it asks first,
then renames the current file to `starship.toml.bak-YYYYMMDD-HHMMSS` beside
it and writes the default.

Newly installed tools are put on the current shell's `PATH` right away, so
there is no restart between steps; fish itself is the exception, and needs a
new shell once it has been upgraded. The Optional and Terminal Emulator tiers
are skipped unless you add `--optional`, `--terminals` or `--all`.

To install particular tools, name them: `fish-deps install gh` offers only
`gh`, whatever its tier. In a script, add `--yes` to take every default
without a prompt; only `sudo` and other programs still ask their own
questions:

    fish -c 'fish-deps install --yes gt'

The details are under
Unattended installs.

TIP: `fish-deps sync` installs what is missing and then updates everything
installed. The full subcommand reference, including exit codes, is on the
`fish-deps` function page, and
Missing Dependencies covers what
to do when an install step fails.

## OS Compatibility

This is a **Linux-only** configuration. It is developed and tested on an
Arch Linux system; `fish-deps` also detects `apt`, `dnf`, `zypper`, and
`yum` for broader distro support, but coverage outside Arch is thinner.

IMPORTANT: A number of functions call Linux-specific subsystems directly, with
no fallback:
- `systemd-inhibit` (`wake-lock`)
- `zramctl` / `swapon` (`swapstat`)
- `sbctl` and UEFI Secure Boot state (`sbver`)
- GNU coreutils flags such as `stat -c` and `numfmt` (`sudo-toggle`,
  `dng2avif`), which differ or don't exist under a BSD userland

Clipboard access (`y`, `p`, `hist`) is the exception: it falls back
through `wl-copy`/`wl-paste` (Wayland), `xclip` (X11), and `win32yank.exe`
(WSL2), so it works on all three. There is still no `pbcopy`/`pbpaste`
fallback for macOS.

**macOS** is not supported. `_fish_deps_detect_pm` does check for `brew`, but
that alone does not make the functions above work — they have no macOS
equivalent path today.

**Windows** is not supported. Fish itself has no native Windows build;
upstream's own "Windows" install docs are Cygwin/WSL workarounds, not a real
port. This config is not tested under WSL either. WSL2 runs a real Linux
kernel and can run `systemd`, so basic shell use may work; `zramctl`,
`sbctl`, and Secure Boot state are still meaningless inside a VM, but
clipboard integration works via `win32yank.exe` (see above) once it's
installed on the Windows side and reachable through WSL interop.

**Assumed present on any Linux system this runs on:** `git`, `gpg`, `tar`,
and GNU coreutils (for `stat`, `date`, `numfmt`). These are not tracked by
`fish-deps` — see the Dependency Catalog — because
they are base-system utilities, not opt-in software with an install journey
to manage. A system missing any of them is missing basic Linux tooling, not
a `fish-deps` gap.

## Return Sentinel

`config.fish` ends with a return sentinel guard. Any lines appended after it by
a tool's setup command (`starship init fish | source`, `zoxide init fish | source`,
etc.) will have no effect. All integrations are managed via `conf.d/` files.

If a new tool's shell integration appears to do nothing, check whether its
setup command appended an init line below the sentinel and create a dedicated
`conf.d/<tool>.fish` instead.

## Updating

Pull the latest changes from the upstream repository without needing a
configured git remote:

- `config-update` — Fetch and apply the latest commits from upstream
- `config-update --dry-run` — Preview available changes without applying them
- `config-update --force` — Stash local changes, pull, then restore the stash

The update applies to the `main` branch only. Untracked files do not get in
its way. If it cannot be merged with commits of your own, the merge is undone
and any stashed edits are put back; if only the stashed edits conflict with it,
the update stays applied and the edits stay in the stash. Either way a message
says what happened, and older stashes are never touched.

All git output is suppressed. Run `exec fish` after a successful update to reload.

---

# 11. PERSONALIZATION

Sensitive credentials and machine-specific settings are kept out of version
control in a private directory. The path defaults to
`~/.config/.user-dots/fish/` but can be overridden:

    set -U __fish_user_dots_path /path/to/your/dots/fish

Or use the interactive TUI — run `config-settings` and navigate to the
"Dots Path" row (last row). Press Enter to type a new path, or ← / h to
reset to the default.

`config.fish` sources `local.fish` from that directory on every interactive
session. `local.fish` is responsible for sourcing its own `secrets.fish`:

    $__fish_user_dots_path/
    ├── secrets.fish   API keys, tokens, passwords, personal identifiers
    └── local.fish     Machine-specific paths, env vars, and sourcing secrets

`fish_variables` (auto-managed by fish) is excluded from this repo via
.gitignore. Do not commit it.

## secrets.fish

Store anything you would not commit to a public repo: API keys, auth tokens,
passwords, and personal identifiers.

    # secrets.fish
    set -gx MY_NAME "Your Name"
    set -gx MY_EMAIL "you@example.com"
    set -gx GPG_RECIPIENT "you@example.com"
    set -gx GITHUB_TOKEN ghp_yourTokenHere
    set -gx OPENAI_API_KEY sk-proj-yourKeyHere
    set -gx GITEA_TOKEN yourGiteaTokenHere
    set -gx GITEA_CHOSEN_LOGIN your.gitea.instance
    set -gx KOPIA_PASSWORD yourKopiaPassword

## local.fish

Store paths and variables specific to one machine — things that would be
wrong on any other system.

    # CDPATH — directories searched by cd (-u: never exported to scripts)
    set -gu CDPATH . /home/youruser/projects /home/youruser

    # Path to your shared .gitignore boilerplate
    set -gx GITIGNORE_BOILERPLATE ~/.config/git/gitignore_boilerplate

    # SSH shortcuts
    abbr -a sshr 'ssh you@your-server.local'
    abbr -a sshw 'ssh you@work-server.example.com'

    # Docker context shortcuts
    abbr -a dcr 'docker context use my-remote-server'
    abbr -a dcw 'docker context use work-server'

`local.fish` is sourced at the end of `config.fish` with an existence check so
the public config works cleanly on any machine without the private repo.
`local.fish` in turn sources `secrets.fish` when it exists.

## Prompt host icon

The Starship prompt opens with an icon for the machine it runs on. By
default that is the distro's icon (Arch, Debian, Ubuntu, Fedora and others,
from `/etc/os-release`), or a generic Linux icon. To give a host its own
icon, add it to `host-icons.tsv`, one host per line, the hostname then the
icon, separated by tabs or spaces:

    # host-icons.tsv
    # hostname    icon
    myserver      
    laptop        󰌢

The table is read from `$__fish_user_dots_path/host-icons.tsv`, then from
`~/.config/fish/host-icons.tsv`, which is git-ignored for machines that do
not carry the private directory. Hostnames compare case-insensitively, and
a full domain name also matches its short name. A host with no entry keeps
its distro icon.

To set one machine's icon without the table, set `__fish_host_icon` there,
universally or in that machine's own file. It wins over the table and takes
effect on the next prompt:

    set -U __fish_host_icon 

The icon reaches Starship as `$STARSHIP_HOST_ICON`, so a Starship config
older than this feature keeps its own icon. To switch to the bundled one,
run `fish-deps install starship-config`: it keeps a backup of the old file
(see Section 10, Installation).

## functions/

Functions in `$__fish_user_dots_path/functions/` autoload in every shell
and take precedence over this config's functions of the same name. The
directory is put first on `$fish_function_path` at startup if it exists;
this is not behind any component guard, because the directory only exists
if you created it.

`fish-template` writes the functions it generates there. See
`fish-template help`.

## completions/

Completions in `$__fish_user_dots_path/completions/` autoload the same way
as those in `~/.config/fish/completions/`: fish loads `<command>.fish` the
first time you press Tab on that command. Use it for completions that only
make sense on one machine, such as ones generated by a locally installed
tool:

    mkdir -p (__fish_user_dots_dir)/completions
    register-python-argcomplete --shell fish pipx >(__fish_user_dots_dir)/completions/pipx.fish

The directory is put first on `$fish_complete_path` at startup if it
exists, so start a new shell after creating it. Like `functions/`, it is
not behind any component guard. When `__fish_user_dots_path` is unset, the
default `~/.config/.user-dots/fish/completions/` is used.

fish loads only the first `<command>.fish` it finds, so a file here
replaces this config's or the system's completion for that command rather
than adding to it. To extend an existing completion instead, load the
original at the top of your file with
`__fish_source_upstream_completion <command> (status filename)`, or put the
extra `complete` lines in `local.fish`.

---

# 12. FUNCTION TEMPLATES

`fish-template` builds your own fish functions from templates, without
writing any code. You answer a few questions and it writes a finished,
documented function with its own `--help`, saved where fish finds it in
every new shell.

## What it is

A function made by `fish-template` has two parts you choose:

- A **target**: what runs. One command, the first installed of several
  commands, a list of steps, a set of subcommands, a long command line
  with slots for your arguments, a different command line on each host
  or operating system, or a jump to a directory.
- Any number of **modifiers**: how it runs. Extra arguments, environment
  changes, a confirmation question, a fixed directory, retries, a time
  limit, a log file, a desktop notification.

Your answers are kept inside the function as its **recipe**, so you can
change them later, rebuild the function when the templates improve, or
copy the recipe to another machine.

## Quick start

Run the guided wizard and answer its questions:

    fish-template new

Or give everything on the command line and skip the questions:

    fish-template new rg --target command --set command_cmd=rg --with args --set args_prepend=--smart-case --yes

Start from a ready-made recipe (a preset). The wizard offers the
preset's answers as defaults; afterwards, `rmr --help` describes the new
function:

    fish-template new rmr --preset safe-rm

See what is available, and what a template asks for:

    fish-template list
    fish-template info retry

## The wizard step by step

`fish-template new` asks only for what you have not already given with
`--target`, `--with`, `--set` or `--from`:

1. Function name: letters, digits and _ . + - (not as the first
   character). Fish keywords such as set or end are refused.
2. Target: picked from a menu when `fzf` is installed, otherwise typed.
3. Modifiers: a space-separated list. Type ? to list the modifiers that
   work with your target, or - for none.
4. Each setting of the target and the modifiers, in turn. The value in
   square brackets is the default: press Enter to keep it, or type - to
   clear it. Settings that take several lines (sequence steps,
   subcommands) are entered one per line, ending with a blank line.
5. Preview the function? Shows the generated code.
6. Write it? Answer n and nothing is written.

With `--yes` nothing is asked: every setting you did not give takes its
default, and a required setting with no value is an error. `--dry-run`
prints the function instead of writing it.

On the command line, a list setting takes space-separated words in one
`--set` (quote the whole thing), and a line setting takes one entry per
`--set`, repeated:

    fish-template new edit-config --target command --set 'command_cmd=nvim -p' --with in-dir --set indir_dir=~/.config/fish --yes

## How stacking works

Modifiers always run in a fixed order, whatever order you list them in.
Every generated function is built from these phases:

    Phase    What runs                       Used by
    ───────  ──────────────────────────────  ─────────────────────────────
    guard    The target, then the modifiers  confirm, fallback's search,
                                             snippet's slots, per-host and
                                             per-os matching
    seed     The target                      command, jump
    prepare  The modifiers, in ORDER         in-dir, args, env, timeout,
                                             retry, log
    run      The target, in the retry loop   every target; its output also
                                             goes to the log file with log
    finally  The modifiers, in ORDER         in-dir, notify

ORDER is the fixed position each modifier has: in-dir first, then args,
env, confirm, timeout, retry, log and notify.

So confirm asks before the command or any other modifier does anything,
in-dir changes directory before the command starts and returns you to
where you were afterwards, and notify reports the final result once.

Together, retry, log and notify do what you would hope: each attempt's
output is shown and saved to the log file (with `log_mode` overwrite, the
file is replaced on the first attempt and the later attempts add to it),
the next attempt waits `retry_delay` seconds, and one notification at the
end says whether the last attempt succeeded.

Functions can also call each other. A sequence step or a dispatcher
subcommand can be any command, including a function you made earlier
with `fish-template`.

## Targets

The catalog in this section and the next two is generated from the
templates/ directory, so it always matches what `fish-template list` and
`fish-template info` show. Defaults are shown exactly as the template
writes them; — means empty.

A function has exactly one target.

### command

Run one command, passing your arguments through.

    Setting      Type  Required  Default  Description
    ───────────  ────  ────────  ───────  ──────────────────────────────────────
    command_cmd  list  yes       —        Command to run, with any fixed
                                          arguments.

### dispatcher

One command with subcommands, each running its own command line.

    Setting                 Type   Required  Default  Description
    ──────────────────────  ─────  ────────  ───────  ──────────────────────────
    dispatcher_subcommands  lines  yes       —        Subcommands, one per line,
                                                      as name=command line; your
                                                      extra arguments are added
                                                      to the end.
    dispatcher_default      text   no        —        Subcommand to run when
                                                      none is given; empty shows
                                                      the help.

### fallback

Run the first of several commands that is installed.

    Setting              Type  Required  Default  Description
    ───────────────────  ────  ────────  ───────  ──────────────────────────────
    fallback_candidates  list  yes       —        Commands to try, in order of
                                                  preference.

### jump

Go to a directory and stay there, optionally running a command line.

    Setting   Type  Required  Default  Description
    ────────  ────  ────────  ───────  ─────────────────────────────────────────
    jump_dir  path  yes       —        Directory to go to.
    jump_cmd  text  no        —        Command line to run there, if any; your
                                       arguments are added to the end.

### per-host

Run a different command line on each machine, by hostname.

    Setting           Type   Required  Default  Description
    ────────────────  ─────  ────────  ───────  ────────────────────────────────
    perhost_commands  lines  yes       —        Command lines, one per line, as
                                                hostname=command line; a|b
                                                matches either host, * and ? are
                                                wildcards, and your arguments
                                                are added to the end.
    perhost_default   text   no        —        Command line to run on any other
                                                machine; empty means fail there.

### per-os

Run a different command line on each operating system or distribution.

    Setting         Type   Required  Default  Description
    ──────────────  ─────  ────────  ───────  ──────────────────────────────────
    peros_commands  lines  yes       —        Command lines, one per line, as
                                              system=command line: linux,
                                              darwin, freebsd, or a distribution
                                              such as arch or debian; a|b
                                              matches either, and your arguments
                                              are added to the end.
    peros_default   text   no        —        Command line to run on any other
                                              system; empty means fail there.

### sequence

Run several command lines, one after another.

    Setting           Type                    Required  Default  Description
    ────────────────  ──────────────────────  ────────  ───────  ────────────────────────
    sequence_steps    lines                   yes       —        Command lines to run, in
                                                                 order; each can be any
                                                                 command, including your
                                                                 own functions.
    sequence_on_fail  one of: stop, continue  no        stop     What to do when a step
                                                                 fails.

### snippet

Fill your arguments into numbered slots in a long command line.

    Setting      Type  Required  Default  Description
    ───────────  ────  ────────  ───────  ──────────────────────────────────────
    snippet_cmd  list  yes       —        Command to run, one program and its
                                          arguments; write {1}, {2}... for your
                                          arguments and {@} for the rest.

## Modifiers

Stack any number of modifiers on a target, each at most once. The
Works with line names the targets a modifier accepts.

### args

Always add arguments before and/or after yours.

Works with: command, fallback.

    Setting       Type  Required  Default  Description
    ────────────  ────  ────────  ───────  ─────────────────────────────────────
    args_prepend  list  no        —        Arguments placed before yours.
    args_append   list  no        —        Arguments placed after yours.

### confirm

Ask before running, optionally only for matching arguments.

Works with: command, fallback, sequence, dispatcher, snippet, per-host, per-os, jump.

    Setting          Type  Required  Default          Description
    ───────────────  ────  ────────  ───────────────  ──────────────────────────
    confirm_prompt   text  no        'Are you sure?'  Question to ask before
                                                      running.
    confirm_only_if  text  no        —                Only ask when your
                                                      arguments match this
                                                      regular expression; empty
                                                      means always ask.

### env

Set or remove environment variables for this command only.

Works with: command, fallback, sequence, dispatcher, snippet, per-host, per-os, jump.

    Setting    Type   Required  Default  Description
    ─────────  ─────  ────────  ───────  ───────────────────────────────────────
    env_set    lines  no        —        Variables to set, one per line as
                                         NAME=value.
    env_unset  list   no        —        Variables to remove (command, fallback
                                         and snippet targets only).

### in-dir

Run inside a fixed directory, then return to where you were.

Works with: command, fallback, sequence, dispatcher, snippet, per-host, per-os.

    Setting    Type  Required  Default  Description
    ─────────  ────  ────────  ───────  ────────────────────────────────────────
    indir_dir  path  yes       —        Directory to run in.

### log

Save the output to a log file as well as showing it.

Works with: command, fallback, sequence, dispatcher, snippet, per-host, per-os, jump.

    Setting   Type                       Required  Default  Description
    ────────  ─────────────────────────  ────────  ───────  ────────────────────────
    log_file  path                       yes       —        File to save the output
                                                            in.
    log_mode  one of: append, overwrite  no        append   Add each run to the
                                                            file, or replace it.

### notify

Send a desktop notification when it finishes.

Works with: command, fallback, sequence, dispatcher, snippet, per-host, per-os, jump.

    Setting       Type                           Required  Default  Description
    ────────────  ─────────────────────────────  ────────  ───────  ────────────────────────
    notify_on     one of: always, fail, success  no        always   When to notify.
    notify_title  text                           no        —        Notification title;
                                                                    empty uses the function
                                                                    name.

### retry

Try again when the command fails.

Works with: command, fallback, sequence, dispatcher, snippet, per-host, per-os, jump.

    Setting         Type  Required  Default  Description
    ──────────────  ────  ────────  ───────  ───────────────────────────────────
    retry_attempts  int   yes       3        How many times to try in total.
    retry_delay     int   no        2        Seconds to wait between attempts.

### timeout

Stop the command if it runs too long (external commands only).

Works with: command, fallback, snippet.

    Setting          Type  Required  Default  Description
    ───────────────  ────  ────────  ───────  ──────────────────────────────────
    timeout_seconds  int   yes       60       Time limit in seconds.

## Presets

A preset is a ready-made recipe. Its values are offered as the defaults,
so the wizard still asks and you can change any of them.

### allow-telemetry

Run one command without `DO_NOT_TRACK` and `DISABLE_TELEMETRY`.

    fish-template new NAME --preset allow-telemetry

The recipe it starts from:

    set -l __ft_use command env
    set -l command_cmd claude
    set -l env_unset DO_NOT_TRACK DISABLE_TELEMETRY

### safe-rm

rm that asks first when you delete recursively.

    fish-template new NAME --preset safe-rm

The recipe it starts from:

    set -l __ft_use command confirm
    set -l command_cmd rm
    set -l confirm_prompt 'Delete recursively?'
    set -l confirm_only_if '(^| )(-[a-zA-Z]*[rR]|--recursive)'

### update-all

Update everything in one go, with a log and a notification.

    fish-template new NAME --preset update-all

The recipe it starts from:

    set -l __ft_use sequence log notify
    set -l sequence_steps 'type -q fisher; and fisher update' 'if type -q flatpak; flatpak update -y; end' 'if type -q tldr; tldr --update; end'
    set -l sequence_on_fail continue
    set -l log_file ~/.local/state/fish-template/update-all.log
    set -l log_mode overwrite
    set -l notify_on always

## Worked examples

Each command here was checked with `--dry-run`. Leave out `--yes` to be
asked about anything you want to change.

A deploy script that runs in its project directory, tries up to three
times and tells you when it is done:

    fish-template new deploy --target command --set command_cmd=./deploy.sh --with in-dir,retry,notify --set indir_dir=~/projects/site --set retry_attempts=3 --yes

A safe wrapper that asks before doing something destructive:

    fish-template new git-wipe --target command --set 'command_cmd=git clean -fdx' --with confirm --set 'confirm_prompt=Delete every untracked file?' --yes

Update everything at once, from the update-all preset, or your own list
of steps (here calling the function made by the first line):

    fish-template new update-all --preset update-all --yes
    fish-template new morning --target sequence --set sequence_steps=update-all --set 'sequence_steps=git -C ~/notes pull' --set sequence_on_fail=continue --yes

One command for a project, with subcommands, run in the project
directory, used as proj build, proj test or proj serve:

    fish-template new proj --target dispatcher --set 'dispatcher_subcommands=build=make build' --set 'dispatcher_subcommands=test=make test' --set 'dispatcher_subcommands=serve=python3 -m http.server' --with in-dir --set indir_dir=~/code/proj --yes

proj help, or proj on its own when no default subcommand is set,
lists the subcommands; an unknown
subcommand exits with status 2. Any extra words after the subcommand
are added to the end of its command line.

A short name for a long command line, used as ytmp3 URL. Write `{1}`,
`{2}` and so on where your arguments go, and `{@}` for any arguments after
those:

    fish-template new ytmp3 --target snippet --set 'snippet_cmd=yt-dlp -x --audio-format mp3 {1}' --yes

Calling it with fewer arguments than its highest slot, or with extra
arguments when there is no `{@}`, prints its usage and exits with status
2. Each argument fills its slot as one word, exactly as given: spaces,
quotes, $ and (...) in it are never read as fish code, so an argument
cannot run anything. A snippet runs one program with its arguments, so
it has no pipes or redirections; use sequence for those.

One function that does the right thing on every machine sharing your
user-dots, with a command line per hostname and a default for the
rest. A key can list several hosts as a|b and use * and ? wildcards;
the first matching line wins:

    fish-template new backup --target per-host --set 'perhost_commands=laptop|tablet=restic backup ~/docs' --set 'perhost_commands=nas-*=restic backup /srv' --set 'perhost_default=echo no backup here' --yes

per-os does the same by operating system. A key is a kernel name
(linux, darwin, freebsd) or a Linux distribution's ID from
`/etc/os-release` (arch, debian, fedora), and a distribution also matches
the ones it is like, so ubuntu matches debian. Put distributions before
linux, since the first match wins:

    fish-template new upgrade-os --target per-os --set 'peros_commands=arch=paru -Syu' --set 'peros_commands=debian=sudo apt upgrade' --set 'peros_commands=darwin=brew upgrade' --yes

With neither a match nor a default, per-host and per-os exit with
status 1, since the same function may work on another machine.

Go to a project and stay there, showing its status. Unlike in-dir, jump
does not take you back afterwards; cd - returns you to where you were:

    fish-template new proj-go --target jump --set jump_dir=~/code/proj --set 'jump_cmd=git status -sb' --yes

## Recipes

Change a function by answering the questions again, with its current
answers as the defaults:

    fish-template edit deploy

Rebuild functions from their recipes, for example after updating this
config brings improved templates:

    fish-template regen deploy
    fish-template regen --all

List the functions you made, and print one's recipe:

    fish-template ls
    fish-template show deploy

To move a function to another machine, save the output of `show` to a
file, copy it over, and build from it there. Values from `--from` count as
given, so the wizard does not ask for them again:

    fish-template show deploy > deploy.recipe
    fish-template new deploy --from deploy.recipe --yes

A recipe file is only read, never run: `fish-template` splits its
`set -l` lines into plain words, so nothing in them is expanded or
executed.

## Where functions live

Generated functions are written to the functions/ directory inside your
private user-dots directory, `$__fish_user_dots_path` (by default
`~/.config/.user-dots/fish`), one file per function. With `--output DIR`
they are written to DIR instead.

`conf.d/user-dots-functions.fish` puts that directory first on
`$fish_function_path` at startup, so the functions autoload in every
shell. It is deliberately not an opinionated component: it does nothing
until the directory exists, and switching it off would silently unload
your own functions.

Because it comes first, a function you make overrides one of the same
name from this config. `fish-template` warns you when that happens, and
when a name shadows a fish builtin or a command. To undo an override,
delete your file.

## Safety guarantees

- **No surprise overwrites.** `fish-template new` refuses to replace an existing file
  unless you add `--force`.
- **Only its own files.** edit and regen only touch a file that contains
  both recipe marker lines, each on a line of its own. Anything else is
  reported as not a function made by `fish-template` and left alone.
- **Recipes are never executed.** Recipes, presets and `--from` files are
  read as plain words.
- **Checked before installing.** The generated code must define the
  function you named, pass `fish -n` and `fish_indent --check`, and load
  in fish; if any check fails, nothing is installed (or the new file is
  removed again).
- **Atomic writes.** The file is written to a temporary file next to its
  destination and moved into place, so a half-written function never
  appears.
- **Reserved names are rejected.** Fish keywords and builtins that cannot
  be functions (set, end, test, ...) are refused.
- **Shadowing is reported.** You are warned when a name hides a builtin,
  a function or a command.
- **confirm fails closed.** A `confirm_only_if` pattern is checked when the
  function is generated, and an invalid one is refused. If a pattern ever
  cannot be evaluated, the function asks anyway.

## Troubleshooting

**'set' is a reserved word in fish.** The name is a fish keyword or
builtin that cannot be redefined. Choose another name.

**NAME is not a function made by `fish-template`.** edit, regen and show
only work on files `fish-template` wrote. The file was written by hand, or
its recipe marker lines were edited away.

**timeout cannot be used with a sequence target**, or **`env_unset` needs
a command or fallback target.** The timeout modifier and `env_unset` run
your command through the external timeout and env programs, which can
only start other programs. Use them with a command or fallback target
that runs a program, not a fish function. If timeout is not installed,
the function warns and runs without a time limit.

**`confirm_only_if`: not a valid regular expression.** The pattern is a
PCRE2 regular expression, matched against your arguments joined by
spaces. Fix the pattern, or leave it empty to always ask.

**A function named after its command.** When a command target has the
same name as the program it wraps (a function ls that runs `ls -l`), the
function runs the program by its full path, so it never calls itself.
It also leaves `--help` to the program.

## Writing your own template

Templates are plain fish files under templates/targets/,
templates/modifiers/ and templates/presets/: a few metadata lines, the
settings with a comment above each, and the code fragments for each
phase. See Adding a template in `CONTRIBUTING.md` for the format; the
catalog above picks up a new template automatically.

# 13. TROUBLESHOOTING

This section covers common issues, their solutions, and how to safely revert changes or uninstall the configuration entirely.

## Uninstalling and Reverting to Backup

The installation step backs up any existing config to `~/.config/fish.bak`.
To revert:

    rm -rf ~/.config/fish
    mv ~/.config/fish.bak ~/.config/fish

If no backup exists, remove the directory and let Fish regenerate a default
config on next launch:

    rm -rf ~/.config/fish
    fish -c 'fish_config theme choose default 2>/dev/null; or fish_config theme choose "fish default"'

fish 4.3 renamed its default theme from `fish default` to `default`; the
command tries the new name first and falls back to the old one.

Clean up files generated outside the config directory:

    rm -f ~/.local/bin/paru ~/.local/bin/yay        # AUR log wrappers
    rm -f ~/.local/share/man/man1/fish-config.1     # man page symlink
    rm -f ~/.config/fish/.logging_disabled           # C5 sentinel

Erase universal variables set by this config:

    for v in (set -Un | string match '__fish_config*')
        set -Ue $v
    end
    for v in __done_min_cmd_duration __done_notification_urgency_level
        set -Ue $v
    end
    for v in (set -Un | string match 'sponge_*')
        set -Ue $v
    end

The `~/.terminal_history/` log directory contains your session logs. Remove
it only if you do not want to keep them.

## Fish Version Requirement

This config requires Fish 4.x or newer. Check your version:

    fish --version

Run `fish-deps` to see a status report — an outdated Fish shows ⚠ with an
upgrade message.

On an older Fish, an interactive shell prints a one-time warning on stderr at
startup naming the version it found and pointing back to this section. It is
a warning only: the rest of the config still loads, and the features that
need Fish 4.x may fail with confusing errors until you upgrade.

Upgrading Fish by distribution:

    # Arch / AUR
    pacman -S fish          # or paru -S fish

    # Ubuntu / Debian (PPA)
    sudo apt-add-repository ppa:fish-shell/release-4
    sudo apt update && sudo apt install fish

    # Fedora
    sudo dnf install fish

    # macOS
    brew install fish

For other systems or building from source, see https://fishshell.com.

## Enable or Disable Session Logging

Session logging is opt-in: it is off until you turn it on. To enable all
logging and capture (scrollback, `tmux`/`zellij` pane logs, AUR helper wrappers,
Kitty watcher):

    set -U __fish_config_op_logging on

Or toggle it interactively: run `config-settings` and flip the Logging row.

Disable it again — either an explicit falsy value or erasing the variable
returns you to the default off state:

    set -U __fish_config_op_logging off
    set -Ue __fish_config_op_logging

This takes effect immediately in all running shells — no restart needed. The
sentinel file, wrapper removal, and pipe-pane teardown happen automatically.

See C5 — Logging and Capture for the full component breakdown.

## Change or Disable the Greeting

This config suppresses the distro greeting (e.g. CachyOS `fastfetch`) by
default. To let the distro greeting through:

    set -U __fish_config_op_greeting off

To set a custom greeting, define `fish_greeting` in your `local.fish`:

    # in $__fish_user_dots_path/local.fish
    function fish_greeting
        echo "Hello, world!"
    end

The first-run welcome banner runs exactly once. To re-trigger it (e.g. for
testing):

    set -Ue __fish_config_first_run_complete

If the Fisher/plugin bootstrap failed (offline first run), it is retried
automatically on a later start, at most once a day; see
Fisher Plugins. To retry on the next start instead of
waiting, run:

    set -U __fish_config_bootstrap_pending 0

See C6 — Greeting and First-Run UI for details.

## Secrets and Machine-Local Configuration

Machine-specific config goes in `$__fish_user_dots_path/local.fish` (defaults
to `~/.config/.user-dots/fish/local.fish`). Secrets go in `secrets.fish` in
the same directory.

If `local.fish` is not loading, verify the path. `__fish_user_dots_dir` prints
the resolved directory, including the default when the variable is unset:

    __fish_user_dots_dir
    test -f (__fish_user_dots_dir)/local.fish; and echo exists; or echo missing

Change the path via variable or TUI:

    set -U __fish_user_dots_path /new/path/to/dots/fish

Or run `config-settings`, navigate to the Paths page, and edit "Dots path".

The `user-dots` convenience symlink in the config directory tracks this path.
Disable it with:

    set -U __fish_user_dots_symlink false

See Personalization for the full `local.fish` / `secrets.fish`
layout.

## Tool Init Does Nothing (Return Sentinel)

Symptom: you ran a tool's setup command (e.g.
`starship init fish >> ~/.config/fish/config.fish`) and nothing changed.

Cause: `config.fish` ends with a `return` guard. Any lines appended after it
are never executed.

Fix: create a dedicated `conf.d/` file instead of appending to `config.fish`:

    # ~/.config/fish/conf.d/mytool.fish
    mytool init fish | source

All existing integrations (`starship`, `zoxide`, `direnv`) already have `conf.d/`
files. See Return Sentinel for background.

## Slow Startup, or a Tool Init That Looks Stale

Startup work is kept small on purpose, and the generated init scripts of
`fzf` (`fzf --fish`) and `direnv` (`direnv hook fish`) are cached rather than
regenerated by forking the tool in every new shell. The cache lives in
`$XDG_CACHE_HOME/fish-config/init/` (default `~/.cache/fish-config/init/`) and
is keyed on the tool binary's resolved path and modification time, the command
line and the fish version, so installing, upgrading or rebuilding the tool
regenerates the entry on the next start. Anything unexpected (unreadable or
truncated entry, failing tool, unwritable directory) falls back to running the
tool live, exactly as before.

If key bindings or the `direnv` hook ever look out of date, drop the cache; it
is rebuilt on the next start:

    __fish_init_cache --clear

To turn the cache off for good:

    set -U __fish_config_init_cache off

To see where startup time goes:

    fish --profile-startup=/tmp/startup.txt -i -c exit
    sort -rn /tmp/startup.txt | head -20

The repository's own test run also times a start of the config and prints a
warning if it is over budget; see Section 15, Testing.

## Missing Dependencies

Run `fish-deps` (defaults to `fish-deps status`) to see what is installed
and what is missing. Common symptoms and their missing tools:

    Symptom                                  Missing tool
    ─────────────────────────────────────────────────────
    ls output has no icons or colors         eza (or lsd)
    cd does not remember directories         zoxide
    cat shows no syntax highlighting         bat
    fzf keybindings do nothing               fzf
    Starship prompt not appearing            starship

Install missing dependencies interactively:

    fish-deps install

Each prompt reads `[Y/n/q]`: `q`, `Ctrl+C` or `Ctrl+D` stops the whole run rather
than just the current step. If an install fails, the cause is usually one of:

    Message                                     Cause and fix
    ───────────────────────────────────────────────────────────────────────
    linker cc not found                         No C compiler. fish-deps offers
                                                build-essential / base-devel /
                                                gcc; install it and re-run.
    rustup could not choose a version of cargo  rustup has no default toolchain.
                                                Run: rustup default stable
    Unable to locate package ov                 Not packaged for apt. fish-deps
                                                offers Go and go install instead.
    unzip is required                           Install unzip and re-run.
    cannot find lms in the crate root           An unlocked cargo install picked
                                                newer dependencies. fish-deps
                                                passes --locked; for a manual
                                                install, do the same.

Or install everything missing and update what is installed:

    fish-deps sync

See Dependency Catalog for the full list grouped by tier
(required, integrations, recommended).

## Vi Mode Keybindings

This config enables Vi mode by default (via C3 overrides), replacing the
standard Emacs-style bindings. If Vi mode interferes with your workflow,
override it in `local.fish` (See Personalization):

    # $__fish_user_dots_path/local.fish
    fish_default_key_bindings

This restores Emacs-style bindings without disabling the rest of C3
(bang-bang, autopair, `starship` prompt, pager settings, etc.).

To disable the entire C3 category (Vi mode and all other key/environment
overrides):

    set -U __fish_config_op_overrides off

See C3 — Key and Environment Overrides for the full list of
what C3 controls.

## What's with the C1-C6 stuff?

This configuration groups its opinionated behaviors into six categories (C1–C6), allowing you to selectively disable features that conflict with your workflow. The **C**ategory numbers are used as shorthand when referencing these. Disabling all of them leaves you with a "Minimal Mode" shell that only manages basic features like `XDG` variables, and your `local.fish` overrides.

    Category   Description
    ──────────────────────────────────────────────────────────────────────────
    C1         Command Shadows — Wraps destructive commands (rm, cp) to be safe by default
    C2         Startup Side-Effects — Bootstraps Fisher, generates wrappers, auto-activates venvs
    C3         Overrides — Overrides cd, sets Vi mode, binds <CR> to smart_enter
    C4         Integrations — Kitty/Wezterm integrations, starship hooks, fzf theme
    C5         Logging and Capture — Session logs, command duration
    C6         Greeting & First-Run UI — Custom startup banner

Disable all opinionated features at once (Minimal Mode):

    set -U __fish_config_opinionated 0

Disable a single category:

    set -U __fish_config_op_aliases off         # C1
    set -U __fish_config_op_autoexec off        # C2
    set -U __fish_config_op_overrides off       # C3
    set -U __fish_config_op_integrations off    # C4
    set -U __fish_config_op_logging off         # C5 (already off by default)
    set -U __fish_config_op_greeting off        # C6

Keep one category active under a master disable:

    set -U __fish_config_opinionated 0
    set -U __fish_config_op_aliases 1           # only C1 stays on

Re-enable everything:

    set -Ue __fish_config_opinionated

Each category can also have several sub-categories (e.g.
`__fish_config_op_aliases_filesystem`) that can be checked, disabled, or
reset the same way — `set -U __fish_config_op_<category>_<subcategory> off`
and `set -Ue __fish_config_op_<category>_<subcategory>` work identically to
the category-level recipes above, just one level more granular. See
Components Reference for the full list.

For an interactive alternative to setting these variables by hand, run `config-settings`.

---

# 14. VIEWING THIS MANUAL

There are four ways to read this manual.

## The project wiki

    help config --html

Opens https://fish.rootiest.fyi/ in the default browser — the
Starlight-powered site built from `docs/manual/**` on every push to `main`.
It has a section sidebar and full-text search. Deep links to a specific
section aren't supported from the command line; once the site opens, use
its search box to jump straight to what you need.

## As a man page

    help config --man
    help config pkg --man

Opens the compiled `docs/fish-config.1` directly via man `-l`, bypassing
the pager fallback chain. If a section keyword is given, the pager opens
at the nearest matching heading. The symlink is created once on first
run (like an install step) and MANPATH is set each session, enabling
the standard invocation:

    man fish-config

NOTE: fish-config (hyphen) is this config's man page. `fish_config`
(underscore) is fish's built-in browser-based configuration tool —
a completely separate command. Do not mix them up.

## In the terminal

    help config
    help config keybindings

Without a pager available beyond the basics, `help config [SECTION]` opens
the Markdown manual in the best available viewer, falling back through:

    1. ov + bat   section navigation + syntax highlighting (best)
    2. ov alone   section navigation, raw Markdown
    3. bat alone  syntax highlighting, use / to search
    4. man -l     pre-compiled man page (if available)
    5. less       plain text with line-jump
    6. cat        plain output

With ov, the Markdown renders with syntax highlighting and section-based
navigation:

    Space       next section
    ^           previous section
    Alt+u       toggle section list sidebar
    /           search forward
    n / N       next / previous search match
    g           go to line number
    j           interactive jump target (line, %, or 'section')
    q           quit

If SECTION is given, the pager opens at the first heading that matches the
keyword (case-insensitive; checks `docs/fish-config.index` aliases first,
then falls back to a normalized heading scan):

    help config keybindings
    help config abbreviations
    help config pkg
    help config logs
    help config fish-deps

## Reading the source directly

`docs/manual/**` is the single source of truth this manual, the man page,
and the website are all generated from. Numbered files and directories
correspond to the numbered sections in this manual — browse them in any
editor, or from a shell:

    cd ~/.config/fish/docs/manual
    grep -rn "keybindings" .

Section 5 is the exception. Function entries are generated from the
man-page-style comment header above each function in `functions/*.fish`,
so the documentation for a command lives beside the code that implements
it and cannot drift from it. To read the source for a single function, or
to correct its documentation, open the function itself:

    functions/git-clean.fish

The files under `docs/manual/05-functions/` carry only the category
titles, ordering, and search keywords.

# 15. TESTING

    fish tests/run-tests.fish

Runs before every push (and gates the [documentation build](https://git.rootiest.dev/rootiest/fish-config/src/branch/main/.github/workflows/ci.yml) in CI, so a broken config can't get published). First it lints: every `.fish` file git does not ignore must pass a syntax check and an indent check, bare calls to shadowed commands must be declared, and every tracked function must be named by a test suite or listed with a reason in `tests/coverage-allowlist.txt`. Then it runs the `tests/test-*.fish` suites, each in a throwaway XDG sandbox. The sandbox is always a copy, never this checkout, because this checkout doubles as a real `~/.config/fish`. One suite only warns: `tests/test-startup-budget.fish` prints a `WARN` line, never a failure, when interactive startup is slower than `FISH_CONFIG_STARTUP_BUDGET_MS` (default 200 ms).

To get exactly the result CI would, run the same checks in the CI container instead (needs Docker or Podman):

    fish tests/run-ci-local.fish

It tests a pristine copy of your working tree (uncommitted changes included, git-ignored files such as Fisher-installed plugins left out) inside the `fish-ci` image CI uses, and runs both the test job and the docs checks. `--tests-only` skips the docs checks and `--pull` refreshes the image first.

# 16. CONTRIBUTING

Interested in contributing? See [`CONTRIBUTING.md`](https://git.rootiest.dev/rootiest/fish-config/src/branch/main/CONTRIBUTING.md) for the
branching/PR workflow, commit conventions, fish coding standards, and the
docs/testing pipeline this repo follows.

**Preferred forge:** [git.rootiest.dev/rootiest/fish-config](https://git.rootiest.dev/rootiest/fish-config)
is the base repository. [github.com/rootiest/fish-config](https://github.com/rootiest/fish-config)
is a push-mirror of it — identical content, but one-way and read-only from a
contributor's perspective. Branches, forks, and merges made on the GitHub
side aren't fed back upstream, so they risk being silently overwritten by
the next mirror push. Until two-way sync exists, please fork, branch, and
open issues/PRs from the Gitea repository rather than the GitHub mirror.

# 17. AI AGENT TOOLING

This section explains the machinery behind AI coding agents (Claude Code,
Antigravity/agy) working in a project checked out from this configuration:
where their instructions live, how they get there, and the safety rules
that keep an agent's launch-time bookkeeping from touching a repository's
own tracked history. Command-line usage for the functions named here
(`agents-init`, `agents-cleanup`, `agents-vault`) is generated from their own doc headers —
see Section 5.


## The problem this solves

An AI coding agent needs a persistent, project-scoped place to keep
instructions, memory, and working notes. Committing that material directly
into a project's normal history mixes two concerns that change at
different rates and for different reasons: the project's own code, and an
agent's evolving working state. It also means every project accumulates
its own copy of agent tooling (hooks, version files, convention
documents) that has nothing to do with that project's actual purpose.

`agents-init` and `agents-vault` exist to keep that material out of the
main repository while still making it feel local: an agent reads and
writes `AGENTS.md` exactly where it would expect to find it, but the real
content and its history live in a separate, self-contained git repository
that the main project never tracks.


## The AGENTS.md convention

`AGENTS.md` is a plain-text file at a project's root (and, as this
configuration extends the idea, at the root of any subdirectory with its
own scoped conventions) that an AI agent reads for repository-specific
instructions. It has become a convention shared across coding agents, not
one tool's proprietary format.

Claude Code originally required its own `CLAUDE.md` filename specifically.
It now reads `AGENTS.md` natively whenever no `CLAUDE.md` is present, which
retired the need for this configuration to create, maintain, or symlink
`CLAUDE.md` at all. A project scaffolded by `agents-init` today carries
only `AGENTS.md` — at the root, and in any subdirectory that has grown its
own scoped conventions (`functions/`, `docs/`, and so on, in this
repository's own case). A leftover `CLAUDE.md` from before this change is
retired automatically the next time `agents-init` runs: renamed, not
preserved under its old name, so nothing is ever left tracking two copies
of the same instructions under two different filenames.


## The AGENTS/ sub-repository

`agents-init` scaffolds a directory named `AGENTS/` at a project's root.
It is a self-contained git repository — its own `.git`, its own commit
history, its own hooks — and it is gitignored from the project it lives
inside. The project's own `AGENTS.md` (and every subdirectory's) is a
symlink into it:

    $PROJECT/AGENTS/
    ├── AGENTS.md         Canonical root agent spec (real file)
    ├── functions/AGENTS.md Canonical spec for functions/, and likewise for any other scoped subdirectory
    ├── devlogs/          Agent development logs
    ├── .version          MAJOR.MINOR.PATCH structure version
    └── .agents-tools/    Version-bump script and git hook shims (committed)

An agent editing `$PROJECT/AGENTS.md` is, transparently, editing
`$PROJECT/AGENTS/AGENTS.md` — the file-editing tools most agents ship with
resolve a symlinked directory's contents normally, but they cannot write
*through* a symlinked file itself, which is why the seed content
`agents-init` writes for a brand-new project spells this out directly to
the agent reading it.

IMPORTANT: This means an agent must never try to write to a *symlink
named* `AGENTS.md` directly. The seed instructions `agents-init` writes
for a fresh project tell the agent this explicitly, pointing it at the
real file inside `AGENTS/`.

### Version tracking and hooks

Every `AGENTS/` repository carries a `.version` file (seeded `1.0.0`) and
a self-contained version bumper, wired through `core.hooksPath` rather
than the ordinary `.git/hooks/` directory:

  - A **pre-commit** hook bumps `.version` on every commit: the MINOR
    field moves when the set of tracked top-level directories changes
    (a new subdirectory convention was adopted, or one was dropped), the
    PATCH field otherwise. The MAJOR field is manual-only.
  - A **prepare-commit-msg** hook appends `(vX.Y.Z)` to the commit
    subject, so the version history is legible from `git log` alone.

Each hook shim then chains to whatever hook of the same name the
project's *global* or *system* `core.hooksPath` already points at — a
credential scanner like ggshield, Git LFS, or anything else already
wired in ahead of this. Pointing `core.hooksPath` at `.agents-tools/hooks`
locally does not shadow those; it runs both.

The `.agents-tools/` scripts themselves are copied in from this
configuration's own `scripts/agents-tools/` and refreshed automatically
whenever their version marker moves, so every project's `AGENTS/`
repository stays current with this configuration without any manual step.

Downstream tooling that wants to know whether a project's `AGENTS/`
*structure* changed — as opposed to just its content — can read the
`.version` file's MINOR field directly rather than diffing the tree.


## Public and private modes

A project's `AGENTS.md` can serve two audiences: anyone working on the
project (contributors and their agents), and you alone (your own tools,
servers, workflow habits). `agents-init` supports both through two modes,
recorded in `AGENTS/.mode`. In both, each real file lives in the
repository whose visibility matches it, and the other side holds a
symlink:

    Public mode (the default for a new project inside git)
      $PROJECT/AGENTS.md               real file, tracked by the project
      $PROJECT/AGENTS.local.md         -> AGENTS/AGENTS.local.md (gitignored)
      $PROJECT/AGENTS/AGENTS.local.md  your private instructions (real file)
      $PROJECT/AGENTS/AGENTS.md        -> ../AGENTS.md

    Private mode (every project scaffolded before modes existed)
      $PROJECT/AGENTS.md               -> AGENTS/AGENTS.md (gitignored)
      $PROJECT/AGENTS/AGENTS.md        all instructions (real file)

Subdirectories follow the same pattern. In public mode a subdirectory gets
an `AGENTS.local.md` link only when you create
`AGENTS/<dir>/AGENTS.local.md` yourself.

The public starter `AGENTS.md` that `agents-init` writes ends with a
"Context & Sub-rules" section pointing agents at `AGENTS.local.md`. It is
written both as an `@AGENTS.local.md` import, which Claude Code expands
and loads up front, and as an ordinary sentence, which agents that do not
expand imports (`agy`, Codex) read and follow by opening the file
themselves. Either way a missing `AGENTS.local.md` is simply skipped, so
the line is safe in a published file. Keep the `@AGENTS.local.md` out of
backticks: Claude Code does not expand an import inside a code span.

NOTE: Claude Code does not read `AGENTS.local.md` on its own, and a
`CLAUDE.local.md` would stop it from reading `AGENTS.md` at all. That is
why the reference lives in `AGENTS.md` itself.

A real public `AGENTS.md` is never moved, rewritten or adopted, tracked or
not. `agents-init` will not add the "Context & Sub-rules" line to one you
wrote, either; a verbose run tells you when it is missing.

Choosing a mode:

    agents-init              # new project: public; existing: unchanged
    agents-init --private    # new project: private, the pre-mode layout
    agents-init --public     # existing private project: migrate it

A project with no `AGENTS/.mode` is private. The `claude` and `agy`
wrappers pass no mode flag, so a launch never changes a project's mode.
Outside a git repository a new project is private, since there is nothing
to publish. So is a clone of a private project: its `.gitignore` block from
`agents-init` lists `AGENTS.md`, but `AGENTS/` itself is not in the clone. A
warning says so; copy `AGENTS/` over from the checkout that has it.
`--private` on a public project is refused: whatever was published is
already in the project's history, so going back is a manual decision.

### Linked worktrees

`AGENTS/` is ignored by git, so a worktree made with `git worktree add` has
none. When the main worktree is scaffolded, `agents-init` links the new one to
it instead of starting a second `AGENTS/`:

    $WORKTREE/AGENTS           -> $PROJECT/AGENTS
    $WORKTREE/AGENTS.md        -> AGENTS/AGENTS.md (private mode)
    $WORKTREE/AGENTS.local.md  -> AGENTS/AGENTS.local.md (public mode)

Subdirectories that have such a file and exist in the worktree are linked the
same way. That is all that happens there: no tracked file changes, `.gitignore`
included, and nothing is committed. A link that `.gitignore` does not cover is
listed in the repository's `.git/info/exclude`, so it never shows up as a file
to commit, and `git worktree remove` works as usual.

Both worktrees then edit the same files. What an agent writes through the links
is committed to `AGENTS/`, and its devlogs are copied to the vault, by the next
run in the main worktree. `--pull` and a change of mode are refused in the
linked one for the same reason. An `AGENTS/` directory a worktree already has
is kept and used as before; to switch it over, move what you need out of it,
delete it together with the `AGENTS.md` or `AGENTS.local.md` link, and run
`agents-init`.

### Migrating a private project

`agents-init --public` on a private project converts it without
publishing anything:

  - Each private `AGENTS/<dir>/AGENTS.md` is renamed to
    `AGENTS/<dir>/AGENTS.local.md` with `git mv`, so it stays private and
    its history follows (`git log --follow`). If it carries the SYSTEM
    DIRECTIVE pointing at its old path, the path is updated.
  - The project-level link is replaced by a public starter. None of your
    private text is copied into it.
  - The `AGENTS.md` line in the `agents-init` `.gitignore` block becomes
    `AGENTS.local.md`. Lines you wrote yourself are never edited; if one
    of them still ignores `AGENTS.md`, a warning names it.
  - `AGENTS/` is committed. Nothing is committed in the project.

Then review the new `AGENTS.md` files and `.gitignore`, move whatever
should be public out of `AGENTS.local.md`, and commit. Before that
commit, the migration is undone by:

    git -C AGENTS revert HEAD
    git checkout -- .gitignore
    rm AGENTS.md    # and each new <dir>/AGENTS.md starter
    agents-init


## Per-directory discovery

The convention is not limited to a project's root. Any directory that
carries its own `AGENTS.md` — `functions/`, `docs/`, or a subdirectory of
a much larger project with genuinely distinct conventions of its own —
gets the identical treatment: a real file inside `AGENTS/<that path>/`,
and a symlink at the project location pointing back to it. `agents-init`
finds these automatically on every run, rather than working from a fixed
list, by walking the project tree for any file literally named
`AGENTS.md` or `CLAUDE.md`.

Each directory found is settled into exactly one of four states, in
order, so a later run only ever sees a directory that is already
consistent:

  1. **An inverted mirror** (an older layout, where `CLAUDE.md` was the
     real file inside `AGENTS/` and `AGENTS.md` was symlinked to it) is
     flipped in place — same bytes, new name.
  2. **A real file at the project level, with no real file inside
     `AGENTS/` yet**, is adopted: a lone `AGENTS.md` moves in as-is; a
     lone `CLAUDE.md` is renamed on the way in, never preserved under its
     own name. When both `AGENTS.md` and `CLAUDE.md` are real files at
     once, byte-identical content is deduplicated (the `AGENTS.md` side is
     kept); different content is left exactly as it is, with a warning —
     this function has no way to know which one is authoritative, and
     guessing wrong would silently discard the other.
  3. **A stray `CLAUDE.md` inside `AGENTS/`** left over once `AGENTS.md`
     is settled there is removed — nothing named `CLAUDE.md` survives
     inside the mirror.
  4. **The project-level symlink** is created or repaired if missing or
     stale, and any `CLAUDE.md` still at the project level is removed. A
     real file that turns up here *after* the mirror already settled (for
     instance, an agent's own `/init`-style command writing a fresh
     `CLAUDE.md`) is held to the same identical-or-differ rule as step 2:
     a duplicate is dropped, anything different is left alone with a
     warning rather than silently overwritten.


## Safety: what discovery will never touch

Because discovery walks the whole project tree rather than a fixed list,
it deliberately prunes several classes of directory before it ever
considers what's inside them:

  - **Anything outside the project entirely.** A directory that has no
    git repository of its own, but happens to carry a lone `AGENTS.md` or
    `CLAUDE.md` (a home directory scaffolded this way, for instance), is
    synced at that single location only — no recursive walk runs at all.
    Recursive discovery only ever runs inside a real git repository.
  - **Nested repositories.** Any subdirectory that is itself a git
    repository — a submodule, a nested clone, a plugin checked out inside
    a tool's own state directory — belongs to a different project and is
    never walked into.
  - **Dot-directories.** Anything named starting with `.` (`.git`,
    `.claude`, `.gemini`, `.github`, and so on) is a tool's own state or
    configuration, not a project's own scoped convention, and is skipped
    unconditionally.
  - **Generated output.** `build/`, `dist/`, `out/`, and `target/`
    directories are never inspected — nothing generated by a build step
    is a source of hand-authored instructions.
  - **`node_modules/`**, and any directory literally named `AGENTS` other
    than the current project's own mirror.


## Safety: deliberately tracked files are left alone

Discovery can reach a directory whose `AGENTS.md` or `CLAUDE.md` is
already committed to the project's own history on purpose — a team's
shared conventions file in a monorepo subdirectory, for instance, tracked
long before this configuration's owner ever cloned it. Replacing that
file with a symlink would change it from an ordinary tracked file into a
link pointing outside the repository the moment `agents-init` next runs,
which is not a decision this tool should make unattended on someone
else's behalf.

A real file is left untouched, instead of adopted or replaced, whenever
**both** of the following hold:

  - it is tracked in git's index — staged or committed, checked with
    `git ls-files`. A file that has never been `git add`ed is not tracked
    by this definition, even if it sits right next to files that are.
  - the project's `.gitignore` actually exists and has content in it.

Neither condition alone is enough to protect a file. An untracked file is
always safe to adopt, regardless of what `.gitignore` says about it
(nothing has been committed yet, so nothing is lost). A tracked file in a
project with *no* established ignore conventions at all — no
`.gitignore`, or an empty one — is treated as the very first time this
convention has been applied to that project, rather than a deliberate
choice to keep tracking it: `agents-init` adopts it the same way it would
adopt any other real file, which is the same behavior this tool has
always had for a project's own root file.

NOTE: In practice, this means a mature project with an established
`.gitignore` will have any already-committed `AGENTS.md`/`CLAUDE.md` left
alone across the board — root included — and will only ever adopt one
during that project's first encounter with this convention, before a
`.gitignore` entry for it exists yet.

When a directory is skipped for this reason, `agents-init` prints a
warning naming the file and explaining why, rather than staying silent
about a directory it chose not to touch.

A symlink the project tracks is the project's own as well, in both modes
and whatever `.gitignore` holds: `CLAUDE.md` pointing at `AGENTS.md`, or
`AGENTS.md` pointing at `docs/agents.md`, is neither removed nor repointed.
In private mode, a tracked `AGENTS.md` symlink means its directory is left
as it is, with a warning. Only a link that points into `AGENTS/` is treated
as one `agents-init` made, tracked or not.

This rule, and the scenario tables below, describe private mode. Public
mode never adopts a real `AGENTS.md` at all, whatever `.gitignore` holds.
A real `CLAUDE.md` it finds is left alone when tracked; an untracked one
is treated as private and becomes that directory's `AGENTS.local.md`.


## Scenario reference

Every combination of what a directory can hold, laid out directly. "No"
in the tracked column also covers a tracked file in a project with no
populated `.gitignore` (the bootstrap case, above) — both behave the same
way; for a symlink, `.gitignore` plays no part. Whenever the tracked
column reads "Yes", that reason always wins over the
identical-or-different comparison below it, and the warning printed names
the file as tracked rather than as differing — the outcome (left alone) is
the same either way, only the explanation differs.

Settling a directory for the first time — a real `AGENTS.md`, a real
`CLAUDE.md`, both, or neither, discovered fresh:

    Found                             Deliberately tracked?  Result
    --------------------------------  ---------------------  -----------------------------------------------
    Only AGENTS.md (real)             No                     Adopted into AGENTS/, symlinked back.
    Only AGENTS.md (real)             Yes                    Left exactly as it is; not adopted.
    Only CLAUDE.md (real)             No                     Adopted, renamed to AGENTS.md, symlinked back.
    Only CLAUDE.md (real)             Yes                    Left exactly as it is; not adopted or renamed.
    Both, byte-identical              No                     AGENTS.md adopted; duplicate CLAUDE.md dropped.
    Both, byte-identical              Yes (either)           Left exactly as they are; neither touched.
    Both, different content           n/a                    Neither touched; warns, resolve by hand.
    Mirror has CLAUDE.md (real)       n/a                    Flipped in place: renamed, nothing lost.
    Correct AGENTS.md symlink exists  n/a                    Nothing happens -- already settled.
    AGENTS.md symlink elsewhere       No                     Repointed at AGENTS/.
    AGENTS.md symlink elsewhere       Yes                    Directory left exactly as it is; warns.
    CLAUDE.md symlink (any mode)      No                     Removed.
    CLAUDE.md symlink (any mode)      Yes                    Kept, unless it points into AGENTS/.

A new real file appearing after a directory's mirror has already settled
— an agent's own `/init`-style command, for instance, writing a fresh
`CLAUDE.md` where an `AGENTS.md` is already symlinked:

    New file vs. mirror  Deliberately tracked?  Result
    -------------------  ---------------------  --------------------------------------------------------
    Byte-identical        No                     Adopted as a duplicate; the new file is dropped.
    Byte-identical        Yes                    Left as it is; not adopted, even though content matches.
    Different content     No                     Left as it is; warns that it differs, resolve by hand.
    Different content     Yes                    Left as it is; warns that it's tracked, not adopted.

And whatever a directory holds, it never gets this far at all if
discovery pruned it outright — see the containment rules above: nested
repositories, dot-directories, `node_modules/`, generated-output
directories, and any directory literally named `AGENTS`.


## devlogs/ and the retired docs/ wiring

Every `agents-init` run makes sure `AGENTS/devlogs/` exists, with a
`.gitkeep`, for agent-authored development notes; `agents-vault` backs it
up (see below).

Older versions also wired up `AGENTS/plans/` and `AGENTS/specs/` for the
superpowers plugin, symlinked from `docs/superpowers/plans` and
`docs/superpowers/specs`, plus `docs/plans`, `docs/specs`, and
`docs/devlogs` in projects that already had those directories, and
listed those paths in a `.gitignore` block labelled
`agents-init --plugins`. That wiring is retired. A new project gets none of it, and every run takes apart what an
older version left:

    Path                     Removed when
    docs/superpowers/plans   It is a symlink into AGENTS/, whatever the target holds
    docs/superpowers/specs   Likewise
    docs/plans, docs/specs,  It is the symlink agents-init made and its AGENTS/
      docs/devlogs           target holds nothing but .gitkeep
    docs/superpowers/        It is left completely empty
    docs/                    It is left completely empty
    AGENTS/plans/,           It holds nothing but .gitkeep and no kept docs/
      AGENTS/specs/          link points at it

A non-empty `AGENTS/plans/` or `AGENTS/specs/` is never touched, so
anything in them stays in the sub-repository. A `docs/` that holds
anything else, or a `docs/superpowers/` with files of its own, stays.
Each line of the `agents-init --plugins` block goes once its path is gone,
and the whole block with its last line; lines you wrote yourself, outside
that block, are left alone.

The `AGENTS/` removals are committed in the sub-repository like any other
change there. None of this is committed in the project. The removals and the
`.gitignore` edit show up as ordinary changes, to go into the next commit
or a commit of their own.


## Opting a project out: agents-cleanup

`agents-cleanup` reverses everything `agents-init` did in a project and
stops it from happening again. Run it from anywhere inside the project
(from the project root when it is not a git repository):

    agents-cleanup --dry-run
    agents-cleanup

Every symlink that points into `AGENTS/` is replaced by the real file or
directory it points to, so the project ends up with ordinary files where
the links were. Where two links shared one directory (`docs/plans` and
`docs/superpowers/plans`, in a project an older version set up), the
shallower one — the location that existed before `agents-init` — gets the
content and the other link is removed. A
link to a directory holding nothing but `.gitkeep`, a dangling link, and a
link to `AGENTS/` itself are simply removed; dangling links go even if you
already deleted `AGENTS/` by hand. No `CLAUDE.md` is recreated.

A root `AGENTS.md` that is exactly the seed file `agents-init` writes for
a fresh project, now or in an older version, is deleted, since it never
held anything of yours. Any other `AGENTS.md` keeps its content and loses
only the note telling agents to edit `AGENTS/AGENTS.md` — a directory that
no longer exists. Older versions wrote that note as a "SYSTEM DIRECTIVE"
blockquote; both forms are removed. A note you reworded is left as it is.
If the note was all the file held, the file is deleted.

In a public-mode project, the public `AGENTS.md` files are the project's
own and are left exactly as they are. Each `AGENTS.local.md` link is
restored like any other: deleted when it is exactly the stub
`agents-init` wrote, otherwise kept with its edit note removed. Because
the `agents-init` `.gitignore` blocks go away, a restored `AGENTS.local.md`
is kept ignored by a separate, commented line, so your private
instructions never show up as a file ready to commit.

Before anything moves, pending changes in `AGENTS/` are committed and the
whole history is written to a verified git bundle under
`~/.local/state/agents-cleanup/` (or `$XDG_STATE_HOME/agents-cleanup/`).
Then `AGENTS/` is removed, along with `docs/superpowers/` and `docs/` if
they are left empty, and every `Added by agents-init` block is stripped
from `.gitignore`. A `.gitignore` that held only those blocks is deleted,
unless it is tracked, in which case it is emptied and the change shows in
`git status`. Nothing is committed to the project itself: the restored
files show up as ordinary changes for you to commit or not.

WARNING: Files inside `AGENTS/` that no project link points to — notes,
scratch files, anything you put there by hand — stop the cleanup before
it changes anything, and are listed. Move them out yourself, or pass
`--drop-extras` to discard them. `--dry-run` refuses the same way, unless
you also give it `--drop-extras`. A git repository nested inside `AGENTS/`
is always refused, even with `--drop-extras`: the bundle records only a
pointer to it, so move it out first. One inside a directory a project link
restores travels out with that directory instead, but only once it has a
commit: a nested repository with no commits cannot be recorded by the final
`AGENTS/` commit, so it is refused and named; commit something in it, or
remove its `.git`. A damaged `AGENTS/.git` (present but not
a valid repository) is refused too, because its history cannot be archived;
repair it, or pass `--force` to remove `AGENTS/` without an archive (a warning
says so). `agents-cleanup` also refuses to run
when `AGENTS/` is itself a symlink to a directory elsewhere, since removing
it would remove that directory; replace the link with a real directory
first. Discarded files survive only in the bundle, and files
`AGENTS/.gitignore` ignores are not in the bundle at all; the listing marks
those. An `AGENTS/` that is not a git repository has no bundle, so
`--drop-extras` there deletes the files for good.

### The disabled marker

`agents-init` skips a project, silently on every `claude`/`agy` launch,
when either marker is present:

- The git config key `agents-init.disabled`, which `agents-cleanup` always
  sets. It lives in `.git/config`: it is never committed, applies to this
  clone only, and survives moving or renaming the project. A fresh clone
  is scaffolded again on its first launch.
- A `.agents-disabled` file in the project root, written by
  `agents-cleanup --marker-file`. It is not committed for you; commit it
  to opt every clone out. Outside a git repository it is the only marker
  available, so there `--marker-file` is required.

Running `agents-cleanup` in a project that was never scaffolded only sets
the marker — a way to opt a project out in advance.

### Undoing a cleanup

From the project root:

    rm -f .agents-disabled
    git clone ~/.local/state/agents-cleanup/<slug>-<stamp>.bundle AGENTS
    git -C AGENTS remote remove origin
    rm AGENTS.md    # and every other path the cleanup reported as "Restored"
    agents-init --enable

The steps work the same inside and outside a git repository:

- `.agents-disabled` has to go first: `agents-init --enable` refuses while
  it exists, because that file is a decision shared with every clone. If
  it was committed, commit the deletion too.
- The clone's `origin` points at the bundle file. The archived repository
  had no such remote, and nothing pushes or pulls `AGENTS/`, so it is only
  a dead pointer.
- The files the cleanup put back in place of links are now real files,
  and `agents-init` will not replace a real file that differs from its
  `AGENTS/` copy: it leaves both and warns. A restored `AGENTS.md` always
  differs, since the cleanup removed its edit note.
  The bundle holds the content as it was at cleanup time, so delete the
  restored copies. Move over any edits you made to them since the cleanup
  first.
- `agents-init --enable` clears the git key, if one is set, and scaffolds
  as usual, re-creating the links.


## The launch lifecycle

The `claude` and `agy` wrapper functions each run `agents-init --quiet`
(full setup, including the retired docs/ cleanup above) before launching the real CLI, on every invocation. This is what
makes the whole system self-healing: a project that has drifted from the
expected layout — a stale symlink, a newly-added subdirectory's
instructions not yet adopted, a leftover `CLAUDE.md` — is corrected
automatically the next time an agent is launched there, with no separate
setup step for a person to remember.

At the end of every `agents-init` run, any uncommitted change inside
`AGENTS/` is committed automatically, so whatever an agent wrote during
its session is captured without anyone needing to run `git add` on a
repository they were never meant to think about directly. That commit is
strictly local: `agents-init` never fetches or pushes, because a network
round trip running synchronously ahead of every agent launch would block
the launch itself for as long as an unreachable remote takes to time out.
A project's `AGENTS/` repository that has its own upstream is pulled and
pushed by hand, on its owner's own schedule. `agents-init --pull` does the
pull on request: after the local commit it rebases onto the upstream,
cannot prompt for credentials, and gives up after 20 seconds. A rebase
that conflicts is aborted and leaves `AGENTS/` at its local commits. The
wrappers never pass the flag, so a launch still never touches the network.

`agents-vault` is a related but distinct tool: where `AGENTS/` holds
*one project's* agent state, `agents-vault` backs up curated agent memory
that lives *outside* any project tree entirely — `~/.claude/projects/*/memory`
and similar host-scoped locations — into its own host-scoped repository.
The `claude`/`agy` wrappers sync both on every launch. See
`__fish_agent_vault_autopush` in Section 7 for its one user-facing
configuration variable; command-line usage for both tools is in Section 5.

Claude names a project's directory after its path, with every character
that is not a letter or digit replaced by a dash: `/home/u/qmk_firmware`
becomes `-home-u-qmk-firmware`. Two projects whose paths differ only in such
characters share one directory, so they also share one vault entry, the one
of whichever was linked first. A directory that an earlier version linked
under a wrong name is removed once the right one is linked, as long as it
holds nothing else. `agents-vault --status` lists every Claude memory
directory that has files and is not linked, as "not backed up".

A live memory directory becomes a symlink into the vault. When it already
holds files of its own (an agent was started without the wrapper, or the
vault was just cloned), linking merges it and keeps both sides: a file that
differs from the vault's is saved beside it under a timestamped name, such as
`MEMORY.copy-20260102-030405.md`, and a warning names it. Compare the two,
keep what you want in the original, and delete the copy. If any step fails,
the live directory stays where it was and the next run tries again.

A project's `AGENTS/` repository has no remote, so `agents-vault` also
copies its `AGENTS/devlogs/` — the handoff documents and the backups saved
beside them — into the project's vault entry, under `agents/devlogs/`.
That is the one exception to "memory only", and the reason devlogs
survive losing the machine. The copy is bounded by location rather than by
file type, because a backups folder holds zone dumps and original scripts,
not just Markdown: symlinks are never followed, dot-led names are skipped,
and a file over 1 MiB is left out (a verbose run says so). It is merge-only
and one-way. A log deleted from `AGENTS/devlogs/` stays in the vault, and
an ordinary run never copies back out, since that would resurrect
something removed on purpose. To restore devlogs on a new machine, copy the
entry's `agents/devlogs/` over the project's `AGENTS/devlogs/` with
`cp -rn`.

`agy`'s knowledge store is copied, not linked, and unlike the devlogs the
copy is a mirror: a note deleted from `~/.gemini/antigravity-cli/knowledge/`
is removed from the vault's `global/agy/knowledge/` on the next run, so a
restore does not bring it back. Only that one directory is ever pruned,
symlinks are removed as links and never followed, and nothing is removed
when the store is missing or unreadable, holds nothing the vault has a
counterpart for (an unmounted or emptied store is not a deletion), or
the copy failed in part. Deleting the very last note upstream therefore
needs a by-hand removal from the vault; earlier commits keep any pruned
file in the vault's history.

The vault's own `.gitignore` is created when absent and line-merged when
it already exists. The rules the vault relies on (`*.db` with its
write-ahead-log and shared-memory sidecars, and the `/.adopt-stash` and
`/.migrate-stash` fallbacks) are appended, as one commented block, only
when they are not already present as a whole line. Your own lines are
left exactly as they are, so a vault scaffolded by an earlier version
picks up a rule added later without a manual step.

### Getting the vault off the machine

The vault is a git repository, and the wrappers only ever *commit* to it:
a push on every launch would block the launch for as long as an
unreachable remote takes to time out. A commit leaves the machine only
when a remote exists and something pushes, and nothing sets up the first
on its own.

    # Set a remote
    agents-vault --remote=git@git.example.com:you/agent-vault.git

With a remote set there is nothing further to install. The `claude` and
`agy` wrappers call `agents-vault --quiet --push-bg`, which commits as
always and then hands the push to a detached worker, the same pattern as
the `auto-pull` component. The launch never waits on the network, and the
worker is built so that it can be left on:

- It starts only when something is actually unpushed, decided from local
  refs, so a launch with nothing new starts no process.
- It never prompts for credentials, a passphrase or a host key, and it
  gives up after 60 seconds (git has no connect timeout of its own for
  https, so it runs under `timeout`; without `timeout` it does not start).
- Two pushes never run at once, and a failed attempt backs off for ten
  minutes, so an offline machine does not start a process per launch.
- It only pushes. It does not pull, rebase or touch the work tree, so it
  cannot collide with the next launch's commit. A remote that has moved
  on rejects the push, and `agents-vault --push` is how to reconcile.
- Its outcome is recorded inside the vault's `.git`, and
  `agents-vault --status` prints it, so a failure nobody was watching is
  not silent.

Set `__fish_agent_vault_bgpush` to `0` to turn it off. This mechanism
writes nothing outside the vault and needs no change to
`~/.claude/settings.json`; the price is that it pushes at the next launch,
not when a session ends, so the newest session's memory leaves the machine
a launch late.

`agents-vault --status` reports the remote and the last background push.
A vault with no remote prints
a short hint the first time an interactive shell session runs
`agents-vault` or the `claude` wrapper; the hint stops once a remote is
set, or with `agents-vault --dismiss-hint`. It never appears in scripts or
with `--silent`.

# 18. ATTRIBUTION

The core of the [Zoxide integration](https://fish.rootiest.fyi/02-path-setup/) in this repository was originally adapted from the [icezyclon/zoxide.fish](https://github.com/icezyclon/zoxide.fish) plugin (MIT Licensed) and has since been heavily customized for performance and Fish 4.x compatibility.

# 19. LICENSE

Copyright (C) 2026 Rootiest

This project is licensed under the **GNU Affero General Public License v3.0 or later** (AGPLv3+).
See the [LICENSE](https://git.rootiest.dev/rootiest/fish-config/src/branch/main/LICENSE) file for the full license text.
