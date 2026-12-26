# Contributing to fish-config

This is a personal dotfiles repo, but it's run with practices meant to scale
to a team of contributors, not just one person's solo habits. This document
formalizes those practices so they live somewhere durable instead of only in
commit history and conversation memory. It will grow as the project does —
treat it as a living document, not a final word.

## Table of Contents

- [Getting Started](#getting-started)
- [Issues](#issues)
- [Branching & Pull Requests](#branching--pull-requests)
- [Labels](#labels)
- [Commit Conventions](#commit-conventions)
- [Fish Coding Standards](#fish-coding-standards)
- [Opinionated Components](#opinionated-components)
- [Documentation Pipeline](#documentation-pipeline)
- [Testing](#testing)
- [Secrets & Machine-Specific Config](#secrets--machine-specific-config)
- [License](#license)

---

## Getting Started

You'll need [fish 4.x](https://fishshell.com/). Clone the repo and run the
test suite to confirm your environment is sane:

```fish
fish tests/run-tests.fish
```

If you're touching anything under `docs/manual/`, you'll also want `pandoc`,
`python3-yaml`, and Node 24+ to exercise the full doc-build pipeline locally
(see [Documentation Pipeline](#documentation-pipeline)) — otherwise CI will
catch problems on push.

**Working with an AI coding agent?** `AGENTS.md` at the root (plus the
scoped `functions/AGENTS.md` and `docs/AGENTS.md`) condenses these rules for
agents; this document stays the authority. Put your own, personal agent
instructions in `AGENTS.local.md`: it is gitignored, and `AGENTS.md` tells
agents to read it when it exists.

**Point your clone at the tracked git hooks.** `.githooks/pre-push` rejects a
push carrying an unsigned or bad-signature commit — GUI git clients (Gittyup
included) commonly commit via libgit2 and skip `commit.gpgsign` silently.
This isn't wired up automatically (most users of this config never push to
this repo), so opt in once per clone:

```fish
git config core.hooksPath .githooks
```

Bypass a specific push with `git push --no-verify` if you have a genuine
reason to. See [Secrets & Machine-Specific
Config](#secrets--machine-specific-config) if you'd rather set this from
your own `local.fish` than type it by hand.

## Issues

Issues live on the Gitea repo. Three templates cover the common cases, each
pre-applying its `Kind/` label; blank issues stay enabled for everything else
— a chore, a refactor, a question, a tracking issue.

| Template | Format | Use it for | Applies |
|---|---|---|---|
| **Bug report** | web form | Something is broken or behaves unexpectedly | `Kind/Bug` |
| **Feature or enhancement request** | markdown | New functionality, or an improvement to what exists | `Kind/Feature` |
| **Documentation issue** | markdown | The manual, man page, `config-help`, or docs site is wrong, missing, or unclear | `Kind/Documentation` |

They live in `.github/ISSUE_TEMPLATE/`, next to the PR template, so the
GitHub mirror offers the same set. The bug report is a Gitea *issue form* —
a real web form with required fields — because a bug report missing its
version, reproduction, or full error text can't be acted on, and a form
refuses to submit without them. The other two are markdown templates in the
same comment-guided style as `.github/PULL_REQUEST_TEMPLATE.md`, since what
they ask for is open-ended prose that structure would only get in the way of.

GitHub reads these same files on the mirror, and its schema differs from
Gitea's in two places, so both are pinned to the spelling that works on both
and each file says so in a comment: the chooser config must be `config.yml`
(GitHub ignores `config.yaml`), and `bug.yml` declares `description:` rather
than `about:` (GitHub requires it; Gitea accepts it as an alias). The two
markdown templates keep `about:`, which is correct for their format on both.

### Issue titles

**Issue titles are plain descriptions of the problem, not Conventional
Commits subjects.**

```text
mv clobbers a symlink when the target exists            ← yes
fix(mv): prompt before replacing an existing symlink    ← no
```

An issue states a problem; a commit states a change. The type and scope that
`fix(mv):` would carry are already on the issue as its `Kind/` and `Area/`
labels, and the conventional subject belongs on the PR that closes it, where
it becomes the commit message. Writing the fix into the title also presumes
one, which is the wrong end to start from for anything still being diagnosed.

### What an issue owes

- **A bug** needs a reproduction someone else can paste and run, starting
  from a fresh shell, plus the complete error output. A stale function
  definition in a long-lived session is the most common false alarm, so
  confirm it survives `exec fish` first. `Status/Need More Info` is where
  reports without a reproduction end up.
- **A feature** needs `## Acceptance criteria` — the checkbox list of what
  must be true for the issue to close. It is the issue-side counterpart to a
  PR's `## Verification`: a definition of done agreed before the work starts
  rather than argued about after, and the PR's checks usually grow out of it.
- **A docs issue** needs to name the `docs/manual/**` source, not just the
  page where the problem showed up. `docs/fish-config.md` and
  `docs/fish-config.1` are generated, and a fix applied there is overwritten
  by the next CI run — see [Documentation
  Pipeline](#documentation-pipeline).

### Triage

Reporters aren't expected to label anything. Contributors without push access
can't, and the templates apply the `Kind/` label by themselves; the rest is
the maintainer's job when the issue is triaged — add the `Area/` label (the
bug form's **Area** dropdown is how a reporter tells you, since no forge can
map a form field to a label), set a `Priority/` if it isn't ordinary, and
apply `Reviewed/Confirmed` once a bug actually reproduces. See
[Labels](#labels).

When a PR resolves an issue it closes it with a trailing `Closes #N` line —
see [Pull request descriptions](#pull-request-descriptions).

## Branching & Pull Requests

**If you don't have push access to this repo**, fork it and open your PR
from a branch on your fork back to `main` here — everything below about
branch naming and commit hygiene still applies, it just happens on your
fork instead of a branch of this repo directly. The rest of this section
assumes you *do* have push access (maintainers, regular contributors).

- **Branch off `main` before starting work.** Don't accumulate uncommitted
  changes directly on `main`. (If you already started editing before
  branching, that's fine — create the branch now, before your first commit;
  branching doesn't touch the working tree.)
- **Merge target is `main`, via PR.** Contributors open the PR; the repo
  owner merges it. Don't merge your own PR.
- **Label every PR.** At minimum one `Kind/` and one `Area/`, same as an
  issue — see [Labels](#labels). If you can't set labels, say what the
  change is in the description and a maintainer applies them.
- **Don't merge until the `## Verification` checklist is fully checked.**
  Unchecked boxes are outstanding manual checks, not decoration. See
  [Pull request descriptions](#pull-request-descriptions) below.
- **Prefix in-progress PRs with `WIP:`.** If the branch still has code
  changes coming, open it as `WIP: type(scope): description`. Gitea
  recognizes the prefix, flags the PR as a draft, and refuses to merge it
  until the prefix is removed; drop it once the branch is complete.

  `WIP:` signals **more changes are coming** — not "done but unverified".
  A finished branch waiting on manual checks is an ordinary PR whose
  `## Verification` boxes aren't all ticked yet; that's already the merge
  gate above and doesn't need the prefix. The two are independent: a PR
  can be WIP with everything ticked, or complete with checks outstanding.
- **Keep feature branches focused.** If you stumble onto something unrelated
  to your current task while working (a pre-existing bug, a stray cleanup),
  don't fold it into the same commit or PR. Handle it with one of these,
  in order of preference:
  1. **Separate branch, separate PR, merged to `main` independently.** The
     default for anything that doesn't overlap the code your current branch
     touches. The two PRs review and merge independently, in either order.
  2. **Separate branch and PR, then sync `main` back into your feature
     branch** once it merges. Use this only when the unrelated fix actually
     touches the same file/function as your feature branch, or your feature
     branch depends on the corrected behavior to work or test correctly.
  3. **Commit directly to `main`.** Reserved for changes too small to
     justify a branch, or genuinely urgent fixes. **Always ask for explicit
     approval before doing this** — there's no standing exception, no matter
     how trivial the change looks.

### Branch protection on `main`

Gitea enforces these rules server-side — not just convention, so violating
one is a hard rejection, not a review comment:

- **No direct push**, except an allowlist: the repo owner and
  `fishconfig-bot` (the docs-regen commit CI makes on every push — see
  [Documentation Pipeline](#documentation-pipeline)). Everyone else merges
  through a PR, which is what [the bullets above](#branching--pull-requests)
  already describe.
- **Force-push is disabled outright** — no allowlist exception.
- **Signed commits are required.** An unsigned or bad-signature commit is
  rejected at push time, which is what the tracked `pre-push` hook in
  [Getting Started](#getting-started) catches locally before you find out
  the hard way from Gitea.
- **`CI / test (pull_request)` must pass** before a PR can merge.
- **A PR with changes requested by a reviewer can't merge** until that's
  resolved, even with enough approvals otherwise.
- **A PR does not need to be up to date with `main`** to merge: its own
  `CI / test (pull_request)` run is what gates it. When several PRs merge
  back to back, `main`'s run on the last merge commit is the check that
  they work together (see [docs/ship-it.md](docs/ship-it.md)). A stacked
  PR still merges after the one it was based on, retargeted onto `main`.
- The repo owner is on the bypass allowlist and can override the above when
  there's a genuine reason to (the emergency valve for [item 3 of keeping
  feature branches focused](#branching--pull-requests)) — this is the
  exception, not a way to routinely skip review.

### Pull request descriptions

Fill in `.github/PULL_REQUEST_TEMPLATE.md` — Gitea pre-loads it into the
description box when you open a PR. Every PR carries, in this order:

- **`## Summary`** — what changed and why, as a short paragraph, 2-5
  bullets, or both. Name concrete paths and identifiers in backticks, and
  explain the reasoning rather than restating the diff.
- **Optional `##` sections** — add what the change actually needs
  (`Root cause`, `Why`, `How it works`, `Behavior`, `Docs`, `Notes`,
  `Scope note`, `Opinionated guard (C1-C6)`), and skip them entirely for a
  straightforward change. A breaking change (title ending in `!` before
  the colon) must include `## ⚠️ Breaking Change` with the migration path.
- **`## Verification`** — always last. Every check this change needs, as a
  checkbox list, each with the exact command and its expected result.
  A **checked** box means verified, whether programmatically (test suite,
  linter, docs verifier, CI) or by hand; check those off before opening the
  PR. An **unchecked** box is an outstanding manual check the reviewer
  still has to perform — leave anything you couldn't verify yourself
  unchecked rather than dropping it.

  **This list is the merge gate: a PR isn't merged until every box is
  checked.** Only list checks that can actually be resolved — one nobody
  can run blocks the PR indefinitely. Put genuinely unverifiable caveats,
  assumptions, and known limitations in `## Notes` instead, where they
  inform the review without gating it.

When a PR resolves a tracked issue, close it with a trailing `Closes #42`
line at the end of `## Summary` — not at the very bottom of the body, since
`## Verification` is always last. `Fixes #N` and `Resolves #N` behave
identically. Repeat the keyword for each issue (`Closes #42, closes #43`); a
bare `#43` is only a link and won't close anything. To point at a related
issue that should stay open, drop the keyword and use `Refs #42`. Leave the
line out entirely when no issue is involved.

## Labels

**Every issue and every pull request carries exactly one `Kind/` label and at
least one `Area/` label.** Everything else is optional, and most of it is
applied by a maintainer at triage rather than by whoever opened the thing.

Labels are scoped: the `Group/Name` form renders as a two-tone chip in Gitea,
and for the three *exclusive* groups below Gitea enforces one-at-a-time by
swapping the old label out when you apply a new one.

### `Kind/` — what this is

Required, and by convention exactly one. Gitea doesn't enforce one-of here,
so pick the dominant character of the change instead of stacking two.

| Label | For |
|---|---|
| `Kind/Bug` | Something is not working |
| `Kind/Feature` | New functionality |
| `Kind/Enhancement` | Improves functionality that already exists |
| `Kind/Documentation` | Documentation changes |
| `Kind/Testing` | The test suite itself |
| `Kind/Refactor` | Restructures code without changing behavior |
| `Kind/Chore` | Tooling, dependencies, housekeeping |
| `Kind/Performance` | Makes existing behavior faster or lighter |
| `Kind/Security` | A security issue |

These deliberately mirror the Conventional Commits types in [Commit
Conventions](#commit-conventions), so a PR's label and its title agree:
`fix` → `Kind/Bug`, `feat` → `Kind/Feature` or `Kind/Enhancement`, `docs` →
`Kind/Documentation`, `test` → `Kind/Testing`, `refactor` →
`Kind/Refactor`, `chore` → `Kind/Chore`, `perf` → `Kind/Performance`.

### `Area/` — what it touches

Required, and non-exclusive on purpose: a change that adds a function, its
completions, and a manual entry gets all three.

| Label | Covers |
|---|---|
| `Area/Functions` | `functions/` |
| `Area/Completions` | `completions/` |
| `Area/Config` | `config.fish`, `conf.d/` — startup and environment |
| `Area/Docs` | `docs/manual/` and the generated manual, man page, and site |
| `Area/Tests` | `tests/` |
| `Area/CI` | `.github/workflows/` and repository automation |
| `Area/Prompt & Theme` | `themes/` and prompt appearance |
| `Area/Components` | The opinionated-component system (C1-C6) |
| `Area/Scripts` | `scripts/` |

`Area/` is what makes the tracker searchable: it answers "what's still
outstanding in the docs pipeline?" in a way `Kind/` never can. Two edges
worth naming — `Area/Docs` covers the documentation *and its pipeline*, so
`README.md` and this file count even though they sit outside `docs/`; and
`Area/Components` is for the C1-C6 machinery itself, not for every function
that happens to carry a `# COMPONENT` header.

### `Compat/Breaking`

Applied to **any PR whose title carries `!` before the colon**, and to any
issue proposing a change that would. It travels with the `## ⚠️ Breaking
Change` section that such a PR must already include — see [Pull request
descriptions](#pull-request-descriptions).

### `Priority/` — exclusive, maintainer-applied

`Priority/Critical`, `Priority/High`, `Priority/Medium`, `Priority/Low`.

**No priority label means ordinary priority.** Labeling everything defeats
the point, so leave it off unless the item is genuinely more or less urgent
than the rest of the queue.

### `Reviewed/` — exclusive, maintainer-applied

`Reviewed/Confirmed` goes on a bug that has actually been reproduced —
that's the signal separating a report from a known defect.
`Reviewed/Duplicate`, `Reviewed/Invalid`, and `Reviewed/Won't Fix` accompany
closing an issue, always with a comment saying why; a close with only a
label on it is not an explanation.

### `Status/` — exclusive, maintainer-applied

`Status/Blocked`, `Status/Need More Info`, `Status/Abandoned`. These describe
the item's current state, so remove one as soon as it stops being true — a
stale `Status/Need More Info` on an issue that got its answer is worse than
no label, because it reads as still waiting.

### `good first issue` and `help wanted`

Invitations to contributors, applied by a maintainer. Both are deliberately
**unscoped**: they'd be a natural fit under `Status/`, but that group is
exclusive, and an issue is quite often both blocked on something *and* open
for someone to pick up. Keeping them outside the group lets them coexist
with a real status.

Use `good first issue` for work that is genuinely self-contained — a clear
acceptance criterion, one or two files, no need to understand the
opinionated-component system first.

### The GitHub mirror

The repo is mirrored to
[github.com/rootiest/fish-config](https://github.com/rootiest/fish-config),
and **the mirror carries the same labels, by the same names**. That isn't
cosmetic: GitHub reads the same `.github/ISSUE_TEMPLATE/` files, and a
`labels:` entry naming a label that doesn't exist on that side is silently
dropped rather than reported.

Mirroring copies files, not repository settings, so labels don't travel with
a push. **`.github/workflows/sync-labels.yml` closes that gap**: it runs
`scripts/sync-labels.py` on a daily schedule, and again whenever the script
itself changes, to make GitHub match Gitea. Manage labels here, in the Gitea
UI, and the mirror catches up within a day — or dispatch the workflow by
hand for it to happen now. Nothing needs doing on the GitHub side.

The sync creates what's missing and corrects color or description drift,
and it deletes an extra label on the mirror **only when no issue or PR there
carries it**; one that's in use is reported with its count and left for a
human to decide about. Run the script with `--dry-run` to see the plan
without changing anything, or `--self-test` to check its diff logic offline
— both are useful before editing it. Because labels are matched by name,
renaming one on Gitea reads as a delete plus a create: the new name appears
on the mirror, and the old one is pruned only if it's unused.

The workflow needs a GitHub token in this repo's Actions secrets as
`GH_MIRROR_TOKEN`, scoped to the mirror with **Issues: read and write**
(GitHub files labels under Issues) and **Pull requests: read** (so the
in-use check sees labels on PRs). The job fails with an explicit message if
it's missing rather than quietly doing nothing.

One behavioral difference to keep in mind: **GitHub has no exclusive
labels.** Gitea enforces one-at-a-time on `Priority/`, `Reviewed/`, and
`Status/` by swapping the old label out; on the mirror those are ordinary
labels and nothing stops two of a group coexisting, so there the one-of rule
holds by convention alone.

Issues and pull requests belong on the canonical Gitea repo — the template
chooser links there first, on both sides. The mirror's tracker stays open so
that a report which lands there anyway isn't lost, not because it's a second
supported front door.

## Commit Conventions

Commit subjects follow [Conventional Commits](https://www.conventionalcommits.org/):

```
type(scope): description
```

Types currently in use in this repo: `feat`, `fix`, `docs`, `test`, `chore`,
`perf`. The scope is usually the function, component, or subsystem touched
(e.g. `feat(help): ...`, `fix(scrub): ...`, `chore(docs): ...`). Look at
`git log` for recent examples before picking a type/scope for something
novel.

## Fish Coding Standards

### File header

Every hand-authored `.fish` file starts with:

```fish
# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later
```

New files use the standard header above. The one exception is vendored
third-party files (next section).

#### Vendored files

Files vendored from, or generated by, third-party projects (the bundled
`fzf.fish`, `autopair`, `puffer-fish`, `done` and `wakatime` plugins and their
`functions/_*` helpers, and completions copied from upstream) do **not** get
the AGPL header. They stay byte-close to upstream so re-syncing is a plain
diff, and so the upstream copyright is never overwritten. Their origin and
licence live in one place instead: [`REUSE.toml`](REUSE.toml) at the repo root
([REUSE spec](https://reuse.software/spec/) 3.x), with the licence text under
`LICENSES/`. Our own modifications to those files are
`AGPL-3.0-or-later`; the upstream licence covers the upstream-derived code.

To vendor a new file:

1. Read the upstream project's `LICENSE` file (do not assume; a generated
   completion's licence is not always its tool's licence) and note the
   copyright holder(s) verbatim.
2. Add the path to an existing `[[annotations]]` block for the same upstream,
   or append a new block with `path`, `precedence`, `SPDX-FileCopyrightText`
   and `SPDX-License-Identifier`, plus a comment giving the upstream repository
   URL and the LICENSE URL you checked. Keep `path` entries one quoted string
   per line.
3. If the licence identifier is new, add `LICENSES/<id>.txt` with the
   canonical SPDX text.
4. If you cannot establish the licence and copyright with confidence, do not
   guess: list the file as `# UNRESOLVED: <path>` in `REUSE.toml` and raise it
   for the maintainer.

`tests/test-license-headers.fish` enforces the rule: every tracked `.fish` file
under `functions/`, `conf.d/`, `completions/`, `tests/` and `scripts/` (and
`config.fish`) has an `SPDX-License-Identifier` in its first 5 lines or is
covered by a `REUSE.toml` entry, no entry is stale, and unresolved files are
reported.

### Public function documentation header

Every user-facing function gets a machine-parsed comment header directly
above its `function` line. This header is the single source of truth for
the generated manual (`docs/fish-config.md` / the man page / the docs
site) — see [Documentation Pipeline](#documentation-pipeline) for how it
gets consumed. The parser (`docs/manualtools.py`) recognizes these labels,
all optional except where noted:

| Label | Purpose |
|---|---|
| `CATEGORY` | **Required to appear in the manual at all** — see below. |
| `COMPONENT` | Only for functions gated by the [opinionated-component system](#opinionated-components). |
| `DEPENDENCIES` | Other functions, and external CLI tools, this one needs for full functionality — required or optional-with-fallback alike. |
| `CLASSIFICATION` | Hazard/shadow-interaction tags, plus a couple of general-purpose ones (`manual-section`) — see below. |
| `SYNOPSIS` | One-line usage form. |
| `DESCRIPTION` | Prose description; can span multiple paragraphs. |
| `ARGUMENTS` | Flags/positional args, one per line. |
| `EXIT STATUS` | Exit codes and what they mean. |
| `RETURNS` | For functions used for their output/return value rather than exit status. |
| `EXAMPLE` | One or more realistic invocations. |
| `NOTES` | Anything else worth flagging (fallback behavior, caveats, gotchas). |

A full example (`functions/claude.fish`):

```fish
# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# CATEGORY
#   12-ai-and-developer-tools
#
# COMPONENT
#   aliases/dev-tools
#
# DEPENDENCIES
#   agents-init
#
# CLASSIFICATION
#   bypasses-shadow(claude)
#
# SYNOPSIS
#   claude [ARGS...]
#
# DESCRIPTION
#   Wrapper for the claude CLI that ensures the AGENTS/ sub-repository is
#   initialized and any agent-made changes are committed before launch.
#   ...
```

**`CATEGORY` is the opt-in gate for the manual:** a function with no
`# CATEGORY` line produces no manual entry at all — this is how bundled
plugin internals and prompt guts stay out of user-facing docs without an
exclusion list. `CATEGORY` must exactly match one of the existing
`docs/manual/05-functions/NN-*.md` stubs:

```
01-file-and-directory      08-terminal-management
02-navigation               09-clipboard
03-editors-and-viewers      10-network
04-git-and-version-control  11-pager-and-logging
05-package-management       12-ai-and-developer-tools
06-dependency-management    13-media-and-utilities
07-system-and-monitoring    14-miscellaneous
```

If your function genuinely doesn't fit any of these, add a new
`docs/manual/05-functions/NN-your-category.md` stub (with frontmatter
matching its siblings) rather than force-fitting it into an existing one.

**`CLASSIFICATION` is the general-purpose tag field, optional and omitted
when nothing applies:** mostly hazards and shadow interactions — whether
the function calls a
[C1-shadowed command](docs/manual/08-components-reference/01-c1-command-shadows.md)
bare wanting the override (`uses-shadow(ls)`) or bypasses it deliberately
via `command`/`builtin` (`bypasses-shadow(cat)`), and general hazards —
`destructive`, `network`, `blocking-prompt` — but not exclusively: a
function with its own dedicated manual section (below) carries
`manual-section(<slug>)` here too, so that fact is grep-able without
reading every `NOTES` field. Full tag definitions and placement rule:
[`docs/function-classification-schema.md`](docs/function-classification-schema.md).

### Dedicated manual sections for complex subsystems

A doc-header's `DESCRIPTION` is for that one function's usage — it stops
being the right place once a subsystem spans several functions, has its
own file layout, or has enough behavior (a decision table, a safety
model) that cramming it into one function's header would make that
header useless as a quick reference. When that happens, give the
subsystem its own numbered top-level section under `docs/manual/`
(follow the sibling sections' frontmatter shape: `title`, `manTitle`,
`sidebar.order`, `helpKeywords`) instead of stretching the header.
`docs/manual/17-agent-tooling.md` (`agents-init`/`agents-vault`/the
`AGENTS/` sub-repository) is the existing example — its own doc-headers
stay short and point there for the full picture, the same way this
document points at other reference files rather than repeating them.

A function with a dedicated section carries `manual-section(<slug>)` in
its own `# CLASSIFICATION` (see `functions/agents-init.fish`; full tag
definition in
[`docs/function-classification-schema.md`](docs/function-classification-schema.md))
— that's what makes the section discoverable without reading every
function's `NOTES` by hand, and it's what `docs/build-manual.py` reads to
render the "See also" line on the function's generated entry.
`docs/verify-manual.py` fails the build if the slug doesn't resolve to a
real page, so a typo or a renamed file can't go unnoticed — but it cannot
check the *content* is current. A `# NOTES` line pointing at the same page
(see the existing example) is worth adding too, for a reader who only
reads the header text rather than the generated docs, but the tag is the
part something else actually verifies.

This is a genuine exception to "the doc-header is the single source of
truth" above. **Whenever you change what one of these functions does,
update its dedicated section in the same commit or pull request** — not
as a follow-up.

### Private/internal helper functions

Functions named with a leading `_` (e.g. `_agents_init_ensure_gitignore`,
`__fish_config_op_enabled`) are excluded from the manual unconditionally,
regardless of whether they carry a `CATEGORY` line — so they generally don't
have one. They should still carry the standard file header, and a lighter
`SYNOPSIS`/`DESCRIPTION` comment is encouraged wherever the function's
purpose or calling convention isn't obvious from its body, matching the
convention already used across `__fish_config_op_*.fish` and similar files.

### Function declaration

Give every function a `--description`, since it's what shows up in `fish -c
'functions'`/completions and other introspection:

```fish
function my_function --description 'Short, imperative description'
```

### Completions

A user-facing function that parses options or subcommands of its own needs
a `completions/<name>.fish`; fish derives nothing from `argparse` or a
`switch` over `$argv`. `tests/test-completions.fish` enforces it, and checks
that every subcommand listed in `__help_subcommands` (`tests/test-help.fish`)
is offered on Tab. An exemption goes on that test's allow-list with a reason.

- A function that only forwards its arguments to another command declares
  `--wraps <command>` instead, and inherits that command's completions.
- A shadow of a real command that adds its own options would hide fish's
  completions for that command with a file of the same name. Call
  `__fish_source_upstream_completion <cmd> (status filename)` at the top of
  the file to load them first, then add the shadow's options.

### Adding a template

Templates live in `templates/targets/` (what runs) and `templates/modifiers/` (how it runs); presets (recipes made only of `set -l` lines) live in `templates/presets/`. A template is a fragment, not a function:

1. **Metadata** at the top: `TEMPLATE` (its name), `KIND` (`target` or `modifier`), `SUMMARY`, `PHRASE` (description text; `{setting}`, `{each:setting}`, `{keys:setting}` and `{name}` are filled in). Targets add `SYNOPSIS`, `STATUS` and `EXAMPLE`. Modifiers add `PHASE` (`guard`, `prepare` or `finally`), `ORDER` (the canonical position: in-dir 10, args 20, env 30, confirm 40, timeout 50, retry 60, log 70, notify 80) and `APPLIES` (the targets it works with); an optional `STATUS` adds an exit-status line.
2. **Settings** under the `Settings` banner: each is `set -l <template>_<name> <default>`, with the template name minus dashes as the prefix, preceded by a one-line prompt comment ending in an optional hint: `(int)`, `(bool)`, `(path)`, `(list)`, `(lines)`, `(choice: a b)`, with `, required` when it cannot be empty. Values live only in `set -l` lines; the generator parses those, never comments.
3. **Fragments** under `Fragment` banners (`Fragment: <phase>` for a second phase; targets use `Fragment: guard`, `Fragment: seed` and `Fragment: run`, each optional except run). They are pasted into the generated function verbatim, so they read their own settings and may change only `cmd` and the `__ft_*` core variables. A run fragment must set `__ft_status`. Use `builtin cd`, `command mkdir` etc., since generated functions run where those names are shadowed.

`tests/test-templates.fish` checks the contract for every template automatically; add a behavior section for the new template that generates it with `_tpl_gen` and runs it against a stub with `_tpl_run`.

### Help requests

Three kinds of function handle help differently:

- A **subcommand-style function** takes an action as its first positional
  argument (`session-env install`, `kitty-logging status`, `fish-deps sync`,
  `auto-pull add`, `jobrunner list`).
- A **plain function** takes data as its positionals (`mkcd <dir>`,
  `open-url <url>`).
- A **wrapper** forwards `$argv` to one tool that owns its help (`docker`,
  `rg`, `ls`). These are the `EXEMPT-A` set in `tests/test-help.fish`.

The rules:

1. **Every user-facing function accepts `-h` and `--help`**, printing help
   to stdout with exit 0. Wrappers are exempt.
2. **A bare `help` works only in a subcommand-style function, and only in
   the subcommand slot.** In a plain function `help` is data: `mkcd help`
   makes a directory named `help`.
3. **`-h`/`--help` anywhere before `--` print the help and run nothing.**
   `fn SUB --help`, `fn SUB ARG --help` and `fn --help SUB` all print help
   and change nothing, because people add `--help` when they are unsure
   what a command does. Wrappers are exempt, so `docker run --help` still
   reaches docker.
4. **Data after the subcommand is never read as help.** `auto-pull add
   help` registers a repo at `./help`, and `session-env install help` asks
   for a group named `help`. Only the dash forms are special there.
5. **`--` ends option parsing**, so a literal `--help` can still be passed
   as data: `jobrunner run -- make --help` runs `make --help`.
6. **Matching is exact and case-sensitive.** `HELP`, `Help` and `-help`
   are not help requests. They fall through to the unknown-command error,
   which names the right spelling: `Run session-env help for usage.`
7. **`fn SUB --help` prints the whole function's help**, the same text as
   `fn --help`. Per-subcommand help may come later as an opt-in.
8. **No arguments:** a function whose documented default subcommand is
   read-only runs it (`auto-pull` lists, `fish-deps` reports status,
   `jobrunner` lists jobs). Any other prints its help to stdout and exits
   0, since running a command bare is how people discover it.
9. **Usage errors exit 2**: an unknown subcommand, option or group,
   conflicting options, or a missing or extra argument. Exit 1 stays for
   runtime failures (not a git repo, a failed write, no such job), so a
   script can tell misuse from failure. When it's unclear which one a case
   is, ask whether the same command line could succeed on another machine
   or in another project. If it could, it's a runtime failure (exit 1):
   `play-media --player` naming an uninstalled player, or `agents-init
   --private` in a public project. If it never could, it's a usage error
   (exit 2): `mkrep --server bitbucket`, or an unknown `rand_string`
   category. Document both codes in the `EXIT STATUS` header.

In a subcommand-style function, check for help before dispatching, then
drop the `--` so what follows reads as data:

```fish
if not set -q argv[1]; or test "$argv[1]" = help; or __fish_help_requested $argv
    # print the help
    return 0
end
set -l dd (contains -i -- -- $argv); and set -e argv[$dd]
set -l cmd $argv[1]
```

`__fish_help_requested` succeeds when `-h` or `--help` appears before
`--`.

With `argparse`, end the call with a bare `or return`, which passes on
its exit 2; `or return 1` would turn it into a runtime failure. A function
that takes no arguments must still refuse them, so a typo like `upgrade
--dry-run` doesn't run the upgrade. Call `__fish_no_args` right after the
help check:

```fish
__fish_help_header (status current-function) $argv; and return 0
__fish_no_args (status current-function) $argv; or return
``` Leave out the `not set -q argv[1]` test when the function has a
read-only default subcommand.

Add every subcommand-style function to `__help_subcommand_fns` and its
documented subcommands to `__help_subcommands`, both in
`tests/test-help.fish`. The suite runs each subcommand with `--help`
against recording stubs and fails if anything executes or a file changes.
It also fails when a published function looks subcommand-style (a `set -l
cmd $argv[1]` or a documented bare `help`) but is not listed.

The same suite calls every published function with an unknown option and
expects exit 2 with nothing executed. Functions whose positionals are data
(`mkcd`) or are passed to another tool (`lt`) are listed in
`__usage_exempt`, with the reason for each group.

### Colored `--help` output

Every function with a `-h`/`--help` flag uses this standardized color
palette (established across the codebase 2026-08-22):

```fish
set -l c_head  (set_color --bold cyan)   # section headers
set -l c_cmd   (set_color --bold)        # the command name itself (theme-adaptive)
set -l c_flag  (set_color yellow)        # flags
set -l c_arg   (set_color cyan)          # required-argument placeholders
set -l c_dim   (set_color brblack)       # optional-argument placeholders
set -l c_ok    (set_color green)         # success/positive status
set -l c_warn  (set_color yellow)        # warnings
set -l c_err   (set_color red)           # errors
set -l c_reset (set_color normal)
```

Not every function needs every variable — pull in only the ones your help
text actually uses. Structure the usage block as `Usage:`, then sections
for arguments/flags/examples as needed; see `functions/rand_string.fish` or
any recently-touched function for a full worked example.

## Opinionated Components

Some functionality in this config is classified into one of six toggleable
categories (C1–C6: aliases, autoexec, overrides, integrations, logging,
greeting) plus sub-categories, so users can disable pieces of it via
`config-settings` or universal variables. If you're adding something that
shadows a builtin, runs at startup, overrides a key binding/environment
variable, or otherwise falls under an existing category, tag it with a
`# COMPONENT` header (`<category>/<subcategory>`, e.g.
`overrides/key-bindings`) and guard it with `__fish_config_op_enabled`. See
the [README's Minimal Mode section](README.md#minimal-mode) for the full
category list and toggle semantics. Most new functions are *not*
opinionated components — only tag something if it fits an existing
category; this isn't something to force.

## Documentation Pipeline

`docs/manual/` is the single source of truth for the user manual, man page,
and project wiki. **Never hand-edit `docs/fish-config.md` or
`docs/fish-config.1`** — they're generated by `docs/build-manual.py` from
`docs/manual/**` plus every function's doc-header (see above), verified by
`docs/verify-manual.py`, and auto-committed by CI on push to `main`
(`chore(docs): regenerate manual, man page, and component registry`).

If you're changing something under `docs/manual/` directly, or adding a
function whose `CATEGORY`/`COMPONENT` header should surface new content, you
can build and check it locally before pushing:

```fish
python3 docs/build-manual.py --concat -o docs/fish-config.md
python3 docs/verify-manual.py
```

CI runs the same verification and regenerates the site/man page — a broken
manual won't get published, but running it locally saves a round trip.

Write doc-headers as plain text — no backticks. `-a/--all`,
`__fish_config_op_aliases` and `~/.config/fish/config.fish` are typed
bare, because the header is also read as-is by `config-help` and by
anyone opening the file. `docs/codespans.py` adds the inline code spans
when it renders, so the SSOT never carries them; see
`docs/site/README.md` for which shapes it recognises. That pass runs for
every output — the site, the man page and `config-help` — so a token is
typeset the same way wherever it is read.

Two rules apply to backticks you write under `docs/manual/` as well:

- **Never inside an indented block.** A four-space block is verbatim in
  every renderer, so a backtick there is a literal character on the page
  rather than markup.
- **Never wrapped across a line break.** Markdown accepts a span split
  over two lines, but `config-help` pairs backticks one line at a time
  and would show the halves literally. Reflow the sentence instead.

`docs/verify-manual.py` enforces both.

## Testing

```fish
fish tests/run-tests.fish
```

Runs before every push and gates the documentation build in CI. It must
**exit 0**: check its exit status, not only the final `TOTAL` line, because
the lint phases fail separately from the assertion count.

On a live install, where this checkout is your real `~/.config/fish`, the
runner also sees machine state CI never has: plugins Fisher installed into
`functions/` and `conf.d/`, git-ignored local files, your git config. Some
suites can fail locally for that reason alone (#321). To get the result CI
would, use:

```fish
fish tests/run-ci-local.fish
```

It clones `HEAD`, applies your uncommitted changes (staged, unstaged and
untracked-but-not-ignored files), and streams that copy into a throwaway
container from the `fish-ci` image CI uses, so git-ignored files never reach
it and nothing is written back to your checkout. It then runs the CI test job
and the docs job's checks (concat, `verify-manual.py`, pandoc) and exits 0
only if both pass. It needs Docker or Podman; `--tests-only` skips the docs
checks, `--pull` refreshes the image, and `--image` points at another one.

1. **Syntax and indent lint:** every `.fish` file (`config.fish`,
   `functions/`, `conf.d/`, `completions/`, `templates/`, `tests/`) must
   pass `fish -n` and `fish_indent --check`.
2. **Shadow-classification lint:** a function body that calls a C1-shadowed
   command bare must declare it in its `CLASSIFICATION` header
   (`docs/function-classification-schema.md`).
3. **Test-reference lint:** every tracked `functions/<name>.fish` must be
   named, as a whole word, by a suite in `tests/`, or be listed in
   `tests/coverage-allowlist.txt` as `<name> -- <reason>`. Stale entries fail
   too: a function that no longer exists, or one a suite now references, must
   come off the list, so the untested set can only shrink. Functions Fisher
   installs (git-ignored) are not checked.
4. **Suites:** each `tests/test-*.fish` uses `section`/`check`/`report` from
   `tests/lib.fish` and declares how it runs in its header. Isolated suites
   (the default, or `# MODE: isolated`) each run as their own
   `fish --no-config` with throwaway XDG directories. `# MODE: in-session`
   suites are all sourced into one sandboxed interactive session built from
   a copy of the config, never this checkout, since it doubles as a real
   `~/.config/fish`.

To run one suite by hand, give it throwaway directories, as the runner does:

```fish
env XDG_CONFIG_HOME=(mktemp -d) XDG_DATA_HOME=(mktemp -d) \
    fish --no-config tests/test-<area>.fish
```

`tests/lib.fish` stops a suite with exit status 2 when fish's config directory
is not in the temporary directory, so a plain `fish tests/test-<area>.fish`
never touches your real `~/.config/fish`. A suite that only reads the
repository can opt out with `set -g suite_leaves_config_alone 1` above the line
that sources `lib.fish`.

Three suites are repository lints rather than behavior tests:
`tests/test-license-headers.fish` (see [Vendored files](#vendored-files));
`tests/test-invisible-unicode.fish`, which fails on any tracked text file
containing a no-break space (U+00A0), zero-width space (U+200B) or byte-order
mark (U+FEFF) (use a plain space; the suite prints `path:line` for each hit);
and `tests/test-shellcheck.fish`, which runs `shellcheck -S warning` over
every tracked file with a `sh`/`bash` shebang or a `.sh`/`.bash` extension.
Without `shellcheck` installed it skips with a notice, except under CI
(`$CI` set), where a missing `shellcheck` fails the suite.

Workflow files are linted in CI rather than by the suite: the test job's
`Lint workflows` step runs pinned releases of
[actionlint](https://github.com/rhysd/actionlint) and ShellCheck over
`.github/workflows/`, ShellCheck included for every `run:` block, on every
event. Self-hosted runner labels and findings it should accept go in
`.github/actionlint.yaml`. To run it locally, put `actionlint` and
`shellcheck` on `PATH` and run `actionlint` from the repository root.

One more suite is informational: `tests/test-startup-budget.fish` times
interactive starts of a copy of the config and prints a `WARN` line, never a
failure, when the median is over a budget (wall time on a shared runner is too
noisy to gate on). `FISH_CONFIG_STARTUP_BUDGET_MS` sets the budget (default
200), `FISH_CONFIG_STARTUP_BUDGET_RUNS` the number of timed starts (default
5) and a non-empty `FISH_CONFIG_STARTUP_BUDGET_SKIP` turns it off. To see where
the time goes, run `fish --profile-startup=/tmp/p.txt -i -c exit`.

To add tests, create a new `tests/test-<area>.fish`. The runner discovers
it automatically. Stub external binaries with fake scripts placed first on
`$PATH` inside a `mktemp -d` directory, so no suite touches the network, a
package manager, or real user state.

## Secrets & Machine-Specific Config

**Nothing containing credentials, tokens, personal identifiers, or a
specific machine's paths belongs in this repo — not even in a PR.** That
kind of thing lives in each user's own private overlay
(`~/.config/.user-dots/fish/secrets.fish` and `local.fish`), which is
git-ignored by design. If you're writing something that needs a secret or a
machine-specific path, source it from there rather than hardcoding it.
Everything else — general-purpose, reusable across machines — belongs in
the tracked repo as normal. See [README's Personalization
section](README.md#personalization) and
[`docs/manual/07-customization.md`](docs/manual/07-customization.md) for the
full mechanics.

## License

This project is licensed under AGPL-3.0-or-later (see `LICENSE`). Every new
hand-authored file needs the SPDX header shown in [File
header](#file-header) above.
