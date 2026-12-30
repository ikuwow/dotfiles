#!/bin/bash

# Write the ikuwow-cloud plugin's hooks.json: the hooks of
# claude/settings.json plus the ones that add the shared rules.
# Usage: scripts/build_cloud_hooks.sh          write the file
#        scripts/build_cloud_hooks.sh --check  fail when the file is stale

set -eu

cd "$(dirname "$0")/.."

output=claude-plugins/ikuwow-cloud/hooks/hooks.json

# Each part holds up to 10,000 characters, so four leave room for the
# rules to grow
hooks=$(jq '
  4 as $parts
  | [range(1; $parts + 1) | {
      type: "command",
      command: "python3 \"${CLAUDE_PLUGIN_ROOT}/scripts/rules_context.py\" \(.) \($parts)"
    }] as $rules
  | {hooks: (.hooks + {
      # A resumed session still has the rules in its transcript
      SessionStart: ((.hooks.SessionStart // []) + [{matcher: "startup|clear|compact", hooks: $rules}]),
      SubagentStart: ((.hooks.SubagentStart // []) + [{hooks: $rules}])
    })}
' claude/settings.json)

if [ "${1:-}" = "--check" ]; then
  if [ "$hooks" != "$(cat "$output")" ]; then
    echo "$output is stale: run scripts/build_cloud_hooks.sh" >&2
    exit 1
  fi
else
  printf '%s\n' "$hooks" > "$output"
fi
