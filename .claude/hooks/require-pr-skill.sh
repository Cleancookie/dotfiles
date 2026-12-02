#!/usr/bin/env bash
# PreToolUse(Bash): block raw `gh pr create` so PRs go through the pr skill's create-pr.sh.
cmd=$(jq -r '.tool_input.command // ""')
if grep -qE '(^|[;&|(]|\$\()[[:space:]]*gh[[:space:]]+pr[[:space:]]+create' <<<"$cmd"; then
  echo "Blocked: raw 'gh pr create'. Invoke the pr skill (Skill tool, skill: \"pr\") and create the PR with ~/.claude/skills/pr/create-pr.sh as a single command." >&2
  exit 2
fi
exit 0
