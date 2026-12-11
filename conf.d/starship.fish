# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# COMPONENT
#   overrides/prompt

#
# Defines fish_prompt only when starship is installed.
# Without starship, fish's built-in prompt already emits OSC 133;A
# on the prompt line itself, so no wrapper is needed.

# Defines fish_prompt; no script renders a prompt. Checked before the
# op-guard so the builtin short-circuits ahead of three function autoloads.
status is-interactive; or return

# Replacing the prompt is opinionated (C3 overrides)
__fish_config_op_enabled (status basename); or return

type -q starship; or return

function fish_prompt
    set -l last_status $status

    # Blank line between output and next prompt, skipped at the top of a cleared screen
    if not test "$fish_private_mode" = true; and test (commandline) = ""
        echo
    end

    # OSC 133;A here (after the blank line) puts the marker on the prompt line itself,
    # not the blank line — required for ov's section-delimiter to pin the right line.
    printf "\x1b]133;A\x07"

    # Host icon for ${env_var.STARSHIP_HOST_ICON} (__fish_prompt_icon).
    # Resolved here, not at source time, because user-dots machine files
    # load after conf.d and may set $__fish_host_icon.
    if not set -q __fish_prompt_icon_done
        set -gx STARSHIP_HOST_ICON (__fish_prompt_icon)
        set -g __fish_prompt_icon_done 1
    end

    set -g STARSHIP_CMD_STATUS $last_status
    command starship prompt --status=$last_status --pipestatus=$pipestatus --jobs=(count (jobs -p))

    printf "\x1b]133;B\x07"
end

# A new or erased $__fish_host_icon (set -U on one machine) shows on the
# next prompt, without a new shell.
function __fish_prompt_icon_changed --on-variable __fish_host_icon
    set -e __fish_prompt_icon_done
end
