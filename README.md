# Rootiest Fish Configuration

This isn't a generic Fish shell configuration — it's the Rootiest Fish
Configuration: a feature-rich setup for CachyOS (Arch Linux), built
around a Catppuccin Mocha aesthetic with a curated set of modern CLI
tool integrations, smart shell functions, and a heavily customized
abbreviation system for keyboard-driven workflows.

📖 **[Project Wiki](https://fish.rootiest.fyi/)**

## Table of Contents

- [Overview](#overview)
- [Session Logging](#session-logging)
- [Documentation](#documentation)
- [OS Compatibility](#os-compatibility)
- [Installation](#installation)
- [Personalization](#personalization)
- [Minimal Mode](#minimal-mode)
- [Testing](#testing)
- [Contributing](#contributing)
- [Attribution](#attribution)
- [License](#license)

---

## Overview

This config layers on top of the CachyOS base Fish configuration and adds:

- **Catppuccin Mocha** theming throughout (prompt, FZF, syntax highlighting)
- **Starship** prompt with VI key bindings; Catppuccin Mocha nim-style fallback prompt when Starship is absent or C3 overrides are disabled
- **Fisher** plugin manager bootstrapped automatically; manages `sponge` (failed-command history filter); FZF bindings, Catppuccin theme, done, autopair, and puffer-fish are bundled directly with the config as customized versions
- **Smart CLI wrappers** that prefer modern tools (`eza`, `bat`, `btop`, `dust`, `prettyping`) with graceful fallbacks
- **Bash fallback on Enter** — a pasted Bash snippet Fish cannot parse (`for … do … done`, `if … then … fi`, heredocs) runs through `bashrun`, which carries its exported variables and final directory back into Fish
- **Listing on empty Enter** — Enter on an empty line runs `ls`, plus `git status -sb` inside a git repo, written into the line so it lands in history; Space then Enter still gives a bare prompt, and `set -U __fish_empty_enter_git off` keeps it to `ls`
- **Token and word deletion** — Ctrl+Backspace deletes back to where Ctrl+Left stops (a whole token), Alt+Backspace one word; add Shift to undelete, one deletion per press
- **Auto Python venv** activation on directory change (direnv-aware)
- **Kitty terminal** deep integration for splits, tabs, and SSH
- **Named background jobs** — `jobrunner` (short: `jr`) starts, lists, inspects, re-attaches to, and kills detached tasks via `tmux` or GNU `screen`, so long-running work survives closing the shell
- **Optional session logging** — terminal scrollback, multiplexer panes (tmux/zellij), and AUR-helper output can be captured to `~/.terminal_history`; **off by default**, opt in when you want it (see the caution below and [Session Logging](#session-logging))
- **AI workflow** helpers for Claude and Antigravity session management
- **WakaTime** shell activity tracking — on by default (when `wakatime-cli` is installed); after each command it sends the command word (without leading variable assignments or arguments) as the entity, plus a project name (the git repo's directory name, or `Terminal` outside a repo). Set `FISH_WAKATIME_DISABLED` to turn it off
- **Opt-out toggles** for every opinionated component — see [Minimal Mode](#minimal-mode)

> [!CAUTION]
> **This configuration *can* log your terminal sessions to disk.** Logging is
> **off by default** — but once enabled it silently captures terminal output to
> `~/.terminal_history`: Kitty scrollback when a window closes, live tmux pane
> streams, zellij pane snapshots on exit, and full `paru`/`yay` output. These
> logs can contain command output, file contents, and anything else printed to
> your terminal. Nothing is sent off your machine, but the files persist
> locally until pruned. The log directory is created private (mode `700`) and
> the files `600` regardless of your umask, so other local users cannot read
> them; they are plain text, so still treat them as sensitive.
>
> To turn logging on, set the C5 category variable:
>
> ```fish
> set -U __fish_config_op_logging on
> ```
>
> Or run **`config-settings`** for an interactive menu to flip logging (and any
> other opinionated category) on or off — no variable names to remember.
>
> This takes effect immediately in every open shell. See [Session Logging](#session-logging)
> for exactly what is captured and where, and [Minimal Mode](#minimal-mode) for the
> full set of opt-out toggles.

---

## Session Logging

This config can capture terminal output to `~/.terminal_history` (override with
`$SCROLLBACK_HISTORY_DIR`) so you can search back through past sessions. It is
**off by default** — opt in with `set -U __fish_config_op_logging on`. Once
enabled, five sources feed it:

| Source | When it captures | Log file |
|---|---|---|
| Kitty scrollback | When a Kitty window/tab closes | `scrollback_<timestamp>.log` |
| tmux pane | Continuously while the pane is open (`pipe-pane`) | `tmux_<session>-w<win>-p<pane>_<timestamp>.log` |
| zellij pane | Snapshot taken on **clean** shell exit (`dump-screen`) | `zellij_<session>-p<pane>_<timestamp>.log` |
| `paru` wrapper | Every `paru` invocation | `paru_<timestamp>.log` |
| `yay` wrapper | Every `yay` invocation | `yay_<timestamp>.log` |

Old logs are pruned automatically to stay within `$SCROLLBACK_HISTORY_MAX_FILES`
(default 100) per source, and empty/trivial captures are discarded.

> **zellij caveat:** zellij has no continuous pipe like tmux, so its pane is
> snapshotted only on a clean shell exit (`exit`/Ctrl-D). Closing a pane or
> quitting zellij directly tears down the pane/server before it can be dumped,
> so those sessions are not logged. End with `exit` to guarantee a log.

**These logs can contain secrets** — anything printed to your terminal (command
output, file dumps, tokens echoed to stdout) ends up in them. They never leave
your machine, but treat `~/.terminal_history` as sensitive.

Logs are private by default: the log directory is created `700` and every log
file `600`, whatever your umask, so other users on the machine (or a `755`/`750`
home directory) cannot read them. A directory left looser by an earlier version
is tightened silently the next time logging uses it, along with the logs
directly inside it. The agent memory vault (`agents-vault`, default
`~/.local/share/agent-vault`) gets the same treatment: its root is `700`.

To keep logs somewhere else, or to change how many are kept per source:

```fish
set -U __fish_scrollback_history_dir ~/private/logs   # default: ~/.terminal_history
set -U __fish_scrollback_history_max_files 50         # default: 100
```

(These are also under `config-settings` → Paths. The `SCROLLBACK_HISTORY_DIR` and
`SCROLLBACK_HISTORY_MAX_FILES` environment variables they export are what the
log writers read.)

All of it is controlled by a single universal variable:

```fish
set -U __fish_config_op_logging on    # enable; takes effect in every open shell
set -U __fish_config_op_logging off   # disable again
set -Ue __fish_config_op_logging      # erase — back to the default (off)
```

Unlike the other categories, C5 is opt-in: an unset variable means off, and
`__fish_config_opinionated` cannot turn it on for you.

Prefer an interactive interface? Run **`config-settings`** for a full-screen
picker that flips logging — and every other opinionated category — on or off
per session or universally, without memorizing variable names.

Disabling (or leaving it unset) also removes the generated `paru`/`yay` log
wrappers and tells the Kitty watcher to skip capture via a sentinel file — no
shell or terminal restart required. Logging is category **C5** in
[Minimal Mode](#minimal-mode); `set -U __fish_config_opinionated 0` keeps it
off along with everything else.

The Kitty scrollback capture is provided by a watcher script that fish-config can
install and manage for you. Inside Kitty, if it isn't set up yet, you'll see a
one-time-per-session reminder. Manage it with:

| Command | Action |
|---|---|
| `kitty-logging install` | Symlink the watcher into your Kitty config and wire it into `kitty.conf` |
| `kitty-logging uninstall` | Remove the managed block and the watcher symlink |
| `kitty-logging status` | Show whether it's wired, the watcher version, and C5 state |
| `kitty-logging dismiss` | Stop the per-session reminder without installing |

`install` adds a clearly-marked managed block to `kitty.conf`. It comments out
other watchers that log scrollback, such as an old `watcher.py`, and leaves
unrelated watchers running. It affects **new** Kitty windows (existing windows
keep their current watcher until restarted). With C5 logging off the watcher is
inert without needing to be uninstalled, and the reminder stays silent until you
enable logging.

---

## Documentation

### [📖 Documentation Wiki](https://fish.rootiest.fyi/)

A Starlight-powered site rebuilt on every push to `main`. It covers
configuration variables, key bindings, abbreviations, all functions, the
dependency catalog, customization, and more, with full-text search. Also
published as [`llms.txt`](https://fish.rootiest.fyi/llms.txt) (with
`llms-full.txt` and `llms-small.txt` variants) for AI agents and other
LLM tooling.

Contributing to the docs? There are two sources, split by content type:

- **Function documentation** comes from the man-page-style comment header
  above each function in `functions/*.fish`. Edit the function; the entry
  and its site page are generated from the header.
- **Everything else** lives under `docs/manual/**`.
- **Testing, Contributing, Attribution, and License** are pulled straight
  from this README (the sections below) rather than authored twice — edit
  them here and the manual, man page, and site all pick up the change.

Never edit the generated `docs/fish-config.md` — it's rebuilt from all
three sources and any hand-edits are discarded.

To browse the docs from the terminal:

| Command | Description |
|---|---|
| `help config` | Open the terminal manual in the best available pager |
| `help config <keyword>` | Jump directly to a section matching the keyword |
| `help config --html` | Open the project wiki in the default browser |
| `help config --man` | Open the compiled man page via `man -l` |
| `help config <keyword> --man` | Open the man page jumping to the nearest match |
| `repo-open` | Open this repo's web page in the browser (deep-links to the current branch and sub-directory) |

The pager falls back through: **ov** → **bat** → **man -l** → **less** → **cat**.

> **Note:** `fish-config` (hyphen) is this configuration's man page. `fish_config` (underscore) is fish's built-in browser-based configuration tool — a completely separate command. Don't mix them up.

---

## OS Compatibility

This is a **Linux-only** configuration. It is developed and tested on an
Arch Linux system; `fish-deps` also detects `apt`, `dnf`, `zypper`, and `yum`
for broader distro support, but coverage outside Arch is thinner.

A number of functions call Linux-specific subsystems directly, with no
fallback: `systemd-inhibit` (`wake-lock`), `zramctl`/`swapon` (`swapstat`),
`sbctl` and UEFI Secure Boot state (`sbver`), and GNU coreutils flags like
`stat -c`/`numfmt` (`sudo-toggle`, `dng2avif`), which differ or don't exist
under a BSD userland.

Clipboard access (`y`, `p`, `hist`) is the exception: it falls back
through `wl-copy`/`wl-paste` (Wayland), `xclip` (X11), and `win32yank.exe`
(WSL2), so it works on all three — there's still no `pbcopy`/`pbpaste`
fallback for macOS.

**macOS** is not supported — `_fish_deps_detect_pm` checks for `brew`, but
that alone doesn't make the functions above work; they have no macOS
equivalent path today.

**Windows** is not supported. Fish has no native Windows build, and this
config isn't tested under WSL either. WSL2 can run `systemd`, so basic shell
use may work; Secure Boot/zram state is still meaningless inside a VM, but
clipboard integration works via `win32yank.exe` once it's reachable through
WSL interop — `fish-deps install` can fetch it for you.

**Assumed present on any Linux system this runs on:** `git`, `gpg`, `tar`,
and GNU coreutils. These aren't tracked by `fish-deps` — they're base-system
utilities, not opt-in software with an install journey to manage.

See [OS Compatibility](https://fish.rootiest.fyi/10-installation/#os-compatibility) in the project wiki for more.

---

## Installation

This config requires **Fish 4.x or newer** (check with `fish --version`; distro-packaged 3.x is too old, see [Fish Version Requirement](https://fish.rootiest.fyi/13-troubleshooting/#fish-version-requirement) for upgrade steps).

This config is managed as a Git repository. To use it on a new machine:

```fish
# Back up any existing config
mv ~/.config/fish ~/.config/fish.bak

# Clone this repo
git clone https://git.rootiest.dev/rootiest/fish-config.git ~/.config/fish
```

Then open a new Fish shell — Fisher will be installed automatically on first launch and the Catppuccin Mocha theme will be applied. All plugin functionality is bundled directly with this config and requires no additional installation.

To install the external tools the config uses (starship, fzf, zoxide, eza, bat, ripgrep and friends), run `fish-deps` for a status report and `fish-deps install` to install what is missing. It asks `Install <tool>? [Y/n/q]` for each one (`q`, Ctrl+C or Ctrl+D stops the run), picks up build prerequisites such as a C compiler, `unzip` or Go when a method needs them, and puts new tools on your `PATH` without a restart. See [Installing the Tools](https://fish.rootiest.fyi/10-installation/#installing-the-tools) and the [fish-deps reference](https://fish.rootiest.fyi/reference/dependency-management/fish-deps/).

A [chezmoi](https://www.chezmoi.io/) dotfile manager is also configured — secrets are kept in a private overlay directory (see [Personalization](#personalization)) and excluded from version control.

**External requirements.** Everything degrades gracefully if a tool is missing, with two exceptions worth calling out. `python3` is required by the documentation pipeline and by `config-settings`, whose TUI is drawn with the stdlib `curses` module. That module ships with CPython on Arch, Fedora and a full Debian/Ubuntu `python3`; `python3-minimal` alone does **not** carry `_curses`, so install the complete `python3` package there. `config-settings` checks for both and tells you which is missing rather than failing inside the renderer.

> [!IMPORTANT]
> `config.fish` ends with a `return` sentinel guard. Any lines appended **after** it by a tool's setup command will silently have no effect. Many tools (starship, zoxide, mise, etc.) offer a setup command that appends an `init | source` line to your `config.fish` — all integrations are managed through `conf.d/` files instead. If you add a new tool and its shell integration appears to do nothing, check whether its setup command appended an init line to the bottom of `config.fish` and create a `conf.d/<tool>.fish` file for it instead.

### Updating the Config

Pull the latest changes from upstream without needing a configured git remote:

| Command | Description |
|---|---|
| `config-update` | Fetch and apply the latest commits from upstream |
| `config-update --dry-run` | Preview available changes without applying them |
| `config-update --force` | Stash local changes, pull, then restore the stash |

---

## Personalization

Sensitive credentials and machine-specific paths are kept out of version control via a private overlay directory. The path defaults to `~/.config/.user-dots/fish/` but can be changed by setting a universal variable:

```fish
set -U __fish_user_dots_path /path/to/your/dots/fish
```

`config.fish` sources `local.fish` from that directory. `local.fish` is responsible for sourcing its own `secrets.fish` companion:

```
$__fish_user_dots_path/
├── secrets.fish   # API keys, tokens, passwords, personal identifiers
└── local.fish     # Machine-specific paths, env vars, and sourcing secrets
```

### secrets.fish

Use this file for anything you would not commit to a public repo: API keys, auth tokens, passwords, and personal identifiers like usernames or email addresses.

```fish
# ~/.config/.user-dots/fish/secrets.fish

### Identity ###
set -gx MY_NAME "Your Name"
set -gx MY_EMAIL "you@example.com"
set -gx GPG_RECIPIENT "you@example.com"

### API Keys & Tokens ###
set -gx GITHUB_TOKEN ghp_yourTokenHere
set -gx OPENAI_API_KEY sk-proj-yourKeyHere
set -gx GITEA_TOKEN yourGiteaTokenHere
set -gx GITEA_CHOSEN_LOGIN your.gitea.instance
set -gx TEA_LOGIN your.gitea.instance

### Backup ###
set -gx KOPIA_PASSWORD yourKopiaPassword
```

### local.fish

Use this file for paths and variables that are specific to one machine — things that would break or be wrong on any other system.

```fish
# ~/.config/.user-dots/fish/local.fish

# CDPATH — directories searched by cd (-u: never exported to scripts)
set -gu CDPATH . /home/youruser/projects /home/youruser

# Path to your shared .gitignore boilerplate (used by `gi -b` / `gi` default)
set -gx GITIGNORE_BOILERPLATE ~/.config/git/gitignore_boilerplate

### SSH ###
# Quick shortcuts to your own servers
abbr -a sshr 'ssh you@your-server.local'
abbr -a sshw 'ssh you@work-server.example.com'

### Docker contexts ###
# Named shortcuts for your own Docker contexts (docker context ls)
abbr -a dcr 'docker context use my-remote-server'
abbr -a dcw 'docker context use work-server'
```

### How it works

`config.fish` sources only `local.fish` with an existence check so the public config works cleanly on any machine without the private repo. `local.fish` is responsible for sourcing its own `secrets.fish`:

```fish
# config.fish resolves the path, then sources local.fish
set -l __fish_user_dots_path (__fish_user_dots_dir)
test -f "$__fish_user_dots_path/local.fish"
    and source "$__fish_user_dots_path/local.fish"
```

`__fish_user_dots_dir` is the one place the path is resolved: `$__fish_user_dots_path` if set, else `$XDG_CONFIG_HOME/.user-dots/fish`, else `~/.config/.user-dots/fish`. Everything that reads the overlay goes through it, so the default works without setting any variable.

For convenience, a git-ignored `user-dots` symlink in the fish config directory is pointed at `$__fish_user_dots_path` on startup, so the overlay can be browsed from `~/.config/fish/`. It is recreated if missing and repointed if the path variable changes. Creation is a C2 startup side-effect (`__fish_config_op_autoexec`); it only ever manages a symlink and never clobbers a real file or directory at that path.

To opt out, set `__fish_user_dots_symlink` to a falsy value (or toggle **Dots link** off on the **Paths** page of `config-settings`). Disabling it stops the symlink being generated and removes any existing one immediately — honoured regardless of the C2 master switch.

`fish_variables` (which fish auto-manages and may contain universal variable state) is excluded from this repo via `.gitignore`.

### Local completions

Completions that only make sense on one machine go in `$__fish_user_dots_path/completions/`. When the directory exists it is put first on `$fish_complete_path` at startup, so its files autoload on first Tab just like `~/.config/fish/completions/`, and a file there replaces any other completion for the same command:

```fish
mkdir -p (__fish_user_dots_dir)/completions
register-python-argcomplete --shell fish pipx >(__fish_user_dots_dir)/completions/pipx.fish
```

See `config-help user-completions` for details.

### Function templates

`fish-template` builds your own functions from templates without any code. Pick a **target** (what runs), stack any **modifiers** (how it runs), and answer a few questions. The result is a documented function with its own `--help`, saved in `$__fish_user_dots_path/functions/`, which is first on `$fish_function_path`, so it autoloads everywhere and overrides a function of the same name from this config.

```fish
fish-template new                                  # guided: asks for everything
fish-template new claude --preset allow-telemetry  # start from a ready-made recipe
fish-template new rg --target command --set command_cmd=rg \
    --with args --set args_prepend=--smart-case --yes
fish-template edit deploy                          # ask again, current answers as defaults
```

Targets: `command`, `fallback` (first installed of several), `sequence`, `dispatcher` (subcommands), `snippet` (a long command line with argument slots, e.g. `ytmp3 URL` running `yt-dlp -x --audio-format mp3 {1}`; arguments fill slots as literal words, never as code), `per-host` and `per-os` (a command line per hostname or per OS/distribution, plus a default, so one function works on every machine sharing your user-dots), and `jump` (`cd` somewhere and stay, optionally running a command). Modifiers: `args`, `env`, `confirm`, `in-dir`, `retry`, `timeout`, `log`, `notify`.

See [Function Templates](https://fish.rootiest.fyi/12-function-templates/) in the project wiki (or run `help config templates`) for every target, modifier and preset with its settings, worked examples, and the safety guarantees.

Stacking works two ways. **Layering:** modifiers stack on one function and always apply in a fixed, sensible order, so `retry` + `log` + `notify` logs every attempt and notifies once at the end. **Chaining:** a `sequence` step or a `dispatcher` subcommand can call any command, including functions you made earlier.

Each generated function keeps its answers (its recipe) as settings at the top of its body. `fish-template show NAME` prints the recipe, `--from FILE` rebuilds it on another machine, and `fish-template regen --all` rebuilds everything after the templates improve. `fish-template list` and `fish-template info TEMPLATE` show what is available. fish-template warns when a name shadows a builtin, function or command, and never replaces a file it did not make.

### Session-wide variables

Variables set in `config.fish` only reach programs started from fish. Apps launched from the desktop (IDEs, systemd user services) never see them. `session-env` writes chosen groups from `data/session-env.tsv` to `~/.config/environment.d/fish-config.conf`, which systemd applies to your whole session at the next login.

| Command | Action |
|---|---|
| `session-env install [GROUP...]` | Write the groups; with none, the default `xdg` group (XDG base directories) |
| `session-env install ... --var NAME --except NAME` | Add or leave out single variables; the choice is recorded in the file header and survives `status`, `sync` and later `add`/`remove` |
| `session-env add ITEM...` / `remove ITEM...` | Change the installed selection by variable or group, keeping the rest |
| `session-env select` | Pick individual variables in a checkbox list (needs a terminal and python3 with curses; starts from what is installed) |
| `session-env sync` | Rewrite the file from its own selection, refreshing copied values (`install` with no groups resets to the default) |
| `session-env status` | Show the file, its selection and whether copied values have gone stale |
| `session-env install --now` / `apply` | Also push the selection into the running user session (`systemctl --user set-environment`, `dbus-update-activation-environment`); never done automatically |
| `session-env preview [GROUP...]` | Print what `install` would write |
| `session-env list` | Show every group and variable, marking the selection: `xdg-tools`, `editor`, `privacy`, `telemetry`, `wayland`, and more |
| `session-env uninstall` | Remove the managed file |
| `session-env setup` / `dismiss` | Answer or silence the one-time first-run hint |
| `session-env desktop install NAME` | Create a user-level copy of a `.desktop` launcher that starts the app with variables unset (default: the `privacy` group) |
| `session-env desktop uninstall NAME` / `preview` / `status` | Remove what was added, print it, or list managed overrides |

The file records the selection in its header: `# groups:` lists the groups, and a `# vars:` line (written only when a group is partly selected) is the exact variable list. Files that only have `# groups:` mean every variable of those groups.

`.desktop` overrides are opt-in and reversible. They are written only to `~/.local/share/applications/` (never `/usr/share`), start with a marker line, and are the only files `desktop uninstall` removes; a launcher you edited by hand is refused, not overwritten.

Known limits: `environment.d` applies at login (use `--now` for programs started afterwards); hooks and MCP servers spawned by claude do not get the privacy variables, because putting them in claude's own environment disables its feature flags and there is no central setting for spawned processes. Set them per server (`env` in `.mcp.json` or `claude mcp add --env`) and per hook (an `env NAME=value` prefix in the command).

`privacy` is opt-in: claude-code turns off its feature flags (and Remote Control) when `DO_NOT_TRACK` or `DISABLE_TELEMETRY` is set. The `claude` wrapper strips them, and `config.fish` leaves them empty for the Claude desktop app when your login shell is fish; a claude started any other way gets them.

---

## Minimal Mode

Everything opinionated in this config — command shadows, startup side-effects, key and environment overrides, terminal integrations, and the first-run greeting — is active by default but can be switched off. Logging (C5) is the exception: it is **opt-in**, off until you explicitly enable it.

> **The easy way — `config-settings`:** Run `config-settings` for an interactive TUI that manages settings across four pages — **Universal** and **Session** (the opinionated category toggles below, persistent or per-shell), **Sponge** (history-scrubbing: delay, exit codes, purge-on-exit, and extra sensitive variable names), and **Paths** (scrollback log dir, max files, and the user-dots path) — without typing a single variable name. Navigate with the arrow keys (or `h`/`j`/`k`/`l`); toggle rows step OFF ← DEFAULT → ON, value rows edit inline with `Enter` and reset with `←`. `Enter` on a category opens its sub-categories, `/` filters the page — reaching into sub-categories too, listed as `Category › Sub` — `?` opens a help overlay, `Tab`/`Shift-Tab` cycle pages, and `q` applies your edits and quits. Edits are collected as you make them and written in one batch on exit; the status bar shows the pending count. The panel is drawn with Python's stdlib `curses`, so it resizes with the terminal and never flickers — see [Installation](#installation) for the `python3` requirement. Pass `--style mono` (no colour) or `--style contrast` (bold, no dim text) for an accessible display; a non-empty `NO_COLOR` selects `mono` automatically.

If you'd rather set them by hand, each category is controlled by a universal variable. Six category toggles and one master switch are available:

| Variable | Disables |
|---|---|
| `__fish_config_op_aliases` | Command shadows: `ls`→eza, `cat`→bat, `cd`→zoxide, `rm`→trash, `top`→btop, `edit`→multi-editor launcher, and friends; `grep`/`cp`/`mv`/`wget` flag injection |
| `__fish_config_op_autoexec` | Startup side-effects: Fisher bootstrap, theme apply, `paru`/`yay` wrapper generation, auto venv activation, WakaTime hook, auto-pull background fast-forward |
| `__fish_config_op_overrides` | Vi mode, `exit`→`smart_exit`, `$PAGER`/`$MANPAGER`/`$CDPATH`/`XDG`/`PATH`, `$DO_NOT_TRACK`/`$DISABLE_TELEMETRY`, bang-bang history expansion, autopair, puffer, the Bash fallback on Enter, the listing on an empty Enter, Starship prompt, theme colors |
| `__fish_config_op_integrations` | Kitty/WezTerm window abbreviations, `done` notifications, `spwin`/`tab`/`split`, `hist`, `logs`, `upgrade`, WakaTime |
| `__fish_config_op_logging` | **Opt-in — off unless explicitly enabled.** Scrollback capture on exit, tmux `pipe-pane` pane logging, zellij `dump-screen` capture on exit, `paru`/`yay` AUR log wrappers, Kitty watcher capture (sentinel-file coordinated) |
| `__fish_config_op_greeting` | Per-session `fish_greeting` (suppresses distro greetings such as CachyOS fastfetch by overriding with an empty function); first-run welcome banner |
| `__fish_config_opinionated` | Master switch — disables all six categories at once (it is a master *off* switch; it cannot enable opt-in C5 logging) |

Set any of them to a falsy value to disable; erase the variable to re-enable. Accepted values (case-insensitive): truthy `1`, `true`, `yes`, `on`, `y`; falsy `0`, `false`, `no`, `off`, `n`. Anything else is treated as unset, with a one-time warning on stderr (see the [Components Reference](https://fish.rootiest.fyi/08-components-reference/)). An explicit per-category truthy value overrides a falsy master switch, so you can disable everything with `__fish_config_opinionated=0` and selectively re-enable individual categories:

```fish
# Plain shell: disable everything opinionated
set -U __fish_config_opinionated 0

# Or pick a single category, e.g. keep integrations but drop command shadows
set -U __fish_config_op_aliases off

# Minimal mode but keep the greeting (per-category overrides master)
set -U __fish_config_opinionated 0
set -U __fish_config_op_greeting 1

# Opt in to session logging (C5 is off by default)
set -U __fish_config_op_logging on

# Back to full flavor
set -Ue __fish_config_opinionated
set -Ue __fish_config_op_greeting
```

Command shadows react immediately; bindings, prompt, and abbreviations take effect in new shells. With aliases disabled, `rm` deletes permanently again instead of trashing. See `help config opinionated` for the full component list.

AI agents and scripts can read `docs/command-shadows.json`, which lists every shadow with its live enabled state and whether it can break a pasted or piped command (call those through their bypass, e.g. `command ssh`). Interactive shells rewrite it in the background whenever a toggle changes; it is not committed.

Each category further sub-divides into two to six sub-categories with
their own `__fish_config_op_<category>_<subcategory>` toggles (e.g.
`__fish_config_op_aliases_filesystem`), following the exact same
truthy/falsy/unset cascade one level deeper. Run `config-settings` and
press Enter on a category row to browse and toggle its sub-categories —
or press `/` and type, which searches sub-categories across every
category at once and lists the hits as `Category › Sub`. Or see the
[Components Reference](https://fish.rootiest.fyi/08-components-reference/)
for the full sub-category list per category.

---

## Testing

```fish
fish tests/run-tests.fish
```

Runs before every push (and gates the [documentation build](.github/workflows/ci.yml) in CI, so a broken config can't get published). First it lints: every `.fish` file git does not ignore must pass a syntax check and an indent check, bare calls to shadowed commands must be declared, and every tracked function must be named by a test suite or listed with a reason in `tests/coverage-allowlist.txt`. Then it runs the `tests/test-*.fish` suites, each in a throwaway XDG sandbox. The sandbox is always a copy, never this checkout, because this checkout doubles as a real `~/.config/fish`. One suite only warns: `tests/test-startup-budget.fish` prints a `WARN` line, never a failure, when interactive startup is slower than `FISH_CONFIG_STARTUP_BUDGET_MS` (default 200 ms).

To get exactly the result CI would, run the same checks in the CI container instead (needs Docker or Podman):

```fish
fish tests/run-ci-local.fish
```

It tests a pristine copy of your working tree (uncommitted changes included, git-ignored files such as Fisher-installed plugins left out) inside the `fish-ci` image CI uses, and runs both the test job and the docs checks. `--tests-only` skips the docs checks and `--pull` refreshes the image first.

---

## Contributing

Interested in contributing? See [`CONTRIBUTING.md`](CONTRIBUTING.md) for the
branching/PR workflow, commit conventions, fish coding standards, and the
docs/testing pipeline this repo follows.

**Preferred forge:** [git.rootiest.dev/rootiest/fish-config](https://git.rootiest.dev/rootiest/fish-config)
is the base repository. [github.com/rootiest/fish-config](https://github.com/rootiest/fish-config)
is a push-mirror of it — identical content, but one-way and read-only from a
contributor's perspective. Branches, forks, and merges made on the GitHub
side aren't fed back upstream, so they risk being silently overwritten by
the next mirror push. Until two-way sync exists, please fork, branch, and
open issues/PRs from the Gitea repository rather than the GitHub mirror.

---

## Attribution

The core of the [Zoxide integration](https://fish.rootiest.fyi/02-path-setup/) in this repository was originally adapted from the [icezyclon/zoxide.fish](https://github.com/icezyclon/zoxide.fish) plugin (MIT Licensed) and has since been heavily customized for performance and Fish 4.x compatibility.

---

## License

Copyright (C) 2026 Rootiest

This project is licensed under the **GNU Affero General Public License v3.0 or later** (AGPLv3+).
See the [LICENSE](LICENSE) file for the full license text.
