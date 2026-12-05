#!/usr/bin/env bash
# Build a Claude.ai-uploadable zip of the skill (skill folder at the zip root).
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$REPO/release"
python3 - "$REPO" <<'PY'
import sys, pathlib, zipfile
repo = pathlib.Path(sys.argv[1]); src = repo / "skills" / "ai-native-sdlc"
out = repo / "release" / "ai-native-sdlc.zip"
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for p in sorted(src.rglob("*")):
        if p.is_file(): z.write(p, p.relative_to(src.parent))
print("wrote", out)
PY
