# AGENTS.md — canonical rules (single source of truth)

<!-- Keep under 60 lines and far under 24,000 bytes. Every harness reads this file.
     Project data goes in REGISTRY.md. Runbooks go in .agents/skills/. -->

## Project
- Name: <project name>. Purpose: <one line>.
- Repo map: <dir> = <what lives there>; <dir> = <what lives there>.
- Data and IDs: see REGISTRY.md. Never hard-code them in rules or skills.

## Commands (exact, copy-paste)
- Install: `<command>`
- Build: `<command>`
- Test (fast): `<command>`
- Test (full): `<command>`
- Lint/format: `<command>`

## Hard guardrails
- Zero assumptions: if a fact is missing, ask one question at a time. Never invent IDs, paths, specs or numbers.
- Deterministic code decides anything high-stakes. Models may propose; code or a person approves.
- No secrets in files, prompts or logs. No network calls to services not listed in REGISTRY.md.
- Company or client data goes only to services approved for it.
- Never skip, disable or weaken a test to get green. Never rewrite shared git history.
- Stop at any login, CAPTCHA, paywall, payment or terms page and hand back to the human.

## How work is split
- Follow DELEGATION.md: route each step by cognitive shape (PLANNER / EXECUTOR / FAST / SCORER).
- Ambiguous or architectural work: run the plan-and-grill skill before editing anything.
- Parallel work: run the swarm-dispatcher skill (disjoint file ownership, worktree preflight).
- Bulk yes/no or rubric judgment over 10+ items: run the decision-scorer skill, never a chat loop.

## Definition of done
- Show real evidence: command output, test results, `git diff --stat`, or the inspected file.
- Say plainly what was not verified.
- Keep the main thread lean: summarise, don't paste whole files; start a fresh thread for unrelated work.

## Skills (loaded on demand from .agents/skills/)
- plan-and-grill · decision-scorer · swarm-dispatcher · session-audit · discover-decide-produce · asset-factory
