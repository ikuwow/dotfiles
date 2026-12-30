# bin/

Custom executable scripts deployed to `~/bin/` via symlinks.

## Scripts

| Script | Description |
| --- | --- |
| `aws-mfa` | Automate AWS session token acquisition via MFA |
| `claude-subagent-models` | Show which model each Claude Code subagent ran on, from session transcripts |
| `gcloud-adc-mcp-headers` | Print a bearer token from gcloud Application Default Credentials and a quota project header for an MCP server's `headersHelper` |
| `ide` | ikuwow's development environment: open the tmux session for a project, creating it with nvim and `claude --ide` side by side, started from the main checkout's root even inside a worktree; `ide --open <file> [<line>]` shows a file in that nvim, beside the tree, and `ide --socket` prints that nvim's RPC socket for other operations |
| `install-aimsg-hook.sh` | Symlink `~/.config/git/hooks/prepare-commit-msg` into the current repo's `.git/hooks/` to enable the AI commit-message drafter in a repo outside `ikuwow/` |
| `git-cleanup-branches` | Delete local branches whose content the default branch holds (merged, squash-merged) with their worktrees, remove clean detached worktrees and clean worktrees of branches whose pull requests closed without merging (the branches stay), list worktrees whose submodules may hold work for removal by hand, and prune stale worktree entries |
| `git-worktree-create` | Create a git worktree under `.worktrees/`. Defaults to branching from `origin/<default>`; pass a second argument to override the base |
| `gopls` | Wrapper that runs Homebrew's gopls through one shared daemon, so Claude Code sessions in the same repository share its cache |
| `pipectlx` | PipeCD CLI wrapper that auto-injects API key and server address from config |
| `prs` | Open the PR dashboard for my own pull requests and the ones awaiting my review: a tmux session with gh-dash beside Claude Code's agent view, and a window running `prs-poll`; quitting gh-dash closes it all |
| `prs-open` | Open a pull request's Claude Code session in the dashboard's right pane, starting one on Opus when none exists; bound to `O` in gh-dash |
| `prs-poll` | Every few minutes, start a background session on Opus that runs the `pr-review` skill for each pull request awaiting my review, in the root of its ghq clone, and stop its process once that first read ends |
| `ssm` | Start an AWS SSM session by instance ID or Name tag |
| `textlint-ja` | Run textlint with the Japanese presets that `~/.textlintrc.json` names |
| `vssh` | SSH into a Vagrant machine using sshrc with auto-generated ssh-config |
