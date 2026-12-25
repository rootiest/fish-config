---
title: AI Agent Tooling
manTitle: 17. AI AGENT TOOLING
sidebar:
  order: 21
helpKeywords:
- agent
- agents-init
- agents-cleanup
- agents-vault
- AGENTS.md
- claude-code
- agy
- antigravity
---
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
expand imports (agy, Codex) read and follow by opening the file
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
  - The `AGENTS.md` line in the agents-init `.gitignore` block becomes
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
the agents-init `.gitignore` blocks go away, a restored `AGENTS.local.md`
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

agy's knowledge store is copied, not linked, and unlike the devlogs the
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
the auto-pull component. The launch never waits on the network, and the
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
