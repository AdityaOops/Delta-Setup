---
name: delta-setup
description: Multi-model agent operating system from the "Master 95% of Google Antigravity" video. Use when planning or running any multi-step build, research or automation task, when splitting work across models or parallel workers, when bulk-scoring many yes/no or rubric checks, when setting up AGENTS.md rules for a project, or when auditing past sessions to improve rules.
---

# delta-setup

One way of working that runs the same in Cowork, Claude Code, Antigravity, Codex or any harness that reads
SKILL.md. Read only the reference a step needs; do not load them all.

## Core rules (always)

1. Zero assumptions: if a fact is missing, ask one question at a time. Never invent IDs, paths or numbers.
2. Deterministic code decides anything high-stakes. A model may propose; code or a person approves.
3. Route every step by its cognitive shape (table below), not one model for everything.
4. Show evidence before saying done: command output, test results, the inspected file. Say what was not checked.
5. Stop at logins, CAPTCHAs, payments, terms pages and anything irreversible; hand those to the human.
6. No secrets in files, prompts or logs. Data goes only to services the user has approved.

## Routing (per step)

| If the step... | Role | Do this |
| --- | --- | --- |
| can be decided by code | CODE | Write the code |
| is 10+ yes/no or rubric judgments on one input | SCORER | Read `references/decision-scorer.md`, use `scripts/score_batch.py` |
| has an unclear outcome or approach | PLANNER | Read `references/plan-and-grill.md` first |
| has an approved plan and known files | EXECUTOR | Hand off with the contract in `references/DELEGATION.md` section 3 |
| is mechanical with an obvious result | FAST | Cheapest capable model |
| is irreversible, external, or about money or people | HUMAN | Ask |

Full roles, handoff contract, parallel rules and verification gates: `references/DELEGATION.md`.

## Playbooks (read when the trigger fits)

| Trigger | Read |
| --- | --- |
| Ambiguous or architectural task | `references/plan-and-grill.md` |
| Many judgments to score | `references/decision-scorer.md` + `scripts/` |
| Work that can run in parallel | `references/swarm-dispatcher.md` + `scripts/worktree-preflight.sh` |
| Weekly review or "/learn" | `references/session-audit.md` |
| Research or document pipeline | `references/discover-decide-produce.md` |
| Producing reports, drawings, images or video | `references/asset-factory.md` |

Paths in the playbooks written as `.agents/skills/<name>/scripts/...` or `scripts/...` mean this skill's `scripts/` folder.

## Setting up a project's rules

When the user wants project rules: copy `references/AGENTS.template.md` to the project as `AGENTS.md`
(keep it under 60 lines and far under 24,000 bytes), `references/REGISTRY.template.md` as `REGISTRY.md`, and
`references/mcp_config.example.json` to `.agents/` (servers stay disabled until edited). Fill placeholders by
asking, never by guessing. In Antigravity do not import AGENTS.md from GEMINI.md: both are read, so rules
would load twice.

## Kickoff

For any multi-step task, start with: classify every step (CODE / SCORER / PLANNER / EXECUTOR / FAST / HUMAN),
show the plan as a table with role, owned files and the DONE WHEN command per step, and wait for approval
before editing anything.
