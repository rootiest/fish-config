# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# SYNOPSIS
#   __fish_prompt_icon
#
# DESCRIPTION
#   Prints the icon the Starship prompt shows for this host. The first of
#   these that applies wins:
#
#   1. $__fish_host_icon, in any scope, when it is not empty: set -U on one
#      machine, or set -g in a user-dots machine file.
#   2. This host's entry in host-icons.tsv, looked up first in the user-dots
#      fish directory, then in the fish config directory (git-ignored there).
#      One host per line, the hostname then the icon, separated by tabs or
#      spaces; lines starting with # are comments. Hostnames compare
#      case-insensitively, and an FQDN also matches its short name.
#   3. The distro's icon, from ID, then each ID_LIKE, in os-release (Termux
#      and macOS are detected without one).
#   4. The generic Linux icon.
#
#   The table lives outside the repository so host names stay private. The
#   distro icons are the ones data/starship.toml used to carry in
#   [os.symbols]; the prompt now takes its icon from fish, through
#   $STARSHIP_HOST_ICON, which conf.d/starship.fish exports on the first
#   prompt.
#
#   $__fish_prompt_icon_host, $__fish_prompt_icon_os_release and
#   $__fish_prompt_icon_config_dir replace the hostname, the os-release path
#   and the fish config directory (for tests).
#
# DEPENDENCIES
#   __fish_user_dots_dir
#
# EXIT STATUS
#   0  Always
#
# RETURNS
#   The icon, on one line.
#
# EXAMPLE
#   set -gx STARSHIP_HOST_ICON (__fish_prompt_icon)
function __fish_prompt_icon --description 'Print the prompt icon for this host'
    if test -n "$__fish_host_icon[1]"
        printf '%s\n' $__fish_host_icon[1]
        return 0
    end

    #   ─────────────────────────── host-icons.tsv ───────────────────────────
    set -l host $hostname
    set -q __fish_prompt_icon_host; and set host $__fish_prompt_icon_host
    set host (string lower -- $host)
    set -l short (string split -m1 -f1 . -- $host)
    set -l conf_dir $__fish_config_dir
    set -q __fish_prompt_icon_config_dir; and set conf_dir $__fish_prompt_icon_config_dir

    for table in (__fish_user_dots_dir)/host-icons.tsv $conf_dir/host-icons.tsv
        test -r $table; or continue
        for line in (string match -rv '^\s*(#|$)' <$table)
            set -l fields (string match -r --groups-only '^\s*(\S+)\s+(\S+)' -- $line)
            set -q fields[2]; or continue
            set -l key (string lower -- $fields[1])
            if test "$key" = "$host"; or test "$key" = "$short"
                printf '%s\n' $fields[2]
                return 0
            end
        end
    end

    #   ─────────────────────────────── Distro ───────────────────────────────
    set -l release /etc/os-release
    set -q __fish_prompt_icon_os_release; and set release $__fish_prompt_icon_os_release

    set -l ids
    if set -q TERMUX_VERSION
        set ids android
    else if test -r "$release"
        set -a ids (string match -r --groups-only '^ID=["\']?([^"\'\s]*)' <$release)
        set -a ids (string match -r --groups-only '^ID_LIKE=["\']?([^"\']*)' <$release | string split -n ' ')
    else if test "$(command uname 2>/dev/null)" = Darwin
        set ids macos
    end

    for id in (string lower -- $ids)
        set -l icon
        switch $id
            case arch archarm artix cachyos
                set icon \U000f08c7
            case ubuntu
                set icon \U000f0548
            case debian
                set icon \U000f08da
            case fedora
                set icon \U000f08db
            case rhel
                set icon \U000f111b
            case centos
                set icon 
            case 'opensuse*' sles suse
                set icon 
            case linuxmint
                set icon \U000f08ed
            case 'manjaro*'
                set icon 
            case raspbian
                set icon \U000f043f
            case gentoo
                set icon \U000f08e8
            case alpine
                set icon 
            case amzn
                set icon 
            case aosc
                set icon 
            case android
                set icon 
            case macos
                set icon \U000f0035
        end
        if set -q icon[1]
            printf '%s\n' $icon
            return 0
        end
    end

    printf '%s\n' \U000f033d
    return 0
end
