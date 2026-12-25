#!/usr/bin/env bash
# Usage: worktree-preflight.sh <repo> <branch> <worktree-dir> "<smoke command>"
# Creates (or reuses) a git worktree, copies gitignored .env* files from the main checkout,
# then runs a smoke command inside it. Exit 0 = ready for a worker.
set -euo pipefail

if [ "$#" -ne 4 ]; then
  echo "usage: $0 <repo> <branch> <worktree-dir> \"<smoke command>\"" >&2
  exit 2
fi
repo=$1; branch=$2; wt=$3; smoke=$4

git -C "$repo" rev-parse --is-inside-work-tree >/dev/null

if [ -d "$wt" ] && git -C "$wt" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "reuse: worktree $wt"
elif git -C "$repo" show-ref --verify --quiet "refs/heads/$branch"; then
  git -C "$repo" worktree add "$wt" "$branch"
else
  git -C "$repo" worktree add -b "$branch" "$wt"
fi

copied=0
for f in "$repo"/.env "$repo"/.env.*; do
  [ -f "$f" ] || continue
  name=$(basename "$f")
  case "$name" in *.example|*.sample|*.template) continue ;; esac
  if [ ! -f "$wt/$name" ]; then
    cp -p "$f" "$wt/$name"
    copied=$((copied + 1))
  fi
done
echo "env files copied: $copied"

echo "smoke: $smoke"
if (cd "$wt" && bash -c "$smoke"); then
  echo "PREFLIGHT OK: $wt"
else
  echo "PREFLIGHT FAILED: $wt (do not start this worker)" >&2
  exit 1
fi
