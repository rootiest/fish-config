# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

#          ╭──────────────────────────────────────────────────────────╮
#          │                    Fish Configuration                    │
#          ╰──────────────────────────────────────────────────────────╯

#   ───────────────────── Opinionated component guards ─────────────────────
# Opinionated components (AGENTS.md Task #3) are wrapped in
# __fish_config_op_enabled <identity> [<site>] guards throughout this file and conf.d/.
# The helper always evaluates the master switch __fish_config_opinionated
# first (falsy disables everything), then the per-category opt-out variable:
#   __fish_config_op_aliases       C1 — command shadows / flag injection
#   __fish_config_op_autoexec      C2 — startup side-effects
#   __fish_config_op_overrides     C3 — key bindings, env, prompt overrides
#   __fish_config_op_integrations  C4 — terminal/tool coupling
#   __fish_config_op_logging       C5 — scrollback capture / AUR log wrappers
#                                       (opt-in: unset means OFF)
#   __fish_config_op_greeting      C6 — per-session greeting / first-run welcome
# Example: set -U __fish_config_op_aliases off   (erase to re-enable)
# C5 is the one exception: it defaults to disabled and needs an explicit
# truthy value — set -U __fish_config_op_logging on

# COMPONENT
#   site cachyos-tricks: overrides/environment
#   site cachyos-strip-aliases: aliases/filesystem
#   site cachyos-strip-overrides: overrides/key-bindings
#   site privacy: overrides/privacy
#   site pager-editor-gpg: overrides/environment
#   site claude-no-flicker: overrides/environment
#   site exit-wiring: overrides/key-bindings
#   site path-setup: overrides/environment
#   site cdpath: overrides/environment
#   site vi-mode: overrides/key-bindings
#   site greeting-stamp: greeting/greeting-message

#   ──────────────────────── Source CachyOS configs ────────────────────────
if test -f /usr/share/cachyos-fish-config/cachyos-config.fish
    source /usr/share/cachyos-fish-config/cachyos-config.fish
    # Surgically overriding the distro config is opinionated (C3 overrides):
    # skip it entirely when overrides are disabled, keeping CachyOS defaults.
    if __fish_config_op_enabled (status basename) cachyos-tricks
        # conf.d/tricks.fish is not re-sourced here (issue #335): every
        # definition it shares with the distro config is identical, so the
        # second pass only cost startup time. tests/test-cachyos-tricks.fish
        # fails if the two drift apart. What does differ lives in functions/:
        # erase CachyOS aliases/functions that shadow our versions, then
        # re-source our versions since functions --erase removes autoload entries.
        for _fname in ls lt cleanup copy wget
            functions --erase $_fname
            source "$__fish_config_dir/functions/$_fname.fish"
        end
    end

    # The distro config ships opinionated pieces of its own (it is the origin
    # of tricks.fish); strip them when the matching category is disabled so
    # the guards hold on CachyOS systems too.
    if not __fish_config_op_enabled (status basename) cachyos-strip-aliases
        for _fname in grep fgrep egrep dir vdir wget
            functions -q $_fname; and functions --erase $_fname
        end
        # Restore fish's stock versions where they exist (erasing alone would
        # also block autoloading the stock function).
        for _fname in history ls
            functions -q $_fname; and functions --erase $_fname
            test -f $__fish_data_dir/functions/$_fname.fish
            and source $__fish_data_dir/functions/$_fname.fish
        end
    end
    if not __fish_config_op_enabled (status basename) cachyos-strip-overrides
        for _fname in __history_previous_command __history_previous_command_arguments
            functions -q $_fname; and functions --erase $_fname
        end
        bind --erase ! 2>/dev/null
        bind --erase '$' 2>/dev/null
        bind -M insert --erase ! 2>/dev/null
        bind -M insert --erase '$' 2>/dev/null
    end
end
set --erase _fname

#   ───────────────────────────── XDG variables ────────────────────────────
# XDG Base Directory variables (standard practice)
# We set these unconditionally to ensure a consistent baseline, but only if
# they are not already defined by the system/user.
set -q XDG_CONFIG_HOME; or set -gx XDG_CONFIG_HOME $HOME/.config # Sets default config dir to ~/.config
set -q XDG_CACHE_HOME; or set -gx XDG_CACHE_HOME $HOME/.cache # Sets default cache dir to ~/.cache
set -q XDG_DATA_HOME; or set -gx XDG_DATA_HOME $HOME/.local/share # Sets default data dir to ~/.local/share
set -q XDG_STATE_HOME; or set -gx XDG_STATE_HOME $HOME/.local/state # Sets default state dir to ~/.local/state

# Attempt to keep various config/cache files out of the home directory root
set -q RANDFILE; or set -gx RANDFILE "$XDG_STATE_HOME/rnd"
set -q WGET_HSTS_FILE; or set -gx WGET_HSTS_FILE "$XDG_CACHE_HOME/wget-hsts"

# Tool homes: the XDG path, unless the tool already has data in its default
# place (see __fish_config_tool_home). New ones are opinionated (C3 overrides).
__fish_config_tool_home NPM_CONFIG_USERCONFIG "$XDG_CONFIG_HOME/npm/npmrc" $HOME/.npmrc
__fish_config_tool_home ANDROID_USER_HOME "$XDG_DATA_HOME/android" $HOME/.android
__fish_config_tool_home CARGO_HOME "$XDG_DATA_HOME/cargo" $HOME/.cargo
__fish_config_tool_home RUSTUP_HOME "$XDG_DATA_HOME/rustup" $HOME/.rustup
__fish_config_tool_home GOPATH "$XDG_DATA_HOME/go" $HOME/go
__fish_config_tool_home BUN_INSTALL "$XDG_DATA_HOME/bun" $HOME/.bun
__fish_config_tool_home GNUPGHOME "$XDG_CONFIG_HOME/gnupg" $HOME/.gnupg
__fish_config_tool_home WAKATIME_HOME "$XDG_CONFIG_HOME/wakatime" $HOME/.wakatime.cfg
__fish_config_tool_home NVIDIA_SETTINGS_RW_CONFIG_FILE "$XDG_CONFIG_HOME/nvidia/settings" $HOME/.nvidia-settings-rc
__fish_config_tool_home CODEIUM_HOME "$XDG_CONFIG_HOME/codeium" $HOME/.codeium

# The variable would override a prefix set in ~/.npmrc, so that file counts as
# npm's existing setup when it names one and is the file npm reads.
set -l _npm_prefix_file
not set -q NPM_CONFIG_USERCONFIG; and test -r $HOME/.npmrc
and string match -rq '^\s*prefix\s*=' <$HOME/.npmrc
and set _npm_prefix_file $HOME/.npmrc
__fish_config_tool_home NPM_CONFIG_PREFIX "$XDG_DATA_HOME/npm-global" "$_npm_prefix_file"

# gpg creates its default home but no other, and refuses to run without one.
if test "$GNUPGHOME" = "$XDG_CONFIG_HOME/gnupg"; and not test -e $GNUPGHOME
    command mkdir -p -m 700 $GNUPGHOME 2>/dev/null
    or set -eg GNUPGHOME
end

# wget fails on every call when WGETRC names a file that is not there.
if test -r "$XDG_CONFIG_HOME/wget/wgetrc"
    set -q WGETRC; or set -gx WGETRC "$XDG_CONFIG_HOME/wget/wgetrc"
else if test "$WGETRC" = "$XDG_CONFIG_HOME/wget/wgetrc"
    set -eg WGETRC
end

set -q HISTFILE; or set -gx HISTFILE "$XDG_STATE_HOME/bash_history"
#   No `| source $MYVIMRC`: vim only reads EXINIT when no vimrc exists, so there
#   is never a vimrc to source, and $MYVIMRC (a Vim-internal variable, never in
#   the shell environment) expanded to an empty `source` argument.
set -q EXINIT; or set -gx EXINIT "set viminfofile=$XDG_STATE_HOME/vim/viminfo"
set -q WORDLIST; or set -gx WORDLIST "$XDG_CONFIG_HOME/hunspell_en_US"

#   ───────────────────────── Privacy variables ────────────────────────────
# Global telemetry opt-out variables (C3 overrides: privacy)
# Various CLI tools, runtimes, and AI-agent tools respect these variables.
#
# Exception: the Claude desktop app starts a login shell to read the user's
# environment, marks it with CLAUDE_DESKTOP_RESOLVING_ENVIRONMENT, and hands
# the result to its claude sessions. claude turns off its feature flags, and
# Remote Control with them, when either opt-out is set, so that one shell
# leaves them empty. As in functions/claude.fish, the commands claude runs
# get the opt-out back through CLAUDE_CODE_SHELL_PREFIX.
if __fish_config_op_enabled (status basename) privacy
    if set -q CLAUDE_DESKTOP_RESOLVING_ENVIRONMENT
        # Empty, not erased: the app lays these over its own environment, so
        # an erased variable would let a value it inherited through.
        set -gx DO_NOT_TRACK ""
        set -gx DISABLE_TELEMETRY ""
        set -q CLAUDE_CODE_SHELL_PREFIX
        or set -gx CLAUDE_CODE_SHELL_PREFIX $__fish_config_dir/scripts/claude-shell-prefix
    else
        set -gx DO_NOT_TRACK 1
        set -gx DISABLE_TELEMETRY 1
    end
end

#   ─────────────────────────── Pager variables ────────────────────────────
# Overriding $PAGER and $EDITOR is opinionated (C3 overrides). $GPG_TTY shares
# this guard but is set in the interactive block below.
if __fish_config_op_enabled (status basename) pager-editor-gpg
    if type -q ov
        set -gx PAGER ov
    else if type -q less
        set -gx PAGER less
    end

    #   ─────────────────────────── Editor variables ───────────────────────────
    #   Set Editor variables with fallback to vi if nvim isn't available. This ensures that
    #   tools that rely on these variables (like git commit messages) will work out of the box,
    #   while still preferring nvim if it's installed.
    if type -q nvim
        set -gx NVIM_APPNAME nvim
        set -gx EDITOR (command -s nvim)
    else
        set -gx EDITOR (command -s vi)
    end
    # set -gx VISUAL $EDITOR # <- Use local.fish to set your preferred GUI editor.
    set -gx SUDO_EDITOR $EDITOR
end

#   ────────────────────────── Scrollback History ──────────────────────────
#   Optional fish-style source of truth (set -U via config-settings); exported
#   for the POSIX wrappers (paru/yay/tmux/zellij/_prune_terminal_logs) that read
#   them. We export the default unconditionally, then override from the universal
#   var only if set — deliberately NOT creating a global, which would shadow the
#   universal and stop live edits (config-settings → Paths) from taking effect.
set -gx SCROLLBACK_HISTORY_DIR "$HOME/.terminal_history"
set -q __fish_scrollback_history_dir
and set -gx SCROLLBACK_HISTORY_DIR $__fish_scrollback_history_dir

set -gx SCROLLBACK_HISTORY_MAX_FILES 100
set -q __fish_scrollback_history_max_files
and set -gx SCROLLBACK_HISTORY_MAX_FILES $__fish_scrollback_history_max_files
# Wire up a clean exit function that won't fire on background subshells
# Replacing the exit builtin is opinionated (C3 overrides); smart_exit also
# guards itself so a live toggle takes effect without restarting the shell.
if status is-interactive; and __fish_config_op_enabled (status basename) exit-wiring
    function exit --description 'Safe interactive exit'
        # If the smart_exit file exists in our function path, invoke it explicitly
        if functions -q smart_exit
            smart_exit $argv
        else
            # Absolute fallback to protect shell mechanics
            builtin exit $argv
        end
    end
end

#   ──────────────────────────── PATH variables ────────────────────────────
#   Adds common user bin directories to the PATH. The -mg --move option for cargo ensures that
#   the cargo bin directory is moved to the end of the PATH, which can help avoid conflicts
#   with system-installed Rust tools while still allowing user-installed cargo binaries to be found.
#   PATH setup is opinionated (C3 overrides)
if __fish_config_op_enabled (status basename) path-setup
    fish_add_path $HOME/.local/bin # Standard user-local executables (XDG spec)
    fish_add_path $HOME/.local/share/../bin # Alternative/legacy path for local user binaries
    fish_add_path $HOME/Applications # User-installed applications and standalone apps
    fish_add_path $HOME/scripts # Custom personal shell scripts and automation
    # An unset tool home means the tool uses its default one.
    set -q CARGO_HOME; or fish_add_path -mga $HOME/.cargo/bin
    fish_add_path -mga $CARGO_HOME/bin # Rust binaries and tools installed via Cargo
    set -q GOPATH; or fish_add_path -mga $HOME/go/bin
    fish_add_path -mga $GOPATH/bin # Go binaries and tools installed via Go modules
    set -q BUN_INSTALL; or fish_add_path $HOME/.bun/bin
    fish_add_path $BUN_INSTALL/bin # Bun runtime executables and globally installed packages
    set -q NPM_CONFIG_PREFIX; or fish_add_path $HOME/.npm-global/bin
    fish_add_path $XDG_DATA_HOME/npm-global/bin # Global Node.js/npm packages (XDG compliant location)
    fish_add_path $HOME/.lmstudio/bin # LM Studio CLI tools for local LLM management
    fish_add_path $HOME/.resend/bin # Resend email service CLI tools
    fish_add_path $HOME/.fzf/bin # Fuzzy Finder (fzf) core binary and helper scripts
end

#   ───────────────────────── CDPATH projects dir ──────────────────────────
# Allows cd-ing to directories within $HOME/projects or $HOME without needing to specify the full path.
# For example, if you have a project at $HOME/projects/myproject,
# you can simply run 'cd myproject' from anywhere and it will take you there.
# 'cd' command prioritizes directories in CDPATH, so if you have a directory with
# the same name in both $HOME/projects and $HOME, it will take you to the one in $HOME/projects first.
# Additionally, directories inside the CWD will still take precedence over CDPATH,
# so if you have a directory named 'myproject' in the current directory,
# running 'cd myproject' will take you there instead of $HOME/projects/myproject.
#
# It belongs to the interactive shell alone, so it is never exported: bash and
# sh scripts honour an inherited CDPATH too, and there `cd sub` prints a path
# and can land outside the current directory. Scripts also drop a value
# exported by a parent process.
# CDPATH injection is opinionated (C3 overrides)
if __fish_config_op_enabled (status basename) cdpath
    if status is-interactive
        set -gu CDPATH . $HOME/projects $HOME
    else if set -qg CDPATH
        set -eg CDPATH
    end
end

#   ──────────────────────────── Bootstrap Fisher ──────────────────────────
#   Fisher is bootstrapped automatically on first run via conf.d/first_run.fish

#   ─────────────────────── Visual/Interactive setup ───────────────────────
# Run only if we're in an interactive session (not a script or non-interactive shell)
if status is-interactive
    #   ────────────────────────────── Key bindings ────────────────────────────
    #   Helps ensure that key bindings are consistent with the Vi editing mode set below.
    #   This is optional but can improve the user experience for those who prefer Vi-style key bindings.
    #   Global Vi mode is opinionated (C3 overrides); without it fish keeps its
    #   default Emacs-style bindings.
    if __fish_config_op_enabled (status basename) vi-mode
        set -g fish_key_bindings fish_vi_key_bindings
    end

    #   ──────────────────────── Source FZF integration ────────────────────────
    #   Use fzf's own fish integration (fzf --fish, available since fzf 0.48),
    #   which is always version-matched to the installed binary. Older builds
    #   (e.g. Ubuntu 24.04, Debian 12) get no fzf key bindings, just a hint.
    #   Run `fzf-update` to install/upgrade fzf from git HEAD.
    #
    #   The generated init is cached (see __fish_init_cache), keyed on the
    #   fzf binary's path and mtime, which saves two forks per start. When
    #   the cache declines (opt-out, an fzf too old for --fish, a failing
    #   binary) the original version check and live `fzf --fish | source`
    #   below run unchanged.
    if type -q fzf
        if not __fish_init_cache fzf fzf --fish
            set -l _fzf_ver (fzf --version | string match -r '^(\d+)\.(\d+)')
            if test -n "$_fzf_ver[1]"; and test "$_fzf_ver[2]" -eq 0 -a "$_fzf_ver[3]" -lt 48
                echo (__fish_color yellow)"fzf $_fzf_ver[1] is older than 0.48: fzf key bindings are off. Run `fzf-update` to upgrade."(__fish_color normal) >&2
            else
                fzf --fish | source
            end
        end
    else
        #   conf.d/fzf.fish is managed by Fisher and may be restored on fisher
        #   update, so this is the reliable place to strip its bindings when
        #   fzf is not installed.
        functions -q _fzf_uninstall_bindings; and _fzf_uninstall_bindings
    end

    #   ──────────────────────────────── DirENV ────────────────────────────────
    # Tool to handle automatic environment loading in directories and their children
    # Use when children need to load venv as well.
    #
    # The Auto-Venv script above will ignore directories with a
    # .envrc file (direnv configuration) to prevent conflicts.
    #
    # The hook script is cached like fzf's (see __fish_init_cache); a
    # declined cache runs `direnv hook fish | source` exactly as before.
    if type -q direnv
        __fish_init_cache direnv direnv hook fish
        or direnv hook fish | source
    end

    #   ──────────────────────────── GPG variables ─────────────────────────────
    #   Helps ensure that GPG can prompt for passphrases correctly when invoked
    #   from the terminal. Only exported when there is a controlling tty:
    #   without one `tty` prints the literal "not a tty", which must never be
    #   exported to child processes (gpg/pinentry would try to use it).
    if __fish_config_op_enabled (status basename) pager-editor-gpg
        set -l _gpg_tty (tty 2>/dev/null)
        and set -gx GPG_TTY $_gpg_tty
    end

    #   Helps ensure that Claude Code's terminal output is clean and doesn't have flickering issues.
    #   Opinionated (C3 overrides: environment).
    if __fish_config_op_enabled (status basename) claude-no-flicker
        set -gx CLAUDE_CODE_NO_FLICKER 1
    end

    #   ╭────────────────────────────── OVERRIDES ─────────────────────────────╮
    #   │        Run these last so they can override any previous settings.    │
    #   │    This is useful for machine-specific behavior or configurations.   │
    #   ╰────────────────────────────── OVERRIDES ─────────────────────────────╯
    #
    # Resolve user-dots path. Customize via: set -U __fish_user_dots_path /your/path
    set -l __fish_user_dots_path (__fish_user_dots_dir)
    #   ────────────────────── user-dots convenience symlink ───────────────────
    #   Keep $__fish_config_dir/user-dots tracking the resolved path so it can be
    #   browsed from the fish config dir. Git-ignored. Controlled by the
    #   __fish_user_dots_symlink toggle (config-settings → Paths); creation is a
    #   C2 side-effect, removal-on-opt-out is honoured regardless. See the helper.
    __fish_user_dots_link

    #   ─────────────────────── Source machine-local config ────────────────────
    #   Sources local.fish if it exists. That file handles sourcing its own
    #   secrets.fish companion when needed.
    test -f "$__fish_user_dots_path/local.fish"; and source "$__fish_user_dots_path/local.fish"

    #   ─────────────────── C6: Greeting & First-Run UI override ───────────────
    # When the greeting category is disabled, stamp out any fish_greeting
    # function that distro configs set (e.g., CachyOS defines it as fastfetch).
    # This runs last inside the interactive block so our empty definition wins
    # over whatever cachyos-config.fish or vendor conf.d installed.
    if not __fish_config_op_enabled (status basename) greeting-stamp
        function fish_greeting
        end
    end
    #
    #    ╭──────────────────────────── END OVERRIDES ──────────────────────────╮
    #    │                        End of override section.                     │
    #    ╰──────────────────────────── END OVERRIDES ──────────────────────────╯
end

return # <-- Do not remove this line.
#  ╭──────────────────────────────── !!!NOTE!!! ───────────────────────────────╮
#  │    Tools like starship, zoxide, etc. append init lines below this point   │
#  │     via their setup commands. We manage these integrations through        │
#  │  conf.d/ instead, so we return here to prevent duplicate or conflicting   │
#  │                         inits from being executed.                        │
#  │                                                                           │
#  │            If a tool's shell integration appears to do nothing,           │
#  │         check whether its setup command appended an init line here,       │
#  │ then create a conf.d/<tool>.fish instead and place the init in that file. │
#  ╰───────────────────────────────────────────────────────────────────────────╯
