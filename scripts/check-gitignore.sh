#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:-.}"
python3 - "$TARGET" <<'PY'
import json
import sys
from pathlib import Path

root = Path(sys.argv[1]).resolve()
gitignore = root / ".gitignore"
categories = {
    "dependencies": ["node_modules", "vendor", ".venv", "__pycache__"],
    "build_outputs": ["dist", "build", "out", ".next"],
    "coverage": ["coverage", ".coverage"],
    "secrets": [".env", ".env.local", "*.pem", "*.key"],
    "logs_cache": ["*.log", ".cache", ".DS_Store"],
    "media_binaries": ["*.mp4", "*.mov", "*.mp3", "*.wav", "*.zip"],
}
if not gitignore.exists():
    print(json.dumps({
        "checker": "gitignore",
        "dimension": "F",
        "findings": [],
        "missing_categories": list(categories),
        "suggested_level": 0,
    }, ensure_ascii=False))
    raise SystemExit

text = gitignore.read_text(encoding="utf-8", errors="ignore")
hits = {}
missing = []
for category, needles in categories.items():
    matched = [item for item in needles if item in text]
    if matched:
        hits[category] = matched
    else:
        missing.append(category)

coverage = len(hits) / len(categories)
score = 1
if coverage >= 0.34:
    score = 2
if coverage >= 0.67:
    score = 3
if coverage == 1:
    score = 4

print(json.dumps({
    "checker": "gitignore",
    "dimension": "F",
    "findings": [{"path": ".gitignore", "matched_categories": hits}],
    "missing_categories": missing,
    "suggested_level": score,
}, ensure_ascii=False))
PY
