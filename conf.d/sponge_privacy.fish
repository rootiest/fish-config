# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

#          ╭──────────────────────────────────────────────────────────╮
#          │             Sponge Privacy Pattern Registration          │
#          ╰──────────────────────────────────────────────────────────╯
#
# Two-layer approach to keeping credentials out of shell history:
#
#   Layer 1 — Static patterns (registered as universal, persistent):
#     Covers structural signatures: auth flags, env var assignments,
#     credential-bearing URLs, Authorization headers, sshpass, etc.
#     Patterns are added idempotently; user additions are preserved.
#
#   Layer 2 — Dynamic secret values (registered as session globals):
#     On the first prompt (after secrets.fish has loaded), reads the
#     literal values of all exported variables whose names indicate
#     credentials (TOKEN, PASSWORD, SECRET, KEY, etc.) and adds them
#     as a session-scoped pattern overlay.  Refreshes automatically
#     each login, so rotated tokens never leave stale patterns behind.
#
#   Layer 3 — Per-command filter (sponge_filter_secrets):
#     Catches mid-session variables set after login — e.g. a token
#     exported interactively or sourced from a project .env file.
#
# To add your own persistent patterns:
#   set -U -a sponge_regex_patterns 'your-regex-here'

if not status is-interactive
    return
end

# Only register if sponge is loaded
if not set -q sponge_version
    # Say so when sponge is expected (listed in fish_plugins) but missing, e.g.
    # after a failed first-run Fisher bootstrap: otherwise every privacy layer
    # below is silently inactive.
    if test -f $__fish_config_dir/fish_plugins
        and string match -q '*meaningful-ooo/sponge*' <$__fish_config_dir/fish_plugins
        echo "fish-config: sponge is not installed; history secret filtering is inactive (run 'fisher update')." >&2
    end
    return
end

#   ──────────────────── Attach sponge's event handlers ────────────────────

# An event handler in functions/ only starts listening once it is loaded.
# sponge loads its four with a single `functions --query a b c d`, which on
# fish >= 4.10 stops at the first one it finds. Querying them one at a time
# loads every handler on every fish version.
for _handler in _sponge_on_prompt _sponge_on_preexec _sponge_on_postexec _sponge_on_exit
    functions --query $_handler
end

#   ──────────────────── Layer 1: Static patterns ────────────────────

set -l _privacy_patterns

# Common auth flags with values: --password x, --token x, --passphrase x, --api-key x
# Use \- to avoid the pattern string starting with --, which string match
# would misinterpret as an unknown option flag.
set -a _privacy_patterns '\-\-(?:password|passwd|passphrase|token|secret|api[-_]key)(?:\s+|=)\S+'

# Inline env var assignments with sensitive names: GITHUB_TOKEN=xxx, MY_API_KEY=abc
set -a _privacy_patterns '(?i)\b[A-Z][A-Z0-9_]*(?:PASSWORD|PASSWD|SECRET|TOKEN|API_KEY|PRIVATE_KEY|ACCESS_KEY|AUTH_KEY|CREDENTIAL)[A-Z0-9_]*=\S+'

# Fish set with sensitive variable names: set -gx GITHUB_TOKEN xxx, set -U MY_SECRET yyy
set -a _privacy_patterns '(?i)set\s+-\S+\s+\S*(?:password|passwd|token|secret|api.?key|private.?key|access.?key|credential)\S*\s+\S+'

# URLs with embedded credentials: https://user:password@host
set -a _privacy_patterns 'https?://[^:@\s]+:[^@\s]+@'

# Token-only URL userinfo: https://TOKEN@host (16+ chars, so that a plain
# https://user@host is kept)
set -a _privacy_patterns 'https?://[^:@\s/]{16,}@'

# HTTP credential headers, any case, in curl, wget and httpie (http/https):
#   curl -H "Authorization: Bearer xxx"
#   wget --header='Authorization: Bearer xxx'
#   http example.com Authorization:'Bearer xxx' X-API-Key:xxx
# `https?\s` needs whitespace after the command word, so a bare URL such as
# https://example.com never matches.
set -a _privacy_patterns '(?i)\b(?:curl|wget|https?)\s.*(?:authorization|x-api-key|x-auth-token):'

# API-key style headers: X-API-Key: xxx, X-Auth-Token: xxx
set -a _privacy_patterns '(?i)\bx-(?:api-key|auth-token|access-token|amz-security-token)\s*:'

# Basic auth flags: curl -u user:pass, wget --user user --password pass
set -a _privacy_patterns '(?:curl|wget)\s.*(?:-u|--user)\s+\S+:\S+'

# sshpass — exposes credentials as a CLI argument by design
set -a _privacy_patterns '\bsshpass\b'

# Docker login with inline password
set -a _privacy_patterns 'docker\s+login\s.*(?:-p|--password)\s+\S+'

# openssl passphrase arguments: -passin pass:xxx, -passout env:VAR
set -a _privacy_patterns 'openssl\s.*-pass(?:in|out)\s+\S+'

# Stored patterns are repaired or pruned on load:
#   - a leading `-` is escaped as `\-`. sponge_filter_matched passes the
#     pattern to `string match` before its own `--` sentinel, so a pattern
#     such as `-p\s+\S+` is parsed as an option: the match errors and the
#     command stays in history. `\-` matches the same literal dash. This also
#     turns the pre-13eb93c `--(?:password|...)` form into the current
#     `\-\-(?:password|...)` one, so the registration below doesn't add it twice.
#   - retired patterns: earlier versions registered these, a later version
#     replaced them. Exact-string match only. Append here whenever a pattern
#     in the list above is changed or dropped.
# User-added patterns are otherwise never touched. A dash-led pattern added
# mid-session is repaired when the next shell starts.
set -l _retired_patterns \
    'curl\s.*[Aa]uthorization:' \
    '(?i)curl\s.*authorization:'
# The list is rebuilt and reassigned (only when something changed) rather
# than edited by index: `set -Ue name[N]` silently does nothing on a universal
# variable.
set -l _kept_patterns
for _pattern in $sponge_regex_patterns
    contains -- "$_pattern" $_retired_patterns; and continue
    # \G anchors each match to the end of the previous one, so only the
    # leading run of dashes is escaped.
    set -a _kept_patterns (string replace --regex --all -- '\G-' '\\\\-' $_pattern)
end
if test "$_kept_patterns" != "$sponge_regex_patterns"
    or test (count $_kept_patterns) -ne (count $sponge_regex_patterns)
    set -U sponge_regex_patterns $_kept_patterns
end

# Idempotent registration into universal sponge_regex_patterns
for _pattern in $_privacy_patterns
    if not contains -- $_pattern $sponge_regex_patterns
        set -U -a sponge_regex_patterns $_pattern
    end
end

#   ──────────── Layer 2: Dynamic secret values (session globals) ────────────

# Runs once on the first prompt — by which point config.fish and secrets.fish
# have fully loaded, so all secret env vars are in scope.
# Builds a session-scoped global that combines the universal static patterns
# with the literal values of any credential-holding env vars.  Globals shadow
# universals in Fish, so the combined list is what sponge sees for this session.
function __sponge_register_secret_values --on-event fish_prompt
    functions --erase __sponge_register_secret_values # run exactly once

    set -l secret_values

    # Name pattern shared with sponge_filter_secrets: built-in tokens plus any
    # user-supplied extras from __fish_sponge_extra_sensitive (set via
    # config-settings → Sponge page).
    set -l _sensitive_re (__fish_sponge_sensitive_pattern)

    # --entire returns the full matching variable NAME (e.g. GITHUB_TOKEN), not
    # just the matched token substring (TOKEN) — required so $$var below
    # dereferences the real variable instead of an unset partial name.
    set -l sensitive_vars (set --names --export | string match --regex --entire -- \
        $_sensitive_re)

    for var in $sensitive_vars
        # Register every element: `$$var[1]` would index the inner name, not
        # the dereferenced list. An unset or empty variable loops zero times.
        for value in $$var
            test (string length -- $value) -gt 8; or continue
            # Skip values that are an existing file or directory (leading ~/
            # expanded); a mere leading / or ~ does not make a credential a path.
            test -e (string replace --regex -- '^~(?=/)' $HOME $value); and continue
            set -a secret_values (string escape --style=regex -- $value)
        end
    end

    if test (count $secret_values) -gt 0
        # Merge static universals + dynamic values into a session global
        set -g sponge_regex_patterns $sponge_regex_patterns $secret_values
    end
end

#   ──────────── Layer 3: Mid-session filter (sponge_filter_secrets) ─────────

# Catches credentials in variables exported after login (e.g. project .env files).
# Only register if not already in sponge_filters.
if functions --query sponge_filter_secrets
    if not contains -- sponge_filter_secrets $sponge_filters
        set -U -a sponge_filters sponge_filter_secrets
    end
end
