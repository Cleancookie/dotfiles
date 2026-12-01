---
name: bump-terraform
description: Retrigger the terraform plan or apply workflows in ~/projects/terraform via `gh workflow run`. Use when the user asks to "bump terraform", "retrigger terraform plan", "rerun the apply", "kick off the terraform workflow", or when a Merge Apply failed (transient Azure error, "Plan not found on PR", stale plan).
---

# Retrigger terraform workflows

The README counter bump is retired (commit 4788edc). `**.md` is in the workflows' `paths-ignore`, so README edits trigger nothing. Use `workflow_dispatch` instead. See the README "Continuous integration" section for the current behaviour.

## Pick the workflow

| Need | Command |
|---|---|
| See what main would do now | `gh workflow run "PR Plan" --ref main` |
| Merge Apply failed or refused (transient error, `Plan not found on PR`, stale plan) | `gh workflow run "Merge Apply" --ref main` |

## Manual apply is unreviewed

A manual Merge Apply runs with `auto_approve`. Nobody reviews that plan. Before running it you MUST:

1. `git fetch origin && git log -1 --oneline origin/main`: confirm main is the commit you expect.
2. Check no teammate terraform PR is mid-apply (`gh pr list --state open`, recent `gh run list --branch main`). One apply at a time.
3. Show the user the latest plan for main (from the failed apply's log or a `PR Plan` dispatch) and get an explicit go.

## Watch it

```bash
sleep 15; id=$(gh run list --workflow "Merge Apply" --branch main -L 1 --json databaseId --jq '.[0].databaseId')
gh run watch $id --interval 30 > /dev/null; gh run view $id --json conclusion,jobs --jq '.conclusion, (.jobs[]|"\(.name) \(.conclusion)")'
```

Per-env result: `gh run view --job <id> --log | grep -oE 'Apply complete! [^.]*\.|Error: .*'`.

A failed apply is silent; main still claims the change is applied. Always report the per-env outcome.

## Gotchas

- `gh run rerun --failed` on a merge apply can fail with `Plan not found on PR`. Use the manual Merge Apply instead.
- `terraform fmt -diff` writes files. Use `terraform fmt -check -diff` to only look.
