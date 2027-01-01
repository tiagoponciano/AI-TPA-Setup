---
name: project-context
description: Prepare a repository so an agent can work in it unattended — record a tested `verify` recipe and write docs/PRODUCT.md, docs/DESIGN.md and docs/SECURITY.md from what the project already does. Use only when the user asks for it ("prepara esse repo", "cria o verify", "documenta o design", "set up this repo for Claude"), for all four files or just one. Not for feature documentation (feature-doc) or the README (project-readme).
---

# Project context

Four files that let an agent check its own work and decide the way this project
decides, instead of the way it assumes a project should work.

| File | Answers |
|---|---|
| `.claude/skills/verify/SKILL.md` | How do I run this and see that a change works? |
| `docs/DESIGN.md` | What should a new screen look like? |
| `docs/PRODUCT.md` | Who is this for, and how should it behave? |
| `docs/SECURITY.md` | What are we protecting, from whom, and what is acceptable? |

Create only what was asked for. Asked for everything → go in the order above,
since the recipe is what lets you look at the running app for the others.

## Before writing

1. Branch from the synced base (Rule 1).
2. Read what exists: README, `CLAUDE.md` / `AGENTS.md`, `docs/`, `package.json`
   scripts, compose files, CI. Link to what is already written, never copy it.
   A file that already exists is updated, not replaced.
3. Find answers in the code and the running app first. Then ask the user, in one
   batch, only what neither can tell you.

**Nothing is invented.** A principle the code doesn't show and the user didn't
confirm doesn't go in. Where the code contradicts itself, show both versions and
ask which one is the rule.

## The verify recipe

Get the app running from a clean state and walk one real flow **before** writing.
The file records what worked, not what should work.

```markdown
---
name: verify
description: Run <project> and check a change end to end. Use before reporting any change to <area> as done.
---

## Start
<Exact commands, in order, each with how to tell it's ready. Ports. What to do
when the port is already taken by the user's own server: reuse it, don't kill it.>

## Sign in
<The seed user and where its credentials live. Never the value itself.>

## Check
<The main flows: where to go, what to do, what to see. How to reach the empty,
error and long-value states.>

## Automated checks
<Typecheck, tests, lint. Failures that already exist on the base.>

## Gotchas
<Only what actually went wrong while getting this running: symptom → fix.>
```

- In a monorepo, each package that runs on its own gets its recipe in its own
  `.claude/skills/verify/`.
- Seed or fixture data only. Never production, never real customer data.
- Never in `~/.claude/skills/`: a personal skill overrides every project's skill
  of the same name.

## DESIGN.md

Ask which screen is the reference if the user hasn't named one. Open it, take
screenshots, read its components, then write the rules a new screen must follow:

- the component to reuse for each need (table, filter, button, dialog, form),
  with its path
- spacing, type and color, by token name
- how loading, empty, error and long text look
- what not to do, taken from real corrections the user made

Each rule is checkable by looking at a screen: "Filters list only options present
in the table", not "filters should be intuitive". List the screens that don't
follow the rules yet, and don't fix them here.

## PRODUCT.md

Who uses it and for what, the roles and what each can do, the domain terms, the
rules that hold across features, and what the product deliberately doesn't do.

## SECURITY.md

- what is worth protecting, and who could realistically want it
- the trust boundaries: what is public, what needs a session, what needs a role
- what every change must respect
- the risks accepted on purpose, and why, so nobody over-engineers against them

Never list an unfixed vulnerability in this file. Report it to the user instead.

## Finishing

- Each document stays under ~80 lines. Past that it's feature documentation.
- Run the recipe once more exactly as written and fix whatever doesn't match.
- One commit per file (Rule 2). Then report what was recorded, what was seen
  running, and what is still unanswered.
