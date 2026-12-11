#!/usr/bin/env fish
# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# MODE: isolated
#
# The prompt's host icon: __fish_prompt_icon resolves it (override variable,
# then the host-icons.tsv table, then the distro, then the generic Linux
# icon), and data/starship.toml shows it through $STARSHIP_HOST_ICON instead
# of starship's os module.
#
# Hostname, os-release and the config directory come from the function's test
# overrides ($__fish_prompt_icon_host, $__fish_prompt_icon_os_release,
# $__fish_prompt_icon_config_dir), and both host-icons.tsv locations live in a
# mktemp sandbox, so the host running the suite never shows through.

source (realpath (dirname (status filename)))/lib.fish
set -p fish_function_path $repo_root/functions

set -g work (realpath (mktemp -d))
set -gx HOME $work/home
mkdir -p $HOME $work/dots $work/conf
set -g __fish_user_dots_path $work/dots
set -g __fish_prompt_icon_config_dir $work/conf
set -e __fish_host_icon
set -e TERMUX_VERSION

set -g release $work/os-release
set -g __fish_prompt_icon_os_release $release

set -g icon_linux \U000f033d
set -g icon_arch \U000f08c7
set -g icon_debian \U000f08da
set -g icon_ubuntu \U000f0548
set -g icon_fedora \U000f08db
set -g icon_suse 
set -g icon_rhel \U000f111b

# =============================================================================
# 1. Distro fallback
# =============================================================================
section "distro fallback"

set -g __fish_prompt_icon_host nomatch
printf '%s\n' 'NAME="CachyOS Linux"' 'ID=cachyos' 'ID_LIKE=arch' >$release
check "CachyOS gets the Arch icon" $icon_arch (__fish_prompt_icon)
printf '%s\n' 'ID=debian' >$release
check Debian $icon_debian (__fish_prompt_icon)
printf '%s\n' 'ID=ubuntu' 'ID_LIKE=debian' >$release
check "ID wins over ID_LIKE (Ubuntu, not Debian)" $icon_ubuntu (__fish_prompt_icon)
printf '%s\n' 'ID="opensuse-tumbleweed"' 'ID_LIKE="opensuse suse"' >$release
check "quoted opensuse-* ID gets the SUSE icon" $icon_suse (__fish_prompt_icon)
printf '%s\n' 'ID=pop' 'ID_LIKE="ubuntu debian"' >$release
check "unknown ID falls through to the first known ID_LIKE" $icon_ubuntu (__fish_prompt_icon)
printf '%s\n' "ID='rhel'" >$release
check "single-quoted rhel" $icon_rhel (__fish_prompt_icon)
printf '%s\n' 'ID=Fedora' >$release
check "IDs compare case-insensitively" $icon_fedora (__fish_prompt_icon)
printf '%s\n' 'ID=plan9' 'ID_LIKE=bell' >$release
check "unknown distro gets the generic Linux icon" $icon_linux (__fish_prompt_icon)
set -g __fish_prompt_icon_os_release $work/missing
check "no os-release gets the generic Linux icon" $icon_linux (__fish_prompt_icon)
set -g __fish_prompt_icon_os_release $release
__fish_prompt_icon >/dev/null
check "the fallback returns 0" 0 $status

# =============================================================================
# 2. host-icons.tsv
# =============================================================================
section host-icons.tsv

printf '%s\n' 'ID=debian' >$release
printf '%s\n' '# hostname  icon' '' 'atlas	A1' '  Hestia   H1  # trailing words are ignored' >$work/dots/host-icons.tsv
set -g __fish_prompt_icon_host atlas
check "user-dots table entry" A1 (__fish_prompt_icon)
set -g __fish_prompt_icon_host hestia
check "space-separated, indented, case-insensitive key" H1 (__fish_prompt_icon)
set -g __fish_prompt_icon_host ATLAS.example.net
check "an FQDN hostname matches its short name" A1 (__fish_prompt_icon)
set -g __fish_prompt_icon_host '#'
check "comment lines never match" $icon_debian (__fish_prompt_icon)

printf '%s\n' 'iolaus	I1' 'atlas	CONF' >$work/conf/host-icons.tsv
set -g __fish_prompt_icon_host iolaus
check "config-dir table when user-dots has no entry" I1 (__fish_prompt_icon)
set -g __fish_prompt_icon_host atlas
check "user-dots table wins over the config-dir one" A1 (__fish_prompt_icon)
rm $work/dots/host-icons.tsv
check "config-dir table alone" CONF (__fish_prompt_icon)
set -g __fish_prompt_icon_host talos
check "no entry falls back to the distro" $icon_debian (__fish_prompt_icon)

printf '%s\n' talos >>$work/conf/host-icons.tsv
check "a hostname with no icon is skipped" $icon_debian (__fish_prompt_icon)

# =============================================================================
# 3. $__fish_host_icon override
# =============================================================================
section "__fish_host_icon override"

set -g __fish_prompt_icon_host atlas
set -g __fish_host_icon OVR
check "the override wins over the table" OVR (__fish_prompt_icon)
set -g __fish_host_icon ''
check "an empty override is ignored" CONF (__fish_prompt_icon)
set -e __fish_host_icon

# =============================================================================
# 4. data/starship.toml
# =============================================================================
section data/starship.toml

set -l toml (string collect <$repo_root/data/starship.toml)
check "format shows the env_var module" true (string match -q '*${env_var.STARSHIP_HOST_ICON}*' -- $toml; and echo true; or echo false)
check "format no longer shows the os module" false (string match -qr '(?m)^\$os\\\\$' -- $toml; and echo true; or echo false)
check "other shells get the generic Linux icon" true (string match -q "*default = \"$icon_linux\"*" -- $toml; and echo true; or echo false)

if type -q starship
    set -l printed (env STARSHIP_CONFIG=$repo_root/data/starship.toml starship print-config env_var 2>/dev/null | string collect)
    check "starship parses the env_var block" true (string match -q '*STARSHIP_HOST_ICON*' -- $printed; and echo true; or echo false)
end

command rm -rf $work
report
