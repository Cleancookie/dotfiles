---
name: pr
description: The ONLY way to open a GitHub pull request in any repo — raw `gh pr create` is blocked by a hook. Builds a house-style PR (AB#XXXX first line, terse lowercase bullets, Summary + optional Root cause/Why + Test plan, Generated with Claude Code footer), pushes and creates it via one allow-listed script so no permission prompt fires. Use whenever a PR is about to be opened — user says "make/raise/open a PR", "ship it", "push and PR", or work on a feature branch is committed and ready (commit-per-prompt flow).
---

# PR Skill

## Quick start

Invoke whenever a PR is to be opened. Infer ticket from args, branch name or conversation, then follow the workflow.

## Workflow

Every Bash call MUST be a single plain command — no `cd X &&`, no `;` chains, no heredocs, no `$(...)`. Compound commands fall outside the allow list and prompt the user.

1. **Get ticket number** — args, `git -C <repo> branch --show-current`, or conversation
2. **Look up ticket** — `az boards work-item show --id <n> --query "fields.{title:\"System.Title\",type:\"System.WorkItemType\",state:\"System.State\"}"`. Skip if no ticket
3. **Build PR body** — template below; write it with the Write tool to `<scratchpad>/pr-body.md`
4. **Push + create** — one command, nothing chained:
   `~/.claude/skills/pr/create-pr.sh <repo-dir> <base> "<title>" <scratchpad>/pr-body.md [--draft]`
   - checks the branch is not the base, warns if body lacks `AB#` first line
   - if a PR is already open for the branch it prints that URL and stops
   - otherwise `git push -u` then `gh pr create`; prints the PR URL
5. **Wait for checks** — `gh pr checks <pr-number> --repo <owner/repo> --watch` — report pass/fail
6. **Ticket state** — if still New, tell the user and offer the azure-boards skill to move it

## PR title format

```
AB#<ticket> <gitmoji> <short description>
```

Same gitmoji convention as commits (🐛 bug, ✨ feature, ♻️ refactor, etc.).

## PR body template

```
AB#<ticket>

## Summary
- <what changed, factual, lowercase>
- <second point if needed>

## Root cause / Why
- <for bugs: what caused it; for features: why it was needed>

## Test plan
- [ ] <concrete scenario>
- [ ] <second scenario>

🤖 Generated with [Claude Code](https://claude.com/claude-code)
```

**Rules:**
- `AB#XXXX` must be the very first line — the Azure Boards bot requires it in the body to auto-link
- Terse lowercase bullets only — no prose paragraphs, no bold field labels inside bullets
- Root cause/Why section is optional — include for bugs and non-obvious changes
- Test plan section is optional
- Keep the 🤖 Generated with Claude Code footer as the last line

## Notes

- Base branch is `main` for G4C repos
- If no ticket exists, omit the `AB#` line entirely but let the user know
