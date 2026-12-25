---
name: session-audit
description: Use weekly (or on "/learn") to turn repeated corrections from recent sessions into small, approved edits to AGENTS.md or a skill. Never writes rules without approval.
---

# Session audit (/learn)

1. Read the session logs or transcripts the user points to (default: the last 7 days).
2. Find corrections the user made 2 or more times. Quote the user's exact words and the session.
3. Group them by cause: missing fact, wrong command, wrong routing, rule ignored, rule wrong.
4. For each group propose the smallest fix as a diff:
   - a fact every task needs -> AGENTS.md (only if it stays under 60 lines)
   - a runbook detail -> the relevant skill
   - project data -> REGISTRY.md
   - a routing mistake -> DELEGATION.md
5. Also list rules nobody needed in 7 days as candidates to move into a skill.
6. Apply nothing until the user approves each diff. Then show `wc -l AGENTS.md` and `wc -c AGENTS.md`.

Also report usage where the harness shows it (/usage, /context): which threads cost most and why.
