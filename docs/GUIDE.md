# Techniques from the video, ranked by practical benefit

Source: "Master 95% of Google Antigravity In 17min" (@EXM7777). Claims checked on Dec 25, 2026 against the
official pages listed at the end. Copy-paste prompts for each technique are in [PROMPTS.md](PROMPTS.md).

## Verified vs not verified

| Claim | Status | Official source says |
| --- | --- | --- |
| Global and repo rules both load | Verified | AGENTS.md and GEMINI.md are read at global and workspace level and combined |
| 24 KB file cap, 20K-token rules budget | Verified | Files over 24,000 bytes are cut; active rules share 20,000 tokens; the largest files get demoted to path pointers |
| Skills in `.agents/skills/` | Verified | Workspace skills in `.agents/skills/<name>/SKILL.md`; personal ones in `~/.gemini/config/skills/` |
| Orchestrator = planner + executor | Verified | Planner (Neon by default; Carbon or Claude Opus) plans and reviews; executor (Hydrogen by default; Neon or Claude Sonnet) edits and tests. In the CLI, `/effort` does not apply to Orchestrator |
| gemini-decision-2: $0.10 per 1M input, 0 output tokens | Verified | Up to 1,000 questions per call, 262,144-token context, 120-170 ms latency |
| T3 Code drives several harnesses in worktree threads | Verified | Claude Code, Codex, Antigravity, OpenCode, Muse Code and others; desktop, web and phone |
| Orchestrator saves 24% quota | Not verified | The models page only says faster and fewer tokens than the planner alone |
| Nano Banana 3, Veo 3.1, Ardia Browser, Apify MCP specifics | Not verified | Not checked against official pages |

## Ranking

| Rank | Technique | Payoff | Kit file |
| --- | --- | --- | --- |
| 1 | Lean canonical AGENTS.md + thin adapters + on-demand skills | One rulebook for every harness, less context per turn | `AGENTS.md`, adapters, `.agents/skills/` |
| 2 | Planner/executor split by cognitive shape | Top model only where judgment is needed | `DELEGATION.md` |
| 3 | Bulk scoring on a decision model, deterministic checks first | Cheap calibrated verdicts for fuzzy checks, code for the rest | `decision-scorer` |
| 4 | Weekly `/learn` audits | Each repeated mistake becomes one small rule edit | `session-audit` |
| 5 | Dispatcher + worktree preflight | Parallel workers that don't collide or fail late on a missing `.env` | `swarm-dispatcher` |
| 6 | T3 Code as control plane | Run and approve every harness from one place, including a phone | — |
| 7 | Discover, decide, produce | Repeatable research-to-output pipeline with review gates | `discover-decide-produce`, `asset-factory` |

## 1. Lean AGENTS.md + adapters + skills

Keep AGENTS.md under 60 lines: repo map, exact commands, hard guardrails, routing defaults. Move every
multi-step runbook into a skill that loads only when its description matches. Keep project data in
REGISTRY.md. CLAUDE.md imports AGENTS.md. GEMINI.md must not, because Antigravity already reads both files
and would load every rule twice.

Steps: install the kit; split your current long instruction file into AGENTS.md + skills + REGISTRY.md;
check `wc -c AGENTS.md` stays far under 24,000.

## 2. Planner/executor split

Strong model explores, plans and reviews; fast model edits and tests; control returns to the planner on
friction. Antigravity: Settings > Models > Orchestrator Settings (App) or `/model` then Tab (CLI).
Claude Code: plan on Opus, hand the approved plan to Sonnet or Haiku subagents with exact file lists.
Check `/usage` after a week; if long threads that switch models cost more, run those on one model.

## 3. Decision-model scoring

Anything code can decide stays in code. Only fuzzy checks become yes/no, choice or score questions.
`score_batch.py plan` validates and prices the batch, `build` writes provider-neutral requests, `decide`
applies fixed thresholds (PASS / FAIL / REVIEW). Send data only to services approved for it.

## 4. /learn audits

Weekly, read recent sessions, find corrections made two or more times, propose the smallest edit to
AGENTS.md or a skill as a diff, and apply only what you approve.

## 5. Dispatcher + worktree preflight

The main thread sets goals, interfaces and review gates. Each worker gets its own worktree and a file list
no other worker touches. `worktree-preflight.sh` copies gitignored `.env` files (new worktrees never get
them) and runs a smoke test before a worker starts. Max 2 retries, then report exact logs.

## 6. T3 Code

Install it on your own machine, point every thread at a repo with the kit installed, one harness per
thread, approve diffs from any device.

## 7. Discover, decide, produce

Three stages with a human review between each: structured sources first (browser only for gaps, stop at
logins and CAPTCHAs), then scoring, then outputs drafted at low resolution and inspected before the final.

## Sources

- [Antigravity docs: Rules](https://antigravity.google/docs/rules.md)
- [Antigravity docs: Customization discovery](https://antigravity.google/docs/customization-discovery/)
- [Antigravity docs: Choose a model](https://antigravity.google/docs/models)
- [Google blog: Gemini Decision 2](https://blog.google/innovation-and-ai/models-and-research/gemini-models/gemini-decision-2/)
- [Vercel AI Gateway: Gemini Decision 2](https://vercel.com/ai-gateway/models/google/gemini-decision-2.md)
- [T3 Code README](https://github.com/pingdotgg/t3code)
