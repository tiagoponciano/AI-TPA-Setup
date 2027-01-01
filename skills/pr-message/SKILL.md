---
name: pr-message
description: Run the pre-merge checks, review the diff, write the pull request description for the current branch and open the PR with its screenshots attached. Use when the user explicitly asks for the PR ("gera o PR", "faz o PR", "pode abrir o PR", "bora mergear", "ready to merge", "generate the PR message"). Never invoke this automatically after a commit.
---

# PR message

Produce a complete PR description covering the **full branch diff**, not just the
last commit. The checks run first, in order — a description for a branch that
doesn't merge cleanly or doesn't build describes a state that can't ship.

## Check 0 — One deliverable, about 500 lines

```bash
git fetch origin
~/.claude/hooks/pr-size-check.sh count origin/dev    # or origin/main — the actual base
```

Rule 8 sets the guide and what counts: code only, docs and tests excluded. Read
the branch's commits as well: the number can't tell whether they deliver one
complete change.

One deliverable, near or under the guide → say so in one line with the count,
continue to check 1.

Bundles separate deliverables → **stop before writing the description.** Report
the count and propose the split by what each PR delivers, in what order, and
which depends on which. Don't propose layer-by-layer slices that can't ship alone.

One deliverable that is simply bigger than the guide → continue, and state in
`## Notes` why it could not ship smaller. The hook stops the first push of a
commit once; the same command goes through on retry.

## Check 1 — Conflicts against the base

```bash
git fetch origin
git merge-tree --write-tree origin/dev HEAD    # or origin/main — the actual base
```

Clean → say so in one line, continue to check 2.

Conflicts → resolve them **inside the feature branch**, so the PR stays open and
becomes mergeable:

```bash
git merge origin/dev
# resolve the conflicting hunks
git add <resolved files>
git commit                # merge commit — an exception to Rule 2, like the incoherent-split case
```

- **Never integrate the branch into the base.** `git switch dev && git merge
  <branch>`, `git push origin HEAD:dev`, and merging the PR are forbidden,
  always, no matter how clean the result looks. Merging is the user's action.
- Bringing `origin/dev` *into* the feature branch is not integration — the base
  is untouched locally and remotely. That is the allowed direction.
- Resolve only the conflicting hunks. A conflict is not an opening to refactor
  the incoming code.
- Never resolve by taking one side wholesale (`--ours` / `--theirs`) without
  reading both. If the correct resolution isn't obvious, `git merge --abort` and
  ask.
- **Report every resolution before moving on**, one line per conflict: what each
  side was doing, what was kept. A merge commit's diff is hidden by default in
  most review tools, so an unreported resolution is one nobody reviewed.
- After resolving, check 2 is **mandatory**. Git flags textual overlap only; a
  rename on the base that breaks a caller on the branch merges clean and fails at
  build.
- **Never rebase an open PR.** It rewrites history, needs a force push, and drops
  review comments. Merge commits only.
- If `merge-tree` isn't available (Git < 2.38), report that instead of falling
  back to a real merge with `--abort` afterwards.

## Check 1b — The rest of the open PR queue

A clean merge against the base says nothing about the other PRs open on it.
Load the `pr-queue` skill and run it with this branch in the queue: overlap with
every open PR on the same base, the queue simulated in sequence, and a proposed
merge order.

- Report its summary block as-is.
- A conflict with one of the user's own PRs is **not** resolved here. Say which
  PR goes first and that this branch (or the other) resolves after that one
  merges. Put the merge order in the PR's `## Notes`.
- A conflict with someone else's PR is reported, never acted on.

## Check 2 — Does it still build and pass?

Run the project's verification command on the branch as it stands. **When a test
suite exists it is part of that command** — a green build with a red suite is not
a passing check.

| Project type | Verification |
|---|---|
| TypeScript / Node | `npm run build` (or repo equivalent), typecheck if separate, plus `npm test` |
| Python service | import the package, run the entrypoint's `--help`, plus the test suite |
| Data pipeline / ETL | run end-to-end on the sample or fixture dataset, never on production data |
| Notebook analysis | `jupyter nbconvert --execute` from a clean kernel, top to bottom |
| Library / package | build the distributable and run the test suite |

Passes → one line, continue. Fails → report the failing command and the actual
error output, and **do not fix it unless asked**.

Every check becomes a test plan line reflecting what was actually observed —
including the queue: `- [x] Open PR queue on dev (#104, #105) → no conflict in
sequence`.

## Check 3 — Review the diff

Run `/code-review` on the branch before anyone else reads it. Pick the effort by
what the diff touches:

| Diff touches | Effort |
|---|---|
| Auth, permissions, migrations, money, data deletion, a public contract | `medium` |
| Any other code | `low` |
| Docs, copy or config only | skip, and say so |

Without that command (Codex, Cursor), read `git diff origin/<base>...HEAD` once,
looking only for bugs the branch introduces.

- A confirmed bug introduced by the branch is fixed in its own commit, with its
  test (Rule 7), and check 2 runs again.
- Anything else worth knowing goes in the PR's `## Notes`, not in the diff.
- One round. Don't re-review the fixes in a loop.

## Notion card

When the work came from a Notion card (picked up with the `notion-task` skill),
the card's `To test` checklist is the starting point for the test plan: one
line per item, checked only if it was exercised. Once the PR exists on GitHub,
hand off to `notion-task` Phase 2 to link the PR on the card and close it. No
card → skip this section.

## Opening the PR

What the user asked for decides how far this goes (Rule 4):

- **The PR** ("faz o PR", "abre o PR") → push the branch, `gh pr create`, attach
  the screenshots and update the card, in the same run. Report the link once all
  of it is done.
- **Only the text** ("me dá a descrição", "generate the PR message") → write the
  description and stop. Nothing is pushed.

Stop and report before pushing when a conflict had to be resolved, a check
failed, or the branch bundles separate deliverables. Those need the user's eyes
first.

## The description

The diff already shows which files changed. The description explains **what the
behavior is now**, **why it changed**, and **how it was verified**. Describe the
system, not the filesystem.

Two targets, in order: someone who reads only the Summary must know what changed
and what it affects; someone who reads the whole thing must be able to predict
what the app does without opening the diff.

**Repo template first.** If the repo has `.github/pull_request_template.md`, use
it as the skeleton and keep its repo-specific checklist. Add only the sections
below that it lacks and the change calls for. Without one, use this template.

```markdown
Ticket: <PROJ-123 | Notion link | Slack link>

## Summary
<1-3 sentences: what the system does now that it didn't before. Then one bullet
per behavioral change — not per file.>

* <behavioral change, one line>

## Why
<The state before this PR and the problem or goal behind the change. 1-3
sentences.>

## Behavior
<One subsection per surface or flow touched. Decision logic as a numbered
resolution list matching the code exactly, including the fallback. State what is
NOT affected. Mechanics go in the feature doc — link, don't inline.>

## Design decisions
<The choices a reviewer should challenge: library, approach, trade-off.>

## Data & Reproducibility
<Dataset and version, seed, and the command or notebook that reproduces it.>

## Results
<Metric before/after on the same dataset and split. Row counts, schema changes.>

## Screenshots
<Before/after pairs, labeled with the state shown.>

## Breaking changes
<What breaks, who's affected, exact migration steps.>

## Test plan
- [x] <scenario → observed outcome>
- [ ] <not covered → why>

## Notes
<Scope boundaries, follow-ups, alternatives worth considering, branch
dependencies, rollback, why the PR is larger than the guide.>
```

**Always present:** `Summary`, `Why`, `Test plan`. Everything else is
conditional — omit it, never write "N/A". Keep the order above.

| Section | Include when |
|---|---|
| `Ticket` | a ticket or card exists |
| `Behavior` | there is decision logic, a fallback, a business rule or a formula |
| `Design decisions` | a non-obvious choice was made (library, algorithm, trade-off) |
| `Data & Reproducibility` | the PR touches a pipeline, notebook, model or ETL |
| `Results` | it changes a metric, a pipeline's output or the output schema |
| `Screenshots` | UI changes, captured by the agent when missing (see Screenshots below); in backend work only CLI output or a `terraform plan`, in `<details>` |
| `Breaking changes` | it breaks a contract, schema, env var or API |
| `Notes` | follow-ups, alternatives, a dependency on another PR, rollback, or a PR over the guide |

### Ticket line

One line above the Summary, only when a ticket exists.

- **Jira:** the bare key (`PROJ-123`) when Jira is linked to GitHub, else the URL.
- **Notion:** the card URL. `notion-task` handles the other direction.
- **Slack:** the message link, and only when it is the sole source. Slack links
  expire and reviewers may lack access, so the context lives in the Summary and
  Why.
- The ticket complements the description, never replaces it: the Summary must
  stand without opening the link.

### Screenshots

When the `Screenshots` section applies and the user hasn't supplied any, take
them yourself. Don't ask for them and don't leave the section empty.

1. **Run the app** with the `run` skill and reach each changed state. Use seed or
   fixture data, never real customer data or anything with credentials on screen.
2. **Capture** with the browser tool available (Claude in Chrome or the built-in
   browser): one *after* shot per changed state. Add a *before* shot only when
   the base branch looks visibly different — run it from a separate
   `git worktree` of the base.
3. **Insert them in the PR.** `gh` can't upload images, so attach them through
   the PR page in the browser (paste or drag into the description editor) and
   let GitHub host them. This needs the PR to exist, so open it with the
   section's labels in place and attach the images right after, in the same run.
   Then re-read the PR body and confirm every image is there: a PR reported as
   done without its screenshots isn't done.
4. **Never commit the images** to the repo (Rule 3) and never use a gist or a
   third-party host.
5. **Label each image** with the state it shows, as the template says.

Can't run the app or no browser tool is available → say so, omit the images, and
add `- [ ] Screenshots → <reason>` to the test plan. Never mock up or edit a
screenshot to look like the real thing.

### Rules

- **Summary bullets describe behavior, not files.** "Redirect to `/projects`
  after a successful worksheet submit", not "modified `worksheet.tsx`".
- **Behavior is the core section.** Non-trivial decision logic appears as an
  explicit ordered fallback chain matching the code exactly — five resolution
  steps in the code means five numbered lines. State what stays unchanged: that's
  what stops a reviewer assuming regressions.
- **Nothing is claimed that isn't in the diff.** Every route, field, flag and
  behavior mentioned must exist in the branch's changes. No performance claim
  without a measurement, no coverage number or `Results` metric not produced by
  a run.
- **Test plan is granular, one line per scenario**, written as `scenario →
  observed outcome`. Not "tested the submit flow" — one line per case actually
  exercised, including negative checks.
- **Check boxes as tests are run**, not upfront. Every `- [x]` corresponds to
  something verified in the conversation.
- **Unchecked boxes are part of the contract.** What wasn't tested stays as
  `- [ ]` with a reason. A PR that hides what wasn't covered is worse than one
  that admits it.
- English, senior-dev tone. Code identifiers in backticks. No emoji, no marketing
  language (`enterprise-grade`, `robust`, `seamless`), no summary of the summary.
- Omit conditional sections that don't apply rather than writing "N/A".
- No AI attribution footer (`Made with Cursor`, Co-authored-by agents, etc.).
- Cross-repo and same-repo GitHub issue/PR references use bare refs so GitHub
  renders the status icon: `owner/repo#123` or `#123`. Never wrap them in
  markdown links (`[text](url)`).

### Length budget

A briefing, not a spec. It scales with behavioral changes, not diff size.

- **Behavior describes observable outcomes.** Cell addresses, row capacities,
  internal formula strategies, class names and file layout belong in the feature
  document. If a reviewer can't verify a claim by using the app or calling the
  endpoint, it's implementation — link to the doc instead.
- **Say each thing once.** If Why and Summary explain the same decision, Summary
  keeps the one-liner and Why keeps the rationale.
- **Test plan lines don't re-explain Behavior.**
- Dependency pins and build tooling belong in the commit body, not Notes — unless
  they change how someone runs the project.
- Past ~50 lines, the excess is almost always implementation detail. Move it to
  the feature doc, link to it.
