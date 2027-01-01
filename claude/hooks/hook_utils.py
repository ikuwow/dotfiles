"""Shared utilities for Claude Code PermissionRequest hooks.

Spec: https://code.claude.com/docs/en/hooks
"""
import json
import sys


def has_unsafe_substitution(command: str) -> bool:
    """Check if command has $() or backticks outside single-quoted strings.

    Uses a state machine to track single/double quote context. Only
    single quotes suppress command substitution in shell; double quotes
    do NOT prevent $() or backtick expansion. Handles backslash escapes
    inside double quotes and the shell idiom '\\'' (end single-quote,
    literal escaped quote, start single-quote).

    Safe (substitution inside single quotes):
    >>> has_unsafe_substitution("git commit -m 'msg with `code`'")
    False
    >>> has_unsafe_substitution("git commit -m 'msg with $(foo)'")
    False
    >>> has_unsafe_substitution("gh pr create --body '## `Title`\\n$(not expanded)'")
    False

    Safe (shell-escaped single quote — '\\'' idiom):
    >>> has_unsafe_substitution("git commit -m 'don'\\\\''t do $(this)'")
    False

    Unsafe (substitution inside double quotes — shell expands these):
    >>> has_unsafe_substitution("git commit -m \\"$(cat file)\\"")
    True
    >>> has_unsafe_substitution("git commit -m \\"`date`\\"")
    True

    Unsafe (substitution outside all quotes):
    >>> has_unsafe_substitution("git commit -m $(cat file)")
    True

    Unsafe (breaking out of single quotes):
    >>> has_unsafe_substitution("git commit -m 'safe'$(evil)'rest'")
    True

    No substitution at all:
    >>> has_unsafe_substitution("git commit -m 'simple message'")
    False
    >>> has_unsafe_substitution("git commit --amend")
    False
    """
    in_single = False
    in_double = False
    i = 0
    while i < len(command):
        ch = command[i]

        # Backslash escapes: skip next char when outside single quotes
        # (inside single quotes, backslash is literal in shell)
        if ch == "\\" and not in_single and i + 1 < len(command):
            i += 2
            continue

        # Toggle quote state
        if ch == "'" and not in_double:
            in_single = not in_single
            i += 1
            continue
        if ch == '"' and not in_single:
            in_double = not in_double
            i += 1
            continue

        # Only single quotes suppress substitution; double quotes do NOT
        if not in_single:
            if ch == "$" and i + 1 < len(command) and command[i + 1] == "(":
                return True
            if ch == "`":
                return True

        i += 1
    return False


def has_command_separator(command: str) -> bool:
    """Check if command may run a second command.

    True for ``;``, ``&``, ``|``, ``(``, or a newline outside quotes,
    since a caller that judges a command by its first words must not
    vouch for the rest. Also True for ``$'...'`` and a ``#`` comment,
    whose quote characters do not pair the way this scan reads them, so
    a separator after one could look quoted.

    A redirect such as ``2>&1``, a heredoc, and a single command using
    ``$'...'`` therefore count too, which costs a dialog and never an
    approval.

    >>> has_command_separator("git commit -m 'x' && gh pr merge 1")
    True
    >>> has_command_separator("git commit -m 'x'; git branch -D foo")
    True
    >>> has_command_separator("git commit -m 'x' | tee log")
    True
    >>> has_command_separator("git commit -m 'x'\\ngit branch -D foo")
    True

    >>> has_command_separator("git commit -F <(git branch -D foo)")
    True
    >>> has_command_separator("git commit -m $'Don\\\\'t' && gh pr merge 1")
    True
    >>> has_command_separator("git commit -m 'x' # don't\\ngh pr merge 1")
    True

    Quoted and escaped separators, a line continuation, and an issue number:
    >>> has_command_separator("gh pr create --body 'a && b; c\\nd | e'")
    False
    >>> has_command_separator('git commit -m "a && \\\\"b\\\\"; c"')
    False
    >>> has_command_separator("git commit -m 'don'\\\\''t; stop'")
    False
    >>> has_command_separator("gh pr create \\\\\\n  --title 'x'")
    False
    >>> has_command_separator("git commit -m 'Fix #1' -m o/r#1")
    False
    """
    quote = ""
    i = 0
    while i < len(command):
        ch = command[i]
        if ch == "\\" and quote != "'":
            i += 2
            continue
        if quote:
            if ch == quote:
                quote = ""
        elif command.startswith("$'", i):
            return True
        elif ch == "#" and command[i - 1:i].isspace():
            return True
        elif ch in "'\"":
            quote = ch
        elif ch in ";&|(\n":
            return True
        i += 1
    return False


def approve_and_exit():
    """Print the JSON approval decision and exit."""
    print(json.dumps({
        "hookSpecificOutput": {
            "hookEventName": "PermissionRequest",
            "decision": {"behavior": "allow"}
        }
    }))
    sys.exit(0)


def read_hook_input():
    """Read and parse JSON from stdin. Returns (tool_name, command).

    Returns empty strings on parse failure.
    """
    try:
        data = json.load(sys.stdin)
    except (json.JSONDecodeError, ValueError):
        return "", ""
    return (
        data.get("tool_name", ""),
        data.get("tool_input", {}).get("command", ""),
    )
