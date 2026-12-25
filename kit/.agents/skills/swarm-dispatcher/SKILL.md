---
name: swarm-dispatcher
description: Use when a task can be split across parallel workers (subagents, /swarm, T3 Code threads). Assigns disjoint file ownership, preflights one git worktree per worker, caps retries, merges in order.
---

# Swarm dispatcher

The main thread is the dispatcher. It sets goals, interfaces and review gates. It does not do the edits.

1. Split the approved plan into at most 4 workers. Each gets a DELEGATION.md handoff contract.
   No file may appear in two OWNS lists; if it must, those steps run in sequence instead.
2. Show the split table (worker, goal, OWNS, READS, DONE WHEN) and wait for approval.
3. For each worker, preflight its worktree:
   `bash .agents/skills/swarm-dispatcher/scripts/worktree-preflight.sh <repo> <branch> <worktree-dir> "<smoke command>"`
   It creates the worktree if missing, copies gitignored .env* files (new worktrees never get them),
   and runs the smoke command. Do not start a worker whose preflight failed.
4. Workers retry at most 2 times, then return the exact error log.
5. Merge back in dependency order. Run the full test suite after each merge. Remove finished worktrees
   with `git worktree remove <dir>` only after their branch is merged.

Report: one line per worker (merged / failed with reason), then the full-suite result.
