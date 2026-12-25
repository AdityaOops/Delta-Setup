#!/usr/bin/env bash
# Install the agent kit into a project folder.
# Usage: ./install.sh <target-dir> [--force] [--copy-skills] [--with-mcp-template]
#   --force             overwrite existing files (old ones kept as <name>.bak)
#   --copy-skills       copy .agents/skills into .claude/skills instead of linking (for systems without symlinks)
#   --with-mcp-template also place .agents/mcp_config.json from the disabled example (only if none exists)
# Safe to run twice. Installs nothing system-wide and makes no network calls.
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)"
target=""; force=0; copy_skills=0; mcp=0
for arg in "$@"; do
  case "$arg" in
    --force) force=1 ;;
    --copy-skills) copy_skills=1 ;;
    --with-mcp-template) mcp=1 ;;
    -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
    -*) echo "unknown option: $arg" >&2; exit 2 ;;
    *) target="$arg" ;;
  esac
done
[ -n "$target" ] || { echo "usage: $0 <target-dir> [--force] [--copy-skills] [--with-mcp-template]" >&2; exit 2; }
mkdir -p "$target"
target="$(cd "$target" && pwd)"
[ "$target" != "$src" ] || { echo "target must differ from the kit folder" >&2; exit 2; }

place() { # place <relative path>
  local rel=$1
  if [ -e "$target/$rel" ] && [ "$force" -eq 0 ]; then
    echo "skip (exists): $rel"; return
  fi
  if [ -e "$target/$rel" ]; then cp -p "$target/$rel" "$target/$rel.bak"; echo "backup: $rel.bak"; fi
  mkdir -p "$(dirname "$target/$rel")"
  cp -p "$src/$rel" "$target/$rel"
  echo "placed: $rel"
}

for f in AGENTS.md CLAUDE.md GEMINI.md DELEGATION.md REGISTRY.example.md .agents/mcp_config.example.json; do
  place "$f"
done

( cd "$src" && find .agents/skills -type f ) | while read -r rel; do place "$rel"; done
chmod +x "$target/.agents/skills/swarm-dispatcher/scripts/worktree-preflight.sh" 2>/dev/null || true

if [ "$mcp" -eq 1 ]; then
  if [ -e "$target/.agents/mcp_config.json" ]; then echo "skip (exists): .agents/mcp_config.json"
  else cp -p "$src/.agents/mcp_config.example.json" "$target/.agents/mcp_config.json"; echo "placed: .agents/mcp_config.json (all servers disabled)"; fi
fi

# Claude Code reads .claude/skills; point it at the same skills.
mkdir -p "$target/.claude"
link="$target/.claude/skills"
if [ -L "$link" ]; then
  echo "ok: .claude/skills link exists"
elif [ -e "$link" ]; then
  echo "skip: .claude/skills already exists as a real folder (merge by hand or remove it)"
elif [ "$copy_skills" -eq 1 ]; then
  cp -R "$target/.agents/skills" "$link"; echo "copied: .claude/skills"
else
  ln -s ../.agents/skills "$link"; echo "linked: .claude/skills -> ../.agents/skills"
fi

bytes=$(wc -c < "$target/AGENTS.md"); lines=$(wc -l < "$target/AGENTS.md")
echo "AGENTS.md: $lines lines, $bytes bytes (keep under 60 lines and far under 24000 bytes)"
echo "Next: fill the <placeholders> in AGENTS.md, rename REGISTRY.example.md to REGISTRY.md."
