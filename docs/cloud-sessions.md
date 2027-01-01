# Cloud sessions

How this setup reaches Claude Code cloud sessions, which run on a machine hosted
by Anthropic and keep going with your computer closed.

## What this is

A cloud session clones the project from GitHub and never sees the `~/.claude` of
your computer. `scripts/cloud-setup.sh` runs when the cloud machine is prepared
and writes the working agreement there, so every project that uses that
environment gets it without committing anything to the project.

## Setup

Once, at [claude.ai/code](https://claude.ai/code):

1. Connect GitHub, either there or by running `/web-setup` in the terminal.
   Private repositories need the Claude GitHub App installed on them.
2. Open the environment selector and add an environment for yourself.
3. Paste this in **Setup script**:

   ```bash
   git clone --depth 1 https://github.com/tiagoponciano/AI-TPA-Setup.git "$HOME/AI-TPA-Setup" \
     && "$HOME/AI-TPA-Setup/scripts/cloud-setup.sh"
   ```

4. Start a session and run `/context`: `~/.claude/CLAUDE.md` should be listed
   under "Memory files".

Then start work from claude.ai/code, the Code tab of the desktop or mobile app,
or `claude --cloud "<task>"` inside the project. Push first: the session clones
what is on GitHub. `claude --teleport` brings a session back to the terminal.

## Rules and behavior

| Part of the setup | In the cloud |
|---|---|
| `CLAUDE.md` | Loaded, with an extra section on how cloud sessions differ |
| `skills/`, `rules/` | Not loaded as skills. The extra section tells the agent to read the files |
| `hooks/commit-msg` | Runs, because git calls it |
| `git-guardrails`, `pr-queue-check`, `pr-size-check` | Don't run. The rules they enforce are only guidance |

The script stops without changing anything when `~/.claude/CLAUDE.md` is a
symlink, which means it is running on a computer with the normal install.

## What this does NOT do

- It doesn't protect the base branch. Nothing blocks a push to `dev` or `main`
  from the cloud except branch protection on GitHub.
- It doesn't bring `.env` files, local databases or a VM's SSH access.
- It doesn't use your signed-in Chrome.

## Gotchas

- **The cloud still follows old rules** → the prepared machine is cached → edit
  the setup script (a comment is enough) and start a new session.
- **Values in the environment's variables are readable** by anyone who uses that
  environment → test values only, never production credentials.
