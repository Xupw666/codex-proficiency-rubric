#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:-.}"
if [ ! -d "$TARGET" ]; then
  printf '{"checker":"task_tracking","error":"target not found","findings":[],"suggested_level":0}\n'
  exit 0
fi

python3 - "$TARGET" <<'PY'
import json
import re
import sys
from pathlib import Path

root = Path(sys.argv[1]).resolve()
known = [
    ("TASK.md", "task file"),
    ("TODO.md", "todo file"),
    ("CHANGELOG.md", "changelog"),
    ("todo.txt", "todo text"),
    (".github/ISSUE_TEMPLATE", "issue templates"),
]
findings = []
for rel, kind in known:
    path = root / rel
    if path.exists():
        findings.append({"path": str(path.relative_to(root)), "kind": kind})

checklist_pattern = re.compile(r"^\s*[-*]\s+\[[ xX]\]\s+")
for path in root.rglob("*.md"):
    if ".git" in path.parts:
        continue
    try:
        lines = path.read_text(encoding="utf-8", errors="ignore").splitlines()
    except OSError:
        continue
    count = sum(1 for line in lines if checklist_pattern.search(line))
    if count:
        rel = str(path.relative_to(root))
        if not any(item["path"] == rel for item in findings):
            findings.append({"path": rel, "kind": "markdown checklist", "items": count})

score = 0
if findings:
    score = 2
if len(findings) >= 2:
    score = 3

print(json.dumps({
    "checker": "task_tracking",
    "dimension": "C",
    "findings": findings,
    "suggested_level": score,
}, ensure_ascii=False))
PY
