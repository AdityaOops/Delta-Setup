#!/usr/bin/env bash
# Rebuild skills/delta-setup/ (references + scripts) from kit/, then dist/delta-setup-skill.zip.
# SKILL.md itself is hand-written and kept as is.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
KIT="$ROOT/kit"; SK="$ROOT/skills/delta-setup"
rm -rf -- "$SK/references" "$SK/scripts"
mkdir -p "$SK/references" "$SK/scripts"
cp "$KIT/DELEGATION.md" "$SK/references/DELEGATION.md"
cp "$KIT/AGENTS.md" "$SK/references/AGENTS.template.md"
cp "$KIT/REGISTRY.example.md" "$SK/references/REGISTRY.template.md"
cp "$KIT/.agents/mcp_config.example.json" "$SK/references/mcp_config.example.json"
for s in plan-and-grill decision-scorer swarm-dispatcher session-audit discover-decide-produce asset-factory; do
  # drop the sub-skill's frontmatter so only SKILL.md registers as a skill
  awk 'NR==1 && /^---$/ {fm=1; next} fm && /^---$/ {fm=0; next} !fm' "$KIT/.agents/skills/$s/SKILL.md" > "$SK/references/$s.md"
done
cp "$KIT/.agents/skills/decision-scorer/scripts/score_batch.py" "$SK/scripts/score_batch.py"
cp "$KIT/.agents/skills/decision-scorer/questions.example.json" "$SK/scripts/questions.example.json"
cp "$KIT/.agents/skills/decision-scorer/rows.example.jsonl" "$SK/scripts/rows.example.jsonl"
cp "$KIT/.agents/skills/swarm-dispatcher/scripts/worktree-preflight.sh" "$SK/scripts/worktree-preflight.sh"
chmod +x "$SK/scripts/worktree-preflight.sh"
mkdir -p "$ROOT/dist"; rm -f "$ROOT/dist/delta-setup-skill.zip"
(cd "$ROOT/skills" && zip -rq -X "$ROOT/dist/delta-setup-skill.zip" delta-setup -x '*/__pycache__/*')
echo "built skills/delta-setup and dist/delta-setup-skill.zip"
