#!/bin/bash

# Verify that Claude Code loads what deploy.sh linked under ~/.claude/ and a
# plugin that claude-code-setup.sh installed. verify_deploy.sh checks only
# that the links exist.
# `/context` runs locally, so this needs no login and calls no model.
# It exits 0 even when a file fails to load, hence the check on its output.

set -eu

context=$(claude -p '/context' </dev/null)
errors=0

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
for path in "$HOME"/.claude/rules/*.md; do
  name=$(basename "$path")
  check_loaded "rule $name" "/rules/$name |"
done
for path in "$HOME"/.claude/agents/*.md; do
  name=$(basename "$path" .md)
  check_loaded "agent $name" "| $name | User |"
done
for path in "$HOME"/.claude/skills/*/; do
  name=$(basename "$path")
  check_loaded "skill $name" "| $name | User |"
done
# Plugins load only while settings.json parses, so this row covers both.
check_loaded "plugin pr-watch" "| pr-watch:watch | Plugin (pr-watch) |"

if [ "$errors" -gt 0 ]; then
  echo "FAILED: $errors item(s) not loaded. Output of /context:"
  echo "$context"
  exit 1
fi
echo "All checks passed"
