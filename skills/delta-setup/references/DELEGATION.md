# DELEGATION.md — how any harness splits work across several models

Read this before any task with more than one step. It works in Antigravity, Claude Code, Cowork,
Codex, Muse Code, T3 Code threads or a plain chat: only the model names change (fill them in REGISTRY.md).

## 1. The five roles

| Role | Job | Typical model | Never use it for |
| --- | --- | --- | --- |
| PLANNER | Explore, decide, write the plan, review results, handle friction | Top reasoning tier (Antigravity: Gemini 4 Neon/Carbon or Claude Opus; Claude Code: Opus) | File lookups, boilerplate, routine edits |
| EXECUTOR | Search, edit files, run builds and tests from an approved plan | Fast capable tier (Gemini 4 Hydrogen, Claude Sonnet) | Open design questions |
| FAST | Docs, renames, formatting, clear unit tests, small scripts | Cheapest tier (Hydrogen low effort, Claude Haiku) | Anything needing judgment |
| SCORER | Many yes/no, choice or rubric questions over one input | A decision model (e.g. gemini-decision-2) or deterministic code | Generating text |
| HUMAN | Approvals, anything irreversible, anything leaving the company | You | — |

In Antigravity, PLANNER + EXECUTOR together is the Orchestrator setting. Elsewhere, run the planner in the
main thread and spawn executor subagents.

## 2. Routing rule (apply per step, not per task)

1. Can deterministic code decide it? -> write code. Done. (Always first for high-stakes checks.)
2. Is it 10+ structured judgments about the same input? -> SCORER via the decision-scorer skill.
3. Is the outcome or approach unclear? -> PLANNER, using the plan-and-grill skill first.
4. Is there an approved plan with known files? -> EXECUTOR.
5. Is it mechanical with an obvious result? -> FAST.
6. Is it irreversible, external, or about money, people or company data leaving? -> HUMAN.

## 3. Handoff contract (planner -> executor)

Every delegated step must carry all of these, or the executor refuses it and asks:

```
STEP: <id> ROLE: EXECUTOR|FAST
GOAL: <one sentence, observable result>
OWNS: <files it may change>        READS: <files it may read>
INTERFACE: <function names, schemas or formats it must keep>
DONE WHEN: <exact command> exits 0 and <expected output>
RETRIES: 2, then stop and return the exact error log
RETURN: diff summary, test output, open questions (no full files)
```

## 4. Parallel work

- Only parallelise steps whose OWNS lists do not overlap.
- One git worktree per worker. Run `.agents/skills/swarm-dispatcher/scripts/worktree-preflight.sh` first
  (copies gitignored .env files, runs a smoke test). New worktrees do not copy .env by themselves.
- Max 4 workers unless the plan justifies more. The main thread stays a dispatcher: goals, interfaces, reviews.
- Merge in dependency order; run the full test suite after each merge.

## 5. Verification gates (adversarial, bounded)

1. Proposer (EXECUTOR) produces the change plus evidence.
2. Challenger (a different model or a fresh thread) tries to break it: missing cases, wrong assumptions.
3. Referee (PLANNER or deterministic tests) decides. Max 3 rounds, then escalate to HUMAN with the logs.
Use a different model for Challenger than Proposer where possible; same-model review misses the same things.

## 6. Context hygiene

- Main thread under ~75% of the context window; summarise and start fresh beyond that.
- Load skills by name only when needed. Point to files (@path) instead of pasting them.
- Re-pin entry-point files after any compaction.

## 7. Cost check

- Review quota or usage weekly (/usage in Antigravity and Claude Code).
- If a long thread that switches models a lot costs more than a single model would, run that thread on one model.

## 8. Copy-paste kickoff prompt

```
Follow AGENTS.md and DELEGATION.md. Task: <task>.
First classify every step with the routing rule (CODE / SCORER / PLANNER / EXECUTOR / FAST / HUMAN).
Show the plan as a table with role, owned files and the DONE WHEN command for each step.
Do not edit anything until I approve the plan.
```
