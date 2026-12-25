# Copy-paste prompts

Replace anything in <angle brackets>. Each prompt matches a technique in [GUIDE.md](GUIDE.md).

## 1. Split a long instruction file into AGENTS.md + skills + registry
```text
Read my current instruction file at <path>. Split it into:
1) AGENTS.md: under 60 lines, only facts and rules every task needs (repo map, exact commands, hard guardrails, routing defaults).
2) One .agents/skills/<name>/SKILL.md per repeatable runbook, each with YAML frontmatter (name, and a description that says exactly when to use it) and a body under 150 lines.
3) REGISTRY.md for project data (IDs, paths, schedules). No data in AGENTS.md or skills.
Show a table of every original section and where it went. Change no rule's meaning. Flag conflicting rules before writing files.
```

## 2. Planner only
```text
Act as the planner only. Read <files>. Produce a plan with: goal, interfaces, files each step touches, and a verification command per step. Mark each step PLANNER, EXECUTOR or FAST by its cognitive shape. Do not edit files. Stop and ask me if any step needs a decision you cannot make from the files.
```

## 3. Sort checks into code and scoring
```text
Here is my check list: <paste>. Sort every check into CODE (decidable by deterministic logic on parsed data) or FUZZY (needs reading judgment). For CODE checks write the rule in code. For FUZZY checks write one yes/no question each, worded so that yes always means compliant, in the questions.json format from the decision-scorer skill. Then propose pass, fail and human-review thresholds and list any check you could not classify.
```

## 4. Weekly /learn audit
```text
Run the session-audit skill on <log folder> for the last 7 days. List corrections I made two or more times, with the session and my exact words. For each, propose the smallest edit to AGENTS.md or a named skill that would prevent it, as a diff. Keep AGENTS.md under 60 lines; if an edit would push it over, put it in a skill instead. Apply nothing until I approve each diff.
```

## 5. Dispatcher for parallel workers
```text
Act as dispatcher. Split <task> into at most 4 workers with disjoint file ownership. For each worker give: goal, files it owns, files it may read, the interface it must keep, and the test command that proves it is done. Do not start workers until I approve the split. After approval, run worktree-preflight.sh for each and report any failure before spawning.
```

## 6. Plan and grill before ambiguous work
```text
Use the plan-and-grill skill for <task>. Ask me one question at a time, most decisive first, with your recommended answer. When nothing that changes the design is still open, write the plan table with role, owned files and DONE WHEN for each step. Do not edit anything.
```

## 7. Discover, decide, produce
```text
For <goal>, run three separate stages and stop between each for my review. 1) Discover: structured sources first; a browser only for missing fields; stop at any login or CAPTCHA. Output JSONL with a source for every record. 2) Decide: deterministic checks in code, then the decision-scorer skill for fuzzy ones; show the review band. 3) Produce: draft outputs at low resolution for approved records only.
```

## Kickoff for any task
```text
Follow AGENTS.md and DELEGATION.md. Task: <task>.
First classify every step with the routing rule (CODE / SCORER / PLANNER / EXECUTOR / FAST / HUMAN).
Show the plan as a table with role, owned files and the DONE WHEN command for each step.
Do not edit anything until I approve the plan.
```
