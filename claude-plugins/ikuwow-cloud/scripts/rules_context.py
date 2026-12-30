#!/usr/bin/env python3
"""SessionStart and SubagentStart hook: add the shared rules to the context.

A plugin cannot ship CLAUDE.md or rule files, so this prints AIRULES.md
and claude/rules/*.md from the clone that the environment's setup script
makes at ~/dotfiles.

Usage: rules_context.py PART PARTS  (hook payload on stdin)

Claude Code caps each hook's additionalContext at 10,000 characters and
replaces a longer one with a preview, so hooks.json registers the script
PARTS times and each call prints one part.

Spec: https://code.claude.com/docs/en/hooks
"""

import json
import os
import sys
from pathlib import Path

LIMIT = 10_000
HEADER_ROOM = 200
DOTFILES = Path.home() / "dotfiles"


def split(text, size):
    r"""Split text at line ends into parts of at most size characters.

    >>> split("aa\nbb\ncc\n", 6)
    ['aa\nbb\n', 'cc\n']
    >>> split("", 6)
    []
    """
    parts = []
    current = ""
    for line in text.splitlines(keepends=True):
        if current and len(current) + len(line) > size:
            parts.append(current)
            current = ""
        current += line
    if current:
        parts.append(current)
    return parts


def rules_text():
    files = [DOTFILES / "AIRULES.md", *sorted(DOTFILES.glob("claude/rules/*.md"))]
    return "\n".join(f"Contents of {f}:\n\n{f.read_text()}" for f in files)


def main():
    part, total = int(sys.argv[1]), int(sys.argv[2])
    payload = json.load(sys.stdin)
    # Claude Code starts these two without CLAUDE.md files as well
    if payload.get("agent_type") in ("Explore", "Plan"):
        return

    if DOTFILES.is_dir():
        parts = split(rules_text(), LIMIT - HEADER_ROOM)
    elif os.environ.get("CLAUDE_CODE_REMOTE") != "true":
        return
    else:
        parts = [
            f"{DOTFILES} is missing, so the user's shared rules are not loaded. "
            "Tell the user that this environment has no dotfiles setup script.\n"
        ]
    if len(parts) > total:
        sys.exit(f"The rules need {len(parts)} parts, but hooks.json registers {total}")
    if part > len(parts):
        return

    header = (
        "The user's own instructions for all projects, to follow as the user's "
        f"CLAUDE.md (part {part} of {len(parts)}):\n\n"
    )
    print(
        json.dumps(
            {
                "hookSpecificOutput": {
                    "hookEventName": payload["hook_event_name"],
                    "additionalContext": header + parts[part - 1],
                }
            }
        )
    )


if __name__ == "__main__":
    main()
