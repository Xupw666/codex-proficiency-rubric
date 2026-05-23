#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:-.}"
if [ ! -d "$TARGET" ]; then
  printf '{"checker":"persistent_instructions","error":"target not found","findings":[],"suggested_level":0}\n'
  exit 0
fi

python3 - "$TARGET" <<'PY'
import json
import os
import sys
from pathlib import Path

root = Path(sys.argv[1]).resolve()
patterns = [
    ("AGENTS.md", "agent instruction file"),
    ("CLAUDE.md", "agent instruction file"),
    ("GEMINI.md", "agent instruction file"),
    ("README.md", "project readme"),
    ("NOTES.md", "notes"),
    (".windsurfrules", "editor rule file"),
    (".cursorrules", "editor rule file"),
    (".github/copilot-instructions.md", "assistant instruction file"),
]
dirs = [
    ("docs", "docs directory"),
    ("wiki", "wiki directory"),
    ("prompts", "prompt library"),
    ("templates", "template library"),
    (".cursor/rules", "cursor rules"),
]

findings = []
for rel, kind in patterns:
    path = root / rel
    if path.exists():
        detail = {"path": str(path.relative_to(root)), "kind": kind}
        if path.is_file():
            try:
                detail["lines"] = sum(1 for _ in path.open("r", encoding="utf-8", errors="ignore"))
            except OSError:
                detail["lines"] = None
        findings.append(detail)

for rel, kind in dirs:
    path = root / rel
    if path.exists():
        findings.append({"path": str(path.relative_to(root)), "kind": kind})

score = 0
if findings:
    score = 2
if len(findings) >= 2:
    score = 3
if any(item.get("lines", 0) and item["lines"] >= 200 for item in findings):
    score = max(score, 3)

print(json.dumps({
    "checker": "persistent_instructions",
    "dimension": "B",
    "findings": findings,
    "suggested_level": score,
}, ensure_ascii=False))
PY
