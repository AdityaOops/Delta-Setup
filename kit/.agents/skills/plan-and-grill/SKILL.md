---
name: plan-and-grill
description: Use before any ambiguous, architectural or multi-file task. Interviews the user one question at a time to close every unknown, then writes a reviewable plan. Never edits files.
---

# Plan and grill

Equivalent to stacking `/plan /grill-me <task>` in Antigravity.

1. Read AGENTS.md, REGISTRY.md and the files the task names. List what you know.
2. Build an unknowns table: known knowns, known unknowns, assumptions you are tempted to make, risks.
3. Ask ONE question at a time, most decisive first. Offer 2-3 options with your recommendation.
   Stop asking when every unknown that changes the design is closed.
4. Write the plan: goal, non-goals, interfaces, steps. Tag each step with its DELEGATION.md role,
   its OWNS files and its DONE WHEN command.
5. Stop. Wait for approval. Do not edit any file in this skill.

Output: the unknowns table (resolved), then the plan table.
