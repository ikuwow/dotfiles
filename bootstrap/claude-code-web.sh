#!/bin/bash

# Bootstrap for Claude Code web remote environments (Ubuntu 24.04).
# Installs useful packages, deploys dotfile symlinks, and configures
# Claude Code MCP servers and plugins.

set -eu

echo "Claude Code web remote bootstrap"

# Install packages not in the default image
apt-get update -qq || true
apt-get install -y -qq gh jq fzf shellcheck

# Deploy dotfile symlinks
scripts/deploy.sh

# Claude Code's Bash tool exports the CLI process's own PATH after sourcing
# .bash_profile, so the ~/bin entry .bash_profile adds never reaches it.
# ~/.local/bin is on that PATH in the default image.
mkdir -p "$HOME/.local/bin"
find "$HOME/bin/" -maxdepth 1 -type l -exec ln -fns {} "$HOME/.local/bin/" \;

# Threads of a claude.ai project do not read instructions, rules, or agents
# from ~/.claude, but read them from .claude in the directory that holds the
# repository checkouts. The files there are copies because Claude Code skips
# a rule that links outside the working directory, and ~/.claude links to
# them so that a session reading both places loads each file once.
workspace_claude="/home/user/.claude"
mkdir -p "$workspace_claude/rules" "$workspace_claude/agents"
cp AIRULES.md "$workspace_claude/CLAUDE.md"
cp claude/rules/*.md "$workspace_claude/rules/"
cp claude/agents/*.md "$workspace_claude/agents/"
ln -fns "$workspace_claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
ln -fns "$workspace_claude"/rules/*.md "$HOME/.claude/rules/"
ln -fns "$workspace_claude"/agents/*.md "$HOME/.claude/agents/"

# Register MCP servers and install plugins
# (user-level .mcp.json and enabledPlugins are not applied automatically in remote sessions)
scripts/claude-code-setup.sh

echo "Claude Code web remote bootstrap complete."
