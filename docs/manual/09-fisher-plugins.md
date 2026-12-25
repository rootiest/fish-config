---
title: Fisher Plugins
manTitle: 9. FISHER PLUGINS
sidebar:
  order: 13
helpKeywords:
- plugins
- fisher
---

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

Sponge removes failed commands from history and, via conf.d/sponge_privacy.fish,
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
On the first prompt, after secrets.fish has loaded, the literal values of
all exported variables whose names suggest credentials (TOKEN, PASSWORD,
SECRET, API_KEY, etc.) are collected, regex-escaped, and added as a
session-scoped overlay.  Because globals shadow universals in Fish, the
combined list is what sponge sees.  Every element of a list-valued variable
is collected.  Values of 8 characters or fewer, and values that are an
existing file or directory path, are skipped; a password that merely starts
with / or ~ is still collected.  Rotating a token takes effect on the next
login automatically.

Layer 3 — Per-command filter (sponge_filter_secrets):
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
so ACME_API also covers ACME_API_KEY. (The match uses `--entire` to return the
full variable name, so partial-name tokens dereference the right value.)

The `config-settings` Sponge page also surfaces sponge's own tuning variables —
sponge_delay, sponge_successful_exit_codes, sponge_purge_only_on_exit, and
sponge_allow_previously_successful — so they can be changed without typing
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
4. Review the upstream diff between the old and new tag before accepting it:
   these plugins run in every interactive shell.
5. Apply it with `fisher update` and open a fresh shell. Changing a pin makes
   Fisher treat the new `owner/repo@tag` as a different plugin, so it installs
   the new one and removes the old one.
6. Test: `fish tests/run-tests.fish` must exit 0. For sponge, also confirm
   that a failing command is dropped from history and that a command carrying
   a secret is not recorded.

---
