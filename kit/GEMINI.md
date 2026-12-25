<!-- Antigravity / Gemini adapter.
     Antigravity already reads AGENTS.md AND GEMINI.md and adds them together.
     Do NOT import AGENTS.md here, or every rule loads twice and eats the 20,000-token rules budget. -->
- Orchestrator: set planner and executor in Settings > Models > Orchestrator Settings (App),
  or with /model then Tab (CLI). /effort does not apply while Orchestrator is selected.
- Skills: .agents/skills/<name>/SKILL.md. MCP: .agents/mcp_config.json (copy from the example, stays off until edited).
- Gemini CLI (not Antigravity): add AGENTS.md to context.fileName in settings.json so it reads the canonical rules.
