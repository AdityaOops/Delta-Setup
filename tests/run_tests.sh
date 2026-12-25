#!/usr/bin/env bash
# Self-test for the kit. Uses only temp folders; touches nothing outside them.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
KIT="$ROOT/kit"
SC="$KIT/.agents/skills/decision-scorer"
PF="$KIT/.agents/skills/swarm-dispatcher/scripts/worktree-preflight.sh"
TMP="$(mktemp -d)"
trap 'rm -rf -- "$TMP"' EXIT
pass() { echo "PASS: $*"; }

bash -n "$KIT/install.sh" && bash -n "$PF" && pass "shell syntax"
python3 -I -c "import ast,sys; ast.parse(open(sys.argv[1]).read())" "$SC/scripts/score_batch.py" && pass "python syntax"
for j in "$KIT/.agents/mcp_config.example.json" "$SC/questions.example.json"; do python3 -m json.tool "$j" >/dev/null; done && pass "json files"
python3 -I -c "import json,sys;[json.loads(l) for l in open(sys.argv[1]) if l.strip()]" "$SC/rows.example.jsonl" && pass "jsonl rows"

lines=$(wc -l < "$KIT/AGENTS.md"); bytes=$(wc -c < "$KIT/AGENTS.md")
[ "$lines" -lt 60 ] && [ "$bytes" -lt 24000 ] && pass "AGENTS.md size ($lines lines, $bytes bytes)"
if grep -q "^@AGENTS.md" "$KIT/GEMINI.md"; then echo "FAIL: GEMINI.md must not import AGENTS.md"; exit 1; fi
pass "GEMINI.md does not double-load AGENTS.md"

python3 -I "$SC/scripts/score_batch.py" plan --questions "$SC/questions.example.json" --rows "$SC/rows.example.jsonl" >/dev/null && pass "scorer plan"
python3 -I "$SC/scripts/score_batch.py" build --questions "$SC/questions.example.json" --rows "$SC/rows.example.jsonl" --out "$TMP/req.jsonl" >/dev/null
[ "$(wc -l < "$TMP/req.jsonl")" -eq 2 ] && pass "scorer build"
cat > "$TMP/res.jsonl" <<'J'
{"id":"NCR-001","probabilities":{"scope_clear":0.97,"root_cause_named":0.95,"action_owner":0.93,"severity":0.95,"severity__choice":"medium","clarity":0.5}}
{"id":"NCR-002","probabilities":{"scope_clear":0.04,"root_cause_named":0.02,"action_owner":0.03,"severity":0.5,"clarity":0.2}}
J
out=$(python3 -I "$SC/scripts/score_batch.py" decide --questions "$SC/questions.example.json" --results "$TMP/res.jsonl" --out "$TMP/dec.csv")
echo "$out" | grep -q "PASS=3 FAIL=3 CONFIDENT=1 REVIEW=3 MISSING=0" && pass "scorer decide ($out)"
echo '{"questions":{"x":{"type":"bogus"}}}' > "$TMP/bad.json"
if python3 -I "$SC/scripts/score_batch.py" plan --questions "$TMP/bad.json" --rows "$SC/rows.example.jsonl" >/dev/null; then echo "FAIL: bad config accepted"; exit 1; fi
pass "scorer rejects bad config"

P="$TMP/proj"
bash "$KIT/install.sh" "$P" --with-mcp-template >/dev/null
[ -L "$P/.claude/skills" ] && [ -f "$P/.agents/skills/decision-scorer/SKILL.md" ] && [ -f "$P/.agents/mcp_config.json" ] && pass "install"
[ "$(bash "$KIT/install.sh" "$P" | grep -c 'skip (exists)')" -gt 0 ] && pass "install is idempotent"
echo custom > "$P/AGENTS.md"; bash "$KIT/install.sh" "$P" --force >/dev/null
[ "$(cat "$P/AGENTS.md.bak")" = "custom" ] && pass "--force keeps a .bak"

G="$TMP/repo"; mkdir -p "$G"; git -C "$G" init -q
git -C "$G" -c user.email=t@example.com -c user.name=t commit -q --allow-empty -m init
echo "X=1" > "$G/.env"
bash "$PF" "$G" worker-a "$TMP/wt-a" "test -f .env" >/dev/null && pass "worktree preflight copies .env"
if bash "$PF" "$G" worker-b "$TMP/wt-b" "false" >/dev/null 2>&1; then echo "FAIL: failing smoke passed"; exit 1; fi
pass "worktree preflight stops on failing smoke test"

if [ -f "$ROOT/dist/agent-os.zip" ]; then unzip -tq "$ROOT/dist/agent-os.zip" >/dev/null && pass "dist zip intact"; fi
SKD="$ROOT/skills/delta-setup"
head -1 "$SKD/SKILL.md" | grep -q '^---$' && grep -q '^name: delta-setup$' "$SKD/SKILL.md" && grep -q '^description: ' "$SKD/SKILL.md" && pass "skill frontmatter"
[ "$(find "$SKD" -name SKILL.md | wc -l | tr -d ' ')" -eq 1 ] && pass "skill folder has exactly one SKILL.md"
cmp -s "$KIT/DELEGATION.md" "$SKD/references/DELEGATION.md" && cmp -s "$KIT/.agents/skills/decision-scorer/scripts/score_batch.py" "$SKD/scripts/score_batch.py" && pass "skill in sync with kit"
for ref in $(grep -oE 'references/[A-Za-z][A-Za-z0-9._-]*|scripts/[A-Za-z][A-Za-z0-9._-]*' "$SKD/SKILL.md" | sort -u); do
  [ -e "$SKD/$ref" ] || { echo "FAIL: SKILL.md points to missing $ref"; exit 1; }
done
pass "every file SKILL.md names exists"
python3 -I "$SKD/scripts/score_batch.py" plan --questions "$SKD/scripts/questions.example.json" --rows "$SKD/scripts/rows.example.jsonl" >/dev/null && pass "scorer runs from the skill folder"
if [ -f "$ROOT/dist/delta-setup-skill.zip" ]; then
  unzip -tq "$ROOT/dist/delta-setup-skill.zip" >/dev/null && unzip -l "$ROOT/dist/delta-setup-skill.zip" | grep -q ' delta-setup/SKILL.md$' && pass "skill zip intact with delta-setup/SKILL.md at its root"
fi
echo "ALL TESTS PASSED"
