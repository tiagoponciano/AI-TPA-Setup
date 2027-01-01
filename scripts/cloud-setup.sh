#!/usr/bin/env bash
# cloud-setup.sh — load this setup into a Claude Code cloud session, which never
# sees the ~/.claude of your computer. Goes in the "Setup script" field of a
# cloud environment; see docs/cloud-sessions.md.

set -euo pipefail
SETUP="$(cd "$(dirname "$0")/.." && pwd)"

# On a computer with the normal install, writing here would edit the repo itself.
if [ -L "$HOME/.claude/CLAUDE.md" ]; then
  echo "cloud-setup: ~/.claude/CLAUDE.md is a symlink, so this is a local install. Nothing changed." >&2
  exit 1
fi

mkdir -p "$HOME/.claude"
{
  cat "$SETUP/CLAUDE.md"
  cat <<EOF

---

## This is a cloud session

- **Rule 10 is already answered.** Don't ask where to run the task.
- **Skills and rules:** when a rule says to load a skill that isn't available,
  read \`$SETUP/skills/<name>/SKILL.md\` and follow it. Conventions for tests and
  data work are in \`$SETUP/rules/\`.
- **The setup's Claude Code hooks don't run here.** Apply Rules 2, 3, 4 and 8
  yourself: check the current branch before every push, and never push to \`dev\`,
  \`main\` or \`master\`. Scripts cited as \`~/.claude/hooks/<name>\` are at
  \`$SETUP/hooks/<name>\`.
- **Pull requests:** \`gh pr\` commands are rejected here. Push the branch and open
  the PR with the GitHub tools this session has, or ask the user to press
  "Create PR".
- **Screenshots:** capture them with the installed Chrome. If they can't be
  attached from here, leave \`- [ ] Screenshots → <reason>\` in the test plan.
- **Unpushed work can be lost** when the machine is reclaimed. Starting a task in
  the cloud covers pushing its feature branch, never the base branch.
EOF
} > "$HOME/.claude/CLAUDE.md"

# Git runs this hook itself, so it works without Claude Code hooks.
mkdir -p "$HOME/.git-hooks"
ln -sfn "$SETUP/hooks/commit-msg" "$HOME/.git-hooks/commit-msg"
git config --global core.hooksPath "$HOME/.git-hooks"

echo "cloud-setup: loaded ~/.claude/CLAUDE.md and the commit-msg hook"
