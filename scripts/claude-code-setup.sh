#!/usr/bin/env bash

# Claude Code CLI setup: registers MCP servers and installs plugins.
# Safe to run multiple times (idempotent).
# Counterpart to scripts/deploy.sh, which handles file symlinks only.

set -eu

DOTPATH="$HOME/dotfiles"

if ! command -v claude >/dev/null 2>&1; then
  echo "Error: claude CLI is not installed" >&2
  exit 1
fi

# Wrapper: ignore "already exists" from claude mcp add-json, fail on real errors
mcp_add() {
  local output
  if output=$(claude mcp add-json --scope user "$@" 2>&1); then
    return 0
  fi
  if [[ "$output" == *"already exists"* ]]; then
    return 0
  fi
  echo "$output" >&2
  return 1
}

# --- MCP servers ---
mcp_add deepwiki '{"type":"http","url":"https://mcp.deepwiki.com/mcp"}'
mcp_add Context7 '{"type":"http","url":"https://mcp.context7.com/mcp"}'
mcp_add aws-knowledge '{"type":"http","url":"https://knowledge-mcp.global.api.aws"}'
# Needs gcloud ADC (gcloud auth application-default login) and a quota
# project with developerknowledge.googleapis.com enabled; set
# GOOGLE_MCP_QUOTA_PROJECT in ~/.bash_profile.local to override the ADC
# file's quota_project_id. Environments without gcloud skip it,
# since the helper cannot produce a token there. Claude Code web skips it
# too: its image ships gcloud but no ADC credentials.
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ] && command -v gcloud >/dev/null 2>&1; then
  mcp_add google-developer-knowledge '{"type":"http","url":"https://developerknowledge.googleapis.com/mcp","headersHelper":"~/bin/gcloud-adc-mcp-headers"}'
fi

# --- Plugins ---
# Ensure marketplaces exist (required on fresh environments like Claude Code web).
claude plugin marketplace add anthropics/claude-plugins-official
claude plugin marketplace add openai/codex-plugin-cc
claude plugin install codex@openai-codex
claude plugin install pr-review-toolkit@claude-plugins-official
claude plugin install session-report@claude-plugins-official
claude plugin install claude-md-management@claude-plugins-official
claude plugin install skill-creator@claude-plugins-official
claude plugin install claude-code-setup@claude-plugins-official
claude plugin install hookify@claude-plugins-official
claude plugin install security-guidance@claude-plugins-official
claude plugin install gopls-lsp@claude-plugins-official
# This repository's own marketplace. Added from a local path, its plugins
# load in place from claude-plugins/, so an edit there takes effect at the
# next session start.
claude plugin marketplace add "$DOTPATH/claude-plugins"
claude plugin install pr-watch@ikuwow-dotfiles
