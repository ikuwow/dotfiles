# ikuwow

A plugin for the claude.ai account that carries this repository's agent configuration to where the symlinks of `scripts/deploy.sh` do not reach: claude.ai chat, and projects on claude.ai with any repository. To install it, see [Plugin for claude.ai](../../README.md#plugin-for-claudeai).

| Part | Chat | Conversation of a project | Threads of a project |
| --- | --- | --- | --- |
| `skills/` | Loads | Loads | Loads, next to the same skills from the setup script |
| `agents/` | Ignored | Loads, as `ikuwow:<name>` | Loads, as `ikuwow:<name>` |
| `AIRULES.md`, printed by the `SessionStart` hook in `hooks/hooks.json` | Ignored | Loads | Loads |

- Chat that is [unified with Cowork](https://support.claude.com/en/articles/16761823-claude-cowork-and-chat-are-one-claude) loads agents and hooks too ([Plugin feature support](https://claude.com/docs/plugins/platform-support))
- A thread does not load `CLAUDE.md` or `agents/` from the `~/.claude/` that the setup script prepares, and the conversation of a project runs without the setup script
- `skills/` holds the skills that work in chat. A skill that depends on local tools or on `pr-watch` belongs in `claude/skills/`
- `pr-watch` is a separate plugin, since claude.ai refuses to install a plugin with a top-level `bin/`
- `scripts/deploy.sh` links the files here into `~/.claude/`, so `claude/settings.json` turns the plugin off for a Mac. Threads appear to read that setting from the container too, so `bootstrap/claude-code-web.sh` drops it there
- An ordinary cloud session loads both the symlinks and the plugin, so it gets each part twice
- `cross-repo-reader` is of use on a Mac only: it reads clones that `ghq` manages, and Claude Code [ignores `hooks` in a plugin agent's frontmatter](https://code.claude.com/docs/en/plugins/components#frontmatter-fields-in-plugin-agents)
- `claude/rules/` and the hooks in `claude/settings.json` do not reach projects
- A hook's output is capped at [10,000 characters](https://code.claude.com/docs/en/hooks), so `AIRULES.md` has to stay below that
