#!/bin/bash

# Verify that Claude Code loads the CLAUDE.md, rules, agents, skills, and
# settings.json of this repository, and a plugin that claude-code-setup.sh
# installed. verify_deploy.sh checks only the deployed files, not whether
# Claude Code loads them.
# `/context` runs locally, so this needs no login and calls no model.
# It exits 0 even when a file fails to load, hence the checks on its output.

set -eu

DOTPATH="$HOME/dotfiles"
warnings=$(mktemp)

# A project's own files would add warnings and rows, so run outside of one
cd "$HOME"
context=$(claude -p '/context' </dev/null 2>"$warnings")
errors=0

# A hook event or permission rule in settings.json that Claude Code skips
# shows up only here
if [ -s "$warnings" ]; then
  echo "FAIL: claude printed warnings:"
  cat "$warnings"
  errors=$((errors + 1))
fi

check_loaded() {
  local label="$1" row="$2"
  if grep -qF -- "$row" <<<"$context"; then
    echo "OK: $label"
  else
    echo "FAIL: $label is not loaded"
    errors=$((errors + 1))
  fi
}

check_loaded "CLAUDE.md" "| User | $HOME/.claude/CLAUDE.md |"
for path in "$DOTPATH"/claude/rules/*.md; do
  name=$(basename "$path")
  check_loaded "rule $name" "/rules/$name |"
done
for path in "$DOTPATH"/claude-plugins/ikuwow/agents/*.md; do
  name=$(basename "$path" .md)
  check_loaded "agent $name" "| $name | User |"
done
# A skill whose frontmatter does not parse stays listed without its
# description, at "< 20" tokens instead of "~<count>"
for path in "$DOTPATH"/claude/skills/*/ "$DOTPATH"/claude-plugins/ikuwow/skills/*/; do
  name=$(basename "$path")
  check_loaded "skill $name" "| $name | User | ~"
done
# Plugins load only while settings.json loads, so this row covers both
check_loaded "plugin pr-watch" "| pr-watch:watch | Plugin (pr-watch) |"

if [ "$errors" -gt 0 ]; then
  echo "FAILED: $errors check(s) failed. Output of /context:"
  echo "$context"
  exit 1
fi
echo "All checks passed"
