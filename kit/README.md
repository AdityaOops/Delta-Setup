# Agent kit — one rulebook for every harness

Built Dec 25, 2026 from a breakdown of "Master 95% of Google Antigravity In 17min" (@EXM7777),
checked against Antigravity's own docs. Works in Antigravity, Claude Code, Cowork, Codex, Muse Code,
T3 Code threads, or any harness that reads AGENTS.md or can be pointed at it.

## What is inside

| File | What it is | Who reads it |
| --- | --- | --- |
| AGENTS.md | Canonical rules, under 60 lines | Every harness |
| CLAUDE.md | Two-line adapter: `@AGENTS.md` + Claude notes | Claude Code |
| GEMINI.md | Antigravity notes only (Antigravity already reads AGENTS.md; importing it would load rules twice) | Antigravity, Gemini CLI |
| DELEGATION.md | How to split work across models: roles, routing rule, handoff contract, parallel work, verification gates | Every harness |
| REGISTRY.example.md | Project data (IDs, paths, approved services, model names) kept out of the rules | Every harness |
| .agents/skills/ | Six skills loaded on demand (below) | Antigravity (.agents/skills), Claude Code (via .claude/skills link) |
| .agents/mcp_config.example.json | MCP template, every server disabled | Antigravity |
| install.sh / install.ps1 | Copy the kit into a repo and link .claude/skills | You |

Skills: plan-and-grill (interview then plan, no edits) · decision-scorer (code checks first, decision model for
fuzzy ones, fixed thresholds) · swarm-dispatcher (disjoint ownership, worktree preflight) · session-audit
(/learn: repeated corrections become approved rule edits) · discover-decide-produce (three reviewed stages) ·
asset-factory (draft, inspect, then final).

## Install

macOS / Linux / Git Bash:
```
unzip agent-os.zip && ./agent-os/install.sh /path/to/your-repo --with-mcp-template
```
Windows PowerShell:
```
Expand-Archive agent-os.zip -DestinationPath . ; .\agent-os\install.ps1 -Target C:\path\to\your-repo -WithMcpTemplate
```
Existing files are never overwritten unless you pass --force / -Force (the old file is kept as .bak).

## Per-harness notes

- Antigravity: reads AGENTS.md and GEMINI.md from the workspace and ~/.gemini/, adds them together, cuts any
  file over 24,000 bytes, and demotes the largest files to pointers once active rules pass 20,000 tokens.
  Skills: .agents/skills/. MCP: .agents/mcp_config.json. Orchestrator: Settings > Models > Orchestrator Settings.
- Claude Code: reads CLAUDE.md, which imports AGENTS.md. Skills through the .claude/skills link.
- Cowork / Claude apps: upload a skill folder from .agents/skills as a skill; paste AGENTS.md + DELEGATION.md
  into project instructions.
- Copilot Studio / Databricks Genie or any tool with one instruction box: paste AGENTS.md, then DELEGATION.md
  sections 1-3; keep REGISTRY data in its own knowledge file.
- T3 Code: point every thread at the repo after install; each thread can use a different harness.
- Global use: copy AGENTS.md to ~/.gemini/AGENTS.md (Antigravity) or reference it from ~/.claude/CLAUDE.md.

## Decision scorer quick test
```
cd your-repo/.agents/skills/decision-scorer
python3 scripts/score_batch.py plan --questions questions.example.json --rows rows.example.jsonl
```

## Safety defaults baked in
No API keys or secrets anywhere. No network calls from any script. MCP servers off until you edit them.
Company or client data only goes to services you list as approved in REGISTRY.md.
