# Claude Code configuration

This directory holds everything that ends up under `~/.claude/`, but the
mapping is per-file. `scripts/deploy.sh` symlinks each entry below
individually, not the directory as a whole — so dropping a new file in
here only takes effect after a corresponding line is added to
`deploy.sh`.

## Layout

| Source                        | Symlinks to                       | Purpose                                                                                                       |
| ----------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| `.mcp.json`                   | `~/.claude/.mcp.json`             | MCP server registry the `claude` CLI reads. The file itself is edited by hand; server registration runs through `scripts/claude-code-setup.sh`. |
| `settings.json`               | `~/.claude/settings.json`         | Permissions (`allow` / `ask` / `deny`), hooks, env. Schema: <https://json.schemastore.org/claude-code-settings.json>. |
| `statusline-command.sh`       | `~/.claude/statusline-command.sh` | Renders the status line.                                                                                      |
| `../AIRULES.md`               | `~/.claude/CLAUDE.md`             | Global instructions Claude reads on every session. Also linked to `~/.codex/AGENTS.md`. |
| `agents/*.md`                 | `~/.claude/agents/*.md`           | Subagent definitions.                                                                                         |
| `hooks/*` (`! test_*`)        | `~/.claude/hooks/*`               | Hook scripts. Test fixtures under `hooks/test_*` are intentionally excluded.                                  |
| `rules/*.md`                  | `~/.claude/rules/*.md`            | Topic-scoped rule files (development practice, execution judgment, git, GitHub, rule authoring, etc.).        |
| `skills/<name>/`              | `~/.claude/skills/<name>/`        | Skills. Each directory symlinked as a whole.                                                                  |
| `plugins/config.json`         | (not symlinked)                   | Plugin enablement, applied via `scripts/claude-code-setup.sh`. Read by the `claude` CLI from its own state.   |

The `# Claude Code` block in `scripts/deploy.sh` is the authoritative
version of this table — keep them in sync when adding new entries.

## Project cloud threads

A cloud thread in a claude.ai project does not put `~/.claude/CLAUDE.md`,
`~/.claude/rules/`, or `~/.claude/agents/` into its context, although
`bootstrap/claude-code-web.sh` deploys them. It reads the `.claude/`
directory of each attached repository, so this repository's `.claude/`
links back to the same sources:

- `.claude/CLAUDE.md` → `AIRULES.md`
- `.claude/rules` → `claude/rules`
- `.claude/agents` → `claude/agents`

A local session in this repository reaches each instruction file by both
paths and loads it once. A cloud session outside a project can load two
copies, since `~/.claude/` there points at the setup script's own clone
in `~/dotfiles`.

Threads do not run hooks from a repository's `.claude/settings.json`
([What threads pick up from your repositories](https://code.claude.com/docs/en/claude-projects#what-threads-pick-up-from-your-repositories)),
and the hooks in `~/.claude/settings.json` were seen not to run there
either (Claude Code 2.1.358). To use hooks, run the thread through Remote
Control.

## Setup script

MCP server registration and plugin installation are NOT done by symlink.
They run through:

```
scripts/claude-code-setup.sh
```

The script is idempotent. Run it after editing the MCP server list or
the plugin enablement, or after a fresh deploy on a new machine.

The script lives under `scripts/` (next to `deploy.sh`, `configure.sh`,
`verify_deploy.sh`) rather than under `claude/`. The reason: `claude/`
mirrors `~/.claude/`, and `~/.claude/` contains no setup scripts — so
a non-mirrored file under `claude/` would erode that invariant.

## MCP server environment variables

When an MCP server entry in `scripts/claude-code-setup.sh` needs an
environment variable:

- Non-secret values (host, port, region) are hardcoded inline in the
  setup script.
- Secrets use `${VAR}` expansion and are sourced from
  `~/.bash_profile.local`, which is not checked in.

## Hooks

Files under `hooks/` matching `test_*` are excluded from the symlink
sweep so the test fixtures do not pollute `~/.claude/hooks/`. Real
hooks have no such prefix.

## Subagent model selection

Each subagent's model is chosen per invocation through the Agent tool's
`model` parameter. The `CLAUDE_CODE_SUBAGENT_MODEL` environment variable
overrides that parameter for every subagent at once, so it stays unset.

## Worktrees

`permissions.deny` carries `EnterWorktree`, which removes the tool from
Claude's context entirely, and the CLI's own `--worktree` flag is left
unused for the same reason: both have known bugs. Worktrees for a task
are created with `git-worktree-create` instead, in projects that allow
them.
