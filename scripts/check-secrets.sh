#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:-.}"
if [ ! -d "$TARGET" ]; then
  printf '{"checker":"secrets","error":"target not found","findings":[],"suggested_level":0}\n'
  exit 0
fi

python3 - "$TARGET" <<'PY'
import json
import re
import sys
from pathlib import Path

root = Path(sys.argv[1]).resolve()
patterns = [
    re.compile(r"(?i)(api[_-]?key|secret|token|password)\s*[:=]\s*['\"]?[A-Za-z0-9_\-]{12,}"),
    re.compile(r"\bsk-[A-Za-z0-9]{20,}\b"),
    re.compile(r"\bghp_[A-Za-z0-9]{20,}\b"),
    re.compile(r"-----BEGIN (RSA |OPENSSH |EC )?PRIVATE KEY-----"),
]
skip_dirs = {".git", "node_modules", "dist", "build", "coverage"}
findings = []
for path in root.rglob("*"):
    if len(findings) >= 50:
        break
    if path.is_dir() or any(part in skip_dirs for part in path.parts):
        continue
    if path.stat().st_size > 2_000_000:
        continue
    try:
        lines = path.read_text(encoding="utf-8", errors="ignore").splitlines()
    except OSError:
        continue
    for idx, line in enumerate(lines, 1):
        if any(pattern.search(line) for pattern in patterns):
            findings.append({
                "path": str(path.relative_to(root)),
                "line": idx,
                "sample": line[:120],
            })
            break

print(json.dumps({
    "checker": "secrets",
    "dimension": "G",
    "findings": findings,
    "suggested_level": 0 if findings else 3,
}, ensure_ascii=False))
PY
