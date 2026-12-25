#!/usr/bin/env bash
# Rebuild dist/agent-os.zip from kit/.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STAGE="$(mktemp -d)"; trap 'rm -rf -- "$STAGE"' EXIT
cp -a "$ROOT/kit" "$STAGE/agent-os"
find "$STAGE" -name '__pycache__' -type d -prune -exec rm -r {} +
mkdir -p "$ROOT/dist"; rm -f "$ROOT/dist/agent-os.zip"
(cd "$STAGE" && zip -rq -X "$ROOT/dist/agent-os.zip" agent-os)
echo "built dist/agent-os.zip"
