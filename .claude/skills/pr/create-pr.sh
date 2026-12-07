#!/usr/bin/env bash
# Usage: create-pr.sh <repo-dir> <base> <title> <body-file> [--draft]
set -euo pipefail
repo=$1 base=$2 title=$3 body=$4 draft=${5:-}
cd "$repo"
branch=$(git branch --show-current)
[[ -n $branch && $branch != "$base" ]] || { echo "create-pr: on '$branch', need a feature branch off '$base'" >&2; exit 1; }
[[ -s $body ]] || { echo "create-pr: body file '$body' missing or empty" >&2; exit 1; }
head -1 "$body" | grep -qE '^AB#[0-9]+$' || echo "create-pr: warning: body first line is not AB#<ticket>" >&2

existing=$(gh pr list --head "$branch" --state open --json url --jq '.[0].url // empty')
if [[ -n $existing ]]; then
  echo "create-pr: PR already open for $branch" >&2
  echo "$existing"
  exit 0
fi

git push -q -u origin "$branch"
gh pr create --base "$base" --head "$branch" --title "$title" --body-file "$body" ${draft:+--draft}
