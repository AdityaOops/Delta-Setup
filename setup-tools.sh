#!/usr/bin/env bash
# Optional tools the video uses, installed from their official sources, one at a time, only when you ask.
#   ./setup-tools.sh               list every tool, its official source and status (installs nothing)
#   ./setup-tools.sh <tool> ...    install the named tools; asks y/N before each command
# Tools: t3code claude-code codex genai-sdk apify-mcp antigravity ardia
# No keys are stored. MCP entries stay disabled in .agents/mcp_config.json until you edit them.
set -euo pipefail

cmd_t3code='curl -fsSL https://t3.codes/install.sh | sh'
cmd_claude_code='npm install -g @anthropic-ai/claude-code'
cmd_codex='npm install -g @openai/codex'
cmd_genai_sdk='python3 -m pip install --user google-genai'

info() {
  case "$1" in
    t3code)      echo "T3 Code | control plane for coding agents | https://github.com/pingdotgg/t3code | $cmd_t3code" ;;
    claude-code) echo "Claude Code | Anthropic coding agent | https://docs.anthropic.com/en/docs/claude-code | $cmd_claude_code" ;;
    codex)       echo "Codex CLI | OpenAI coding agent | https://github.com/openai/codex | $cmd_codex" ;;
    genai-sdk)   echo "Google GenAI SDK | Gemini API client (Decisions, image, video models) | https://ai.google.dev/gemini-api/docs | $cmd_genai_sdk" ;;
    apify-mcp)   echo "Apify MCP | structured web data for discovery | https://github.com/apify/apify-mcp-server | nothing to install: runs via npx (Node 22+) or the hosted https://mcp.apify.com; entry is in .agents/mcp_config.example.json, disabled" ;;
    antigravity) echo "Google Antigravity (App + agy CLI) | agentic IDE | https://antigravity.google/docs/install | download from the official page (no scripted install here)" ;;
    ardia)       echo "Ardia Browser | CLI-driven browser from the video | not verified | no official source confirmed; not installed by this script" ;;
    *) return 1 ;;
  esac
}
ALL="t3code claude-code codex genai-sdk apify-mcp antigravity ardia"

if [ "$#" -eq 0 ]; then
  printf '%-12s %s\n' TOOL "NAME | PURPOSE | OFFICIAL SOURCE | INSTALL"
  for t in $ALL; do printf '%-12s %s\n' "$t" "$(info "$t")"; done
  echo; echo "Install with: $0 <tool> [tool...]"
  exit 0
fi

for t in "$@"; do
  info "$t" >/dev/null || { echo "unknown tool: $t (choose from: $ALL)" >&2; exit 2; }
  var="cmd_${t//-/_}"; cmd="${!var:-}"
  if [ -z "$cmd" ]; then echo "$t: $(info "$t" | cut -d'|' -f3-)"; continue; fi
  echo "$t will run: $cmd"
  read -r -p "Run it? [y/N] " ans
  case "$ans" in y|Y|yes) bash -c "$cmd" ;; *) echo "skipped $t" ;; esac
done
