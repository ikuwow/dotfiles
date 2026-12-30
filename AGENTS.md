# AGENTS.md

Instructions for AI agents working in this repository.

Read @README.md for the project overview, repository structure, and how it works.

## CRITICAL: Symlink Architecture

Files like `~/.bashrc`, `~/.bash_profile`, `~/.inputrc`, etc. in `$HOME`
are symlinks pointing to files in this repository.

- Files under `claude/` are symlinked into `~/.claude/` — always look at `claude/` in this repo first for Claude Code configuration (settings, hooks, MCP, skills, etc.). See `claude/README.md` for the source-to-target map. MCP server registration and plugin installation are handled by `scripts/claude-code-setup.sh`, not by symlink
- `AIRULES.md` is also symlinked to `~/.codex/AGENTS.md` (Codex CLI) for its global instructions
  - Its content therefore stays agent-agnostic: universal concepts such as agents and skills are fine, while agent-specific mechanisms and file formats belong under `claude/` (or the consuming agent's own directory)
- When investigating, reading, or editing files managed by this repository,
  always start from the path within this repo. Examples: `bin/foo` not
  `~/bin/foo`, `claude/settings.json` not `~/.claude/settings.json`,
  `ls claude/hooks/` not `ls ~/.claude/hooks/`, `cat AIRULES.md` not
  `cat ~/.claude/CLAUDE.md`. Deploy targets under `$HOME` (`~/.claude/`,
  `~/.codex/`, etc.) generally require a permission prompt
- Check `scripts/deploy.sh` for the full list of symlink mappings

## Target Environments

This repository serves these environments, in order of priority:

1. The user's Macs
1. Claude Code cloud environments (sessions on claude.ai, including
   threads of a project), which `bootstrap/claude-code-web.sh` sets up,
   and Linux machines, where the bootstrap only deploys the symlinks

Weigh a design by that order:

- Choose what works best on a Mac, and keep support for the other
  environments from making the Mac setup worse or harder to maintain
- Among designs that serve a Mac equally well, choose the one that also
  works in the other environments
- Where reaching the other environments would take a mechanism of its
  own, keep it small or leave the gap, and name a gap in the PR body

In each environment, `AIRULES.md`, the files under `claude/`, and the
MCP servers and plugins that `scripts/claude-code-setup.sh` sets up are
meant for sessions in every repository the user works in, so a change to
them that works only in this repository is incomplete.

## Git Workflow

- Always create a branch before making changes. When the user explicitly requests direct work on main, proceed after the default-branch guard hook's first deny — its retry is sanctioned for the rest of the session
- Do NOT create git worktrees — branch only, no worktree
- The working tree may be shared by multiple concurrent Claude Code
  sessions: claude/settings.json's model field commonly shows as a
  spurious uncommitted diff from another session's /model command.
  This is expected drift, not real work — when it is the only
  uncommitted change, discard it with `git restore claude/settings.json`
  before a branch switch or cleanup, wrap-up's included, instead of
  investigating or reconciling it

## Language

- Write repository artifacts in English by default: commit messages, PR descriptions, issue comments, code comments, and new agent-consumed files
- A file departs from that default when its content is bound to Japanese text, and then its prose is Japanese throughout, so a file reads in one language
  - Frontmatter, identifiers, and cited titles keep the language they have
  - Content bound to Japanese text means rules that apply only to Japanese prose, or rule text relocated from a Japanese source
  - Keeping relocated text in its original language leaves the move checkable line-for-line against its source
  - The Japanese files already under `claude/rules/` stay Japanese; this criterion governs what is added
- `AIRULES.md` is written in Japanese, and references to its content may also be in Japanese
- Match the language of an existing file when editing it
- `SKILL.md` names any file of its skill that departs from the skill's language

## Script Requirements

- Bootstrap scripts use `/bin/bash` (not `/usr/bin/env bash`) for compatibility

## Measurement Data

This repository tracks configuration, not the evidence behind it.
Measurement harnesses, run transcripts, per-run outputs, and analysis
records stay untracked. Findings that a rule change rests on go in the
PR body or the tracking issue, where a reader reaches them without a
clone.

## Machine-local Git Config

Machine-specific git settings (host-only URL rewrites, per-repo
credentials, work-account overrides) go in `~/.gitconfig.local`,
which `xdg-config/git/config` includes. Do not add these to the
tracked config.

## Personal Tool Defaults

This repository is a personal dotfiles repo. Scripts here may assume:

- The host environment (PATH, brew packages like coreutils, shell,
  editor) is set up by this repository's own bootstrap. Probing for
  `gtimeout` vs `timeout` vs no-timeout fallback is over-engineering —
  assume `timeout` is on PATH.
  - Homebrew packages are present only on a Mac: a script that also runs
    in a cloud environment can assume the default image and what
    `bootstrap/claude-code-web.sh` installs
- "Best-effort" failure is acceptable for discretionary helpers. Let
  bash propagate errors under `set -eu` so the user sees the real
  failure, instead of wrapping every step in `|| { stderr; exit 0; }`
  defensive handlers. Reserve always-exit-0 contracts for scripts
  that would block a user-critical operation on failure.
- An automated test harness (bats, shunit2, etc.) is NOT required for
  short shell utilities even when reviewers recommend one. The user
  exercises these scripts on every commit; regressions surface
  immediately and can be fixed inline.

Reviewer agents (silent-failure-hunter, pr-test-analyzer, etc.) are
calibrated for production code and will recommend defensive handlers
and test coverage that are over-engineering for personal-dotfiles
scope. This governs how you weigh their findings: decline
recommendations you judge over-engineered.

## PR Verification Depth

Hold each PR to the precision its merge needs, so merging and what
follows it stay light. In this personal repository a behavior found
wrong later costs one small follow-up PR.

- Verify by running before merge every result that no model produces:
  what a script or hook does and its exit status, a command's output,
  and a setting or frontmatter field the harness enforces, including a
  command that an agent-facing document names
- Leave each result a model produces to the user's use over later
  sessions, with fixes in later PRs: how an agent acts under the
  wording of a rule, skill, or agent definition, or under a prompt
  inside a hook
  - The same wording drives different behavior from one situation to
    the next, so a check before merge covers little of real use for
    the cost of an eval
  - The PR body's Verification section lists no item about it, and
    neither the PR nor the session's wrap-up carries a post-merge
    check of it
  - An item of that kind in a tracking issue counts as settled by the
    merge
