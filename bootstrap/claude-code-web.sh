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

# The ikuwow-cloud plugin delivers the rules, agents, and hooks to cloud
# sessions, because a thread of a claude.ai project does not read them from
# ~/.claude. An ordinary cloud session reads both, so the copies in
# ~/.claude go, and so does the setting that keeps the plugin off on a Mac.
rm "$HOME/.claude/CLAUDE.md" "$HOME/.claude/settings.json"
rm -r "$HOME/.claude/rules" "$HOME/.claude/agents"
jq 'del(.hooks, .enabledPlugins["ikuwow-cloud@synced"])' claude/settings.json > "$HOME/.claude/settings.json"

# Register MCP servers and install plugins
# (user-level .mcp.json and enabledPlugins are not applied automatically in remote sessions)
scripts/claude-code-setup.sh

echo "Claude Code web remote bootstrap complete."
