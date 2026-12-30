# ikuwow-cloud

A Claude Code plugin that brings `AIRULES.md` and this repository's agents to threads of claude.ai projects, on any repository.

A thread does not load `CLAUDE.md` or `agents/` from the `~/.claude/` that the setup script prepares. A plugin turned on for the claude.ai account does reach it ([Plugins synced from claude.ai](https://code.claude.com/docs/en/plugins/loading#synced-plugins)).

| Part | How it arrives |
| --- | --- |
| `AIRULES.md` | A `SessionStart` hook in `hooks/hooks.json` prints `~/dotfiles/AIRULES.md`, so the environment needs the setup script in the [top-level README](../../README.md#claude-code-web) |
| Agents | `agents/`, listed as `ikuwow-cloud:<name>`. `scripts/deploy.sh` links the same files into `~/.claude/agents/` |

- An `AIRULES.md` edit reaches threads when the environment's cached filesystem is rebuilt, [roughly every two days](https://code.claude.com/docs/en/cloud-environments#environment-caching)
- `cross-repo-reader` is of use on a Mac only: it reads clones that `ghq` manages, and Claude Code [ignores `hooks` in a plugin agent's frontmatter](https://code.claude.com/docs/en/plugins/components#frontmatter-fields-in-plugin-agents)
- `claude/rules/` and the hooks in `claude/settings.json` do not reach threads
- A hook's output is capped at [10,000 characters](https://code.claude.com/docs/en/hooks), so `AIRULES.md` has to stay below that
- `claude/settings.json` turns the plugin off, since a Mac gets the same files as symlinks. Threads appear to read that setting from the container too, so `bootstrap/claude-code-web.sh` drops it there
- An ordinary cloud session loads both the symlinks and the plugin, so it gets each part twice
