# delta-setup

A universal, harness-neutral agent setup: one lean rulebook (`AGENTS.md`), thin adapters for each tool,
a multi-model delegation guide, and six on-demand skills. Drop it into any repo and the same rules work in
Google Antigravity, Claude Code, Codex, Muse Code, T3 Code threads, or any harness that reads `AGENTS.md`.

## Based on the video

This setup is the system from the public video **"Master 95% of Google Antigravity In 17min"** by
@EXM7777 (Machina), rebuilt as files that work in any harness. Product claims
were checked against official documentation; see [docs/GUIDE.md](docs/GUIDE.md) for what was verified.

| Video chapter | Where it lives here |
| --- | --- |
| 00:00 Stop using it as a chat box | `kit/DELEGATION.md` roles and routing rule |
| 02:10 T3 Code, Neon vs Orchestrator, model routing | `kit/DELEGATION.md` sections 1-2, `kit/GEMINI.md` Orchestrator notes |
| 05:26 Lean AGENTS.md + 5 modular skills | `kit/AGENTS.md`, `kit/.agents/skills/` |
| 08:15 Discovery via MCP and a CLI browser | `discover-decide-produce` skill, `kit/.agents/mcp_config.example.json` |
| 11:42 Decisions API scoring with 0 output tokens | `decision-scorer` skill + `score_batch.py` |
| 13:32 Parallel workers (/swarm), image then video | `swarm-dispatcher` skill + `worktree-preflight.sh`, `asset-factory` skill |

Two additions on top of the video, both from Antigravity's own docs: a short repo-level AGENTS.md alongside
any global one (rules from both are combined), and a `plan-and-grill` skill (the `/plan /grill-me` stack)
before ambiguous work. The `session-audit` skill adds a weekly `/learn` audit that turns repeated corrections into rule edits.

## Repository layout

| Path | What it is |
| --- | --- |
| `kit/` | The installable kit (the files that get copied into your project) |
| `kit/AGENTS.md` | Canonical rules, under 60 lines; fill in the placeholders |
| `kit/CLAUDE.md` | Claude Code adapter (`@AGENTS.md` import) |
| `kit/GEMINI.md` | Antigravity notes only; it must not import AGENTS.md (Antigravity already reads both, so rules would load twice) |
| `kit/DELEGATION.md` | How to split work across models: roles, routing rule, handoff contract, parallel work, verification gates |
| `kit/REGISTRY.example.md` | Project data kept out of the rules |
| `kit/.agents/skills/` | plan-and-grill, decision-scorer, swarm-dispatcher, session-audit, discover-decide-produce, asset-factory |
| `kit/.agents/mcp_config.example.json` | MCP template, every server disabled |
| `kit/install.sh`, `kit/install.ps1` | Installers for macOS/Linux and Windows |
| `docs/GUIDE.md` | The techniques, ranked, with steps and the reasoning behind each |
| `docs/PROMPTS.md` | Copy-paste prompts for each technique |
| `skills/delta-setup/` | The whole system as one Agent Skill (SKILL.md + references + scripts) |
| `dist/agent-os.zip` | The kit as a single download |
| `dist/delta-setup-skill.zip` | The skill, ready to upload to Cowork or any Claude app |
| `setup-tools.sh`, `setup-tools.ps1` | Optional installer for the tools the video uses |
| `tests/build_zip.sh`, `tests/build_skill.sh` | Rebuild the zips and the skill from `kit/` |
| `tests/run_tests.sh`, `tests/run_tests.ps1` | Self-tests for both installers, the scorer and the worktree preflight |
| `.github/workflows/test.yml` | CI on Linux, macOS and Windows |

## Install into a project

macOS / Linux / Git Bash:
```bash
git clone https://github.com/<owner>/delta-setup.git
./delta-setup/kit/install.sh /path/to/your-project --with-mcp-template
```

Windows PowerShell:
```powershell
git clone https://github.com/<owner>/delta-setup.git
.\delta-setup\kit\install.ps1 -Target C:\path\to\your-project -WithMcpTemplate
```

Or download `dist/agent-os.zip`, unzip it, and run `agent-os/install.sh` (or `install.ps1`) the same way.

The installer never overwrites existing files unless you pass `--force` / `-Force` (the old file is kept as
`.bak`), links `.claude/skills` to `.agents/skills` (junction on Windows, `--copy-skills` to copy instead), and
makes no network calls.

## Use it as a skill (Cowork, Claude apps, Claude Code, any SKILL.md harness)

The whole system is also packaged as one skill: `skills/delta-setup/`. `SKILL.md` holds the core rules and the
routing table; the six playbooks, the delegation guide and the scripts sit beside it and load only when needed.

| Where | How |
| --- | --- |
| Cowork / Claude apps | Upload `dist/delta-setup-skill.zip` as a skill in your skills settings |
| Claude Code (one project) | Copy `skills/delta-setup` to `<project>/.claude/skills/delta-setup` |
| Claude Code (all projects) | Copy `skills/delta-setup` to `~/.claude/skills/delta-setup` |
| Antigravity | Copy `skills/delta-setup` to `<project>/.agents/skills/delta-setup` or `~/.gemini/config/skills/delta-setup` |
| Other harnesses | Point the harness at `skills/delta-setup/SKILL.md` |

Use either the kit (rules installed into a repo) or the skill (rules carried with you); both follow the same text.

## Tools the video uses (optional, one command)

Third-party apps are not copied into this repo. `setup-tools.sh` (or `setup-tools.ps1` on Windows) lists each
tool with its official source and installs only the ones you name, asking before every command:

```bash
./setup-tools.sh                     # list, installs nothing
./setup-tools.sh t3code claude-code  # install named tools from their official sources
```

| Tool | Role in the video | Official source | How it's set up |
| --- | --- | --- | --- |
| Google Antigravity (App + agy CLI) | Main agent IDE, Orchestrator | https://antigravity.google/docs/install | Download from the official page |
| T3 Code | Control plane across harnesses | https://github.com/pingdotgg/t3code | Official install script |
| Claude Code | Second harness | https://docs.anthropic.com/en/docs/claude-code | npm |
| Codex CLI | Third harness | https://github.com/openai/codex | npm |
| Google GenAI SDK | Gemini API: Decisions, image and video models | https://ai.google.dev/gemini-api/docs | pip |
| Apify MCP (MIT) | Structured web data for discovery | https://github.com/apify/apify-mcp-server | Disabled entry in the MCP template; runs via npx or the hosted server |
| Ardia Browser | CLI-driven browser | Not verified | Not installed; add it yourself if you use it |

Each tool keeps its own license and terms; installing one means accepting them with that vendor.

## After installing

1. Fill the `<placeholders>` in `AGENTS.md` (project, repo map, exact commands).
2. Rename `REGISTRY.example.md` to `REGISTRY.md` and fill in model names and approved external services.
3. Start any task with the kickoff prompt at the end of `DELEGATION.md`.
4. Run the `session-audit` skill weekly to turn repeated corrections into small rule edits.

Per-harness notes are in [kit/README.md](kit/README.md).

## Test

```bash
bash tests/run_tests.sh            # macOS / Linux / Git Bash
```
```powershell
.\tests\run_tests.ps1               # Windows PowerShell 5.1 or PowerShell 7
```
GitHub Actions runs both on every push: Linux (bash + PowerShell 7), macOS (bash), and Windows
(Windows PowerShell 5.1 and PowerShell 7, including the real junction for `.claude/skills`).

## Safety defaults

No API keys or secrets anywhere. No script makes network calls. MCP servers stay off until you edit them.
Data goes only to external services you list as approved in `REGISTRY.md`.

## License

MIT, see [LICENSE](LICENSE). The tools installed by `setup-tools.sh` / `setup-tools.ps1` keep their own licenses.
