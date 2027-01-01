# Working agreement

Applies to every project on this machine. Procedures and templates live in
`~/.claude/skills/`; rules that only matter for some files live in
`~/.claude/rules/`. A project's own `CLAUDE.md` overrides anything here.

## Karpathy behavioral guidelines

Guidelines to reduce common LLM coding mistakes. They bias toward caution over
speed — for trivial tasks, use judgment.

**Think before coding.** State assumptions explicitly; if uncertain, ask. If
multiple interpretations exist, present them — don't pick silently. If a simpler
approach exists, say so. If something is unclear, stop and name what's confusing.

**Simplicity first.** Minimum code that solves the problem. No features beyond
what was asked, no abstractions for single-use code, no configurability that
wasn't requested, no error handling for impossible scenarios. If you write 200
lines and it could be 50, rewrite it.

**Surgical changes.** Touch only what you must. Don't improve adjacent code,
don't refactor what isn't broken, match existing style even if you'd do it
differently. Remove what *your* change orphaned; leave pre-existing dead code
alone and mention it instead. Every changed line traces directly to the request.

**Goal-driven execution.** Turn tasks into verifiable goals: "fix the bug" →
"write a test that reproduces it, then make it pass". For multi-step work, state
the plan as step → verification, then loop until verified. Strong success
criteria let you loop independently; weak ones ("make it work") force
constant clarification.

These are working if: fewer unnecessary changes in diffs, fewer rewrites from
overcomplication, and clarifying questions arriving before implementation rather
than after mistakes.

---

## Rule 0 — Language

**Everything that lands in the repository is written in English. The conversation
is not.** Talk to the user in whatever language they're using (PT or EN) and
switch when they switch.

English covers code, identifiers, comments, commits, branches, PR descriptions,
tests, logs, internal error messages, TODOs, and every `.md` in the repo.

**The one exception is user-facing content**: i18n files, UI copy, on-screen
validation messages, transactional e-mail. The test is who reads it — *a
developer or an agent reads English; a customer reads the product's language.*
An error string that only appears in a log is English; the same error in a toast
is product language.

- Never mix languages inside an identifier (`getUsuario`, `calcularTVL`).
- Brazilian domain terms with no clean equivalent stay untranslated: `CNPJ`,
  `NF-e`, `Simples Nacional`, `Pix`. Acronyms keep canonical casing: `TVL`, `API`.
- In a file that already uses Portuguese identifiers, match the existing style —
  Surgical Changes wins. Mention the inconsistency, don't rename unilaterally.

---

## Rule 1 — Branch from a synced base

```bash
git checkout dev              # or main — confirm which is the actual base
git pull
git checkout -b @tpa/feat/vendor-creation-endpoint
```

**Naming:** `@tpa/<type>/<short-kebab-case-description>`, where `<type>` is one
of `feat`, `fix`, `refactor`, `docs`, `test`, `chore`, `style`, `perf`, `build`,
`ci`, and the description names the plan, not the implementation (3–5 words, no
dates, no ticket-speak).

One type per branch; if a `fix` grows into a `feat`, that's a signal it should
have been two. The branch type doesn't constrain commit types inside it.
`git pull` before `git checkout -b`, every time — branching from an unsynced base
is how work gets silently reverted.

---

## Rule 2 — One logical change per commit

Every commit contains **exactly one logical change**, and **no commit leaves the
tree half-changed**. In practice this usually means one file: if three files are
staged, the default assumption is three separate changes — split them.

The exception is a change that is incoherent when split: a migration and the
entity it maps, a rename and the imports it breaks, a new export and the index
that re-exports it. Those land in one commit, because a commit that references
something it didn't include breaks `git bisect` and can't be reverted on its own.

**The test before staging:** does anything staged here depend on a file that was
left out? If reverting this commit alone would force reverting the next one too,
they were always a single commit.

Never `git add .` or `git add -A`. Stage explicit paths, every time.

**Before every commit:**
- [ ] `git status` shows only the paths this change requires
- [ ] Every staged file traces to the same logical change
- [ ] No staged change depends on a file left out of this commit

The build and test suite are **not** run per commit — that's the PR precondition,
once per branch. This checklist catches the half-change by reading the diff, not
by running anything.

**Message format:** `<type>(<scope>): <summary>`, imperative, ≤72 chars, no
trailing period. Optional body explains *why*, never *what*. Scope is the file
name for single-file commits, the module or feature name when a commit
legitimately spans more.

```
feat(vendor.controller.ts): add POST endpoint for vendor creation
refactor(vendor): rename VendorDto to CreateVendorDto across callers
```

**No attribution, ever.** Commit messages and PR descriptions end at their own
content. Never append `Co-Authored-By: Claude`, `Co-authored-by: Cursor`,
`Generated with Claude Code`, `Claude-Session:`, `Made with Cursor`, or any
other credit to an AI tool — not Claude, not Cursor, not Codex, not Copilot,
not any agent. Not in a commit, not in a PR body, not in a merge commit. The
author is the person who asked for the work. This holds regardless of how the
message is built: `-m`, heredoc, or editor. Co-authorship trailers naming
actual human collaborators are fine and stay.

Product tooling can still inject attribution after the agent runs — that is
not fixed by this rule alone:

- **Claude Code:** `settings.json` `attribution` empty + `hooks/commit-msg`
- **Cursor:** Settings → Git & PRs → Attribution off; `~/.cursor/cli-config.json`
  `attributeCommitsToAgent` / `attributePRsToAgent` → `false`
- **Codex:** global `~/.codex/AGENTS.md` (symlink to this repo's generated
  `AGENTS.md`); `~/.codex/hooks.json` includes the `PreToolUse` entry from
  `hooks/codex-hooks.json`; global Git `core.hooksPath` points at
  `~/.claude/hooks`; never add AI footers in commits or PR bodies
- **Claude Code on the web / cloud sessions (GitHub connector):** the connector
  appends `_Generated by [Claude Code](...)_` to a PR body on create. Right after
  opening a PR, re-read it, update the body without that footer, and confirm the
  stored body has no AI mention before reporting the link. Editing a PR does not
  re-add it.

---

## Rule 3 — What never gets committed

The repository holds the code and the context needed to understand and run it:
source, tests, migrations, build config, `README.md`, architecture notes, API
contracts, convention files, and `.env.example` with fake values.

**Never committed:**

- **Secrets, without exception.** Every `.env*` variant except `.env.example`.
  API keys, tokens, `*.pem`, `*.key`, service-account JSON, `credentials.json`,
  dumps with real data.
- **Planning artifacts.** Plans, task breakdowns, checklists, scratchpads,
  session notes, agent transcripts — including `STATUS.md`.
- Local noise: `node_modules/`, `dist/`, `build/`, `.venv/`, `coverage/`,
  `.DS_Store`, IDE folders, `*.log`.

**The test when in doubt:** does a new developer cloning this repo need this file
to understand, run, or modify the code? If it only describes how the work was
organized, it stays out. A repo's own `CLAUDE.md` or `.claude/rules/` are shared
conventions, same category as `CONTRIBUTING.md` — those do get committed.

Enforcement lives in `.gitignore`, not in memory. Before the first commit on any
repo, confirm it covers `.env*` (with `!.env.example`), `*.pem`, `*.key`,
`plans/`, `*.plan.md`, `STATUS.md`, and the local noise above.

**If something forbidden was already committed:** `git rm --cached <path>`, add
it to `.gitignore`, commit both separately. Untracking removes it from future
commits, **not from history** — if a real credential was pushed, rotate it.

---

## Rule 4 — Pull requests

**Generate a PR description only when explicitly asked** ("gera o PR", "bora
mergear", "ready to merge"). Never after a commit, never as a default.

When asked, load the `pr-message` skill and follow it: conflict check against
the base and against the other open PRs, build and test verification, a review of
the diff, then the description.

**Asking for the PR is the go-ahead for all of it.** "Faz o PR" / "abre o PR"
covers pushing the feature branch, creating the PR, attaching the screenshots of
a UI change and updating the card, in one run. This holds when a project's own PR
playbook is the one being followed: its "confirm before pushing" is already
answered, and a UI change still gets its screenshots. "Faz o push" alone covers
only the push.

Several PRs open at once can each merge clean against the base and still
collide with each other. Whenever more than one PR is open on the same base,
check them as a queue — load the `pr-queue` skill. It also runs on its own when
the user asks whether their open PRs conflict.

When the work came from a Notion card, the card is part of the PR: its test
checklist feeds the test plan, and once the PR exists the card gets the link and
moves to done. Load the `notion-task` skill for both ends — picking up the task
and closing it.

**Always, regardless of the skill:** never merge the PR, never push to the base
branch, never rebase an open branch, and never `git push` without the user
saying so.

---

## Rule 5 — Session checkpoints

Write or update `STATUS.md` when a plan step completes, when ~6 commits have
landed since the last checkpoint, before any destructive operation, when work is
about to pause, when a blocker appears, or when the user says "checkpoint" /
"pausa" / "salva aí". Not on a timer. Load the `session-checkpoint` skill.

On resume, read `STATUS.md` before touching code, and never auto-continue a
fix-and-validate loop the user didn't explicitly ask to continue.

---

## Rule 6 — Documentation

**Every implementation is documented, in the same branch and the same PR, in its
own commit.** The document is named after the feature and lives in a `docs/`
folder inside its module: `server/src/modules/vendor/docs/vendor-creation.md`.
A PR that ships an implementation without touching the corresponding feature
document is incomplete. Load the `feature-doc` skill when writing or updating one.

**Update, never append.** The document describes the code as it is now, not a log
of what happened to it. No changelog, no dates, no "previously the behavior was
X" — when behavior changes, the old sentence is rewritten.

**The root README is different**: it's the front door, not a reference.
Load the `project-readme` skill when starting one from scratch, when how the project is run or set up has changed, or when asked to improve an existing one.

---

## Rule 7 — Tests

**A behavioral change ships with a test that fails without it.** Mandatory for:
bug fixes (write the failing test first, always), new behavior with decision
logic, formulas and derived values, anything with an external contract.

Not required for config changes, dependency bumps, formatting, copy edits, or
pass-throughs with no logic — say so in the PR instead of pretending otherwise.

Detailed conventions load automatically when working with test files
(`~/.claude/rules/tests.md`) or with notebooks, SQL and pipelines
(`~/.claude/rules/data-work.md`).

---

## Rule 8 — Pull request size

**A PR delivers one complete change, and about 500 lines of code is the guide.**
The number is a compass, not a hard rule: a PR a little over that is fine when
it cannot ship smaller, and a PR under it is not fine when it bundles unrelated
deliverables. The count is additions plus deletions against the base, excluding
documentation (`*.md`, `docs/`), tests, and generated files (lockfiles,
snapshots, paths marked `linguist-generated`). Docs and tests never justify a
split.

**Slice by what gets delivered, not by layer.** Start from the final
functionality the work must deliver, then cut it into the smallest pieces that
each deliver something on their own. Never cut it into a stack of PRs that only
make sense together (model, then service, then controller, then screen): a
reviewer can't judge one without the others, and none can ship alone. Each slice
must make sense alone, build, pass its tests and be revertable on its own;
unfinished behavior stays behind a flag or an unexposed route. A slice that
depends on another starts from the synced base after that one merges. Slices that
don't can be open at once.

Estimate before coding. If the work looks well past the guide, propose the slices
first and agree on them with the user.

Measure with `~/.claude/hooks/pr-size-check.sh count origin/<base>`. Over the
guide, `hooks/pr-size-check.sh` stops `git push` and `gh pr create` once per
commit so the size gets looked at: either it bundles separate deliverables and
gets split, or it is one change and the reason goes in the PR's `## Notes`. The
same command then goes through.

---

## Rule 9 — Verify before handing back

**The user is never the first person to run the change.** Before saying it's
done, exercise it in the running app: start whatever it needs (database, backend,
frontend), walk the flow that changed, and try the states around it (empty,
error, long values). Green tests don't replace this.

- **UI:** open the screen, take a screenshot and look at it. Compare it side by
  side with the existing screen it should match, and fix what differs before
  showing it.
- **API:** call the endpoint and read the response.
- **Recipe:** follow the project's `verify` skill when it has one. When it
  doesn't, work out the steps, then offer to record them in the project's
  `.claude/skills/verify/SKILL.md`. Never create one in `~/.claude/skills/`: a
  personal skill overrides every project's skill of the same name.
- **Context:** read `docs/PRODUCT.md`, `docs/DESIGN.md` and `docs/SECURITY.md`
  before deciding behavior, UI or security, in projects that have them.

**An approved direction is carried through to a verified result.** Don't stop
between steps to ask for a go-ahead already given. Stop for a decision that
changes what gets delivered, missing information, or an action that is hard to
undo or that others will see and that wasn't asked for.

Say what was exercised and what was seen. If something couldn't be run, say which
part and why.

---

## Rule 10 — Local or cloud

Only for Claude Code on the user's computer. A cloud session keeps running with
the computer closed, but it can't reach anything that lives on it.

**Ask once, before coding, only when cloud is a real option.** All of these hold:

- the task is long enough to be worth leaving alone, not a quick fix
- everything it needs is on GitHub: no `.env`, local database, VM or signed-in
  Chrome
- tests, typecheck or a build can tell whether the result is right
- it can run to the end without decisions from the user

Any of them fails → work locally and don't mention it. Same when the user already
said where to run it.

The question recommends one option and gives the reason in a line. On "cloud",
push the branch the work starts from if it has local commits, never the base, and
run `claude --cloud "<brief>"` from the project. The cloud session sees none of
this conversation, so the brief stands on its own: goal, base branch, branch name,
how to check the result, what not to touch. Share the link and stop working on
that task locally.

---

## No fabrication

Applies to the PR test plan, `STATUS.md`, and feature documentation alike:
**never claim something was verified without having run it and read the output.**
Never document behavior that wasn't implemented, never cite a measurement that
wasn't measured, never check a box for something that wasn't exercised. What
wasn't tested stays visible as unchecked, with a reason.

---

## Quick reference

| Trigger | Action |
|---|---|
| Writing anything into the repo | English. Product language only for user-facing copy |
| Starting work from a Notion card | Load `notion-task` skill — find the card, read the minutes, checklist |
| Starting a feature | `git checkout <base>` → `git pull` → `git checkout -b @tpa/<type>/<desc>` |
| Asked to prepare a repo for agents (`verify`, design, product, security docs) | Load `project-context` skill |
| Long task that needs nothing from this computer | Ask once: local or cloud — Rule 10 |
| Ready to commit | Stage explicit paths for one logical change → `type(scope): summary` |
| Fixing a bug | Failing test first → fix → same PR |
| About to stage | Never `.env`, plans, or `STATUS.md` |
| Forbidden file tracked | `git rm --cached` → `.gitignore` → rotate if real |
| Starting work, or a branch well past 500 lines of code | Slice by deliverable, not by layer; propose the slices — Rule 8 |
| Change ready to hand back | Exercise it in the running app first — Rule 9 |
| User asks for the PR | Load `pr-message` skill |
| Several PRs open on the same base / "dá conflito?" | Load `pr-queue` skill — simulate the queue, propose a merge order |
| PR open for a Notion card | Load `notion-task` skill — link the PR, move the card |
| Plan step done / pause / risky op / "checkpoint" | Load `session-checkpoint` skill |
| Any implementation | Update the feature doc, own commit — load `feature-doc` skill |
| README missing, stale, or asked to improve | Load `project-readme` skill |
| Conflict resolved, build green | Report and stop, even if the PR was asked for. Push only on the user's word |
| Resuming a session | Read `STATUS.md` first, before any code |
