# ikuwow-cloud

A Claude Code plugin that brings this repository's rules, agents, and
hooks to cloud sessions on any repository.

A thread of a claude.ai project runs Claude outside the container that the
setup script prepares, and does not load the rules, agents, or hooks in
that container's `~/.claude/`. A plugin turned on for the claude.ai
account reaches both threads and ordinary cloud sessions
([Plugins synced from claude.ai](https://code.claude.com/docs/en/plugins/loading#synced-plugins)).

| Part | Source |
| --- | --- |
| Agents | `agents/`, which `scripts/deploy.sh` also links into `~/.claude/agents/` on a Mac |
| Hooks | `hooks/hooks.json`, written by `scripts/build_cloud_hooks.sh` from `claude/settings.json` |
| Rules | `scripts/rules_context.py`, a hook that adds `AIRULES.md` and `claude/rules/*.md` to the context |

The hook commands and the rules script read `~/.claude/hooks/` and
`~/dotfiles`, so the environment still needs the setup script in the
[top-level README](../../README.md#claude-code-web).

`claude/settings.json` turns the plugin off, since a Mac gets the same
files as symlinks, and `bootstrap/claude-code-web.sh` turns it on for cloud
sessions.
