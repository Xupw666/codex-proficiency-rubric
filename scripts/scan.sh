#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-.}"
OUTPUT="${2:-result.json}"

PERSISTENT="$(bash "$SCRIPT_DIR/check-persistent-instructions.sh" "$TARGET")"
TASKS="$(bash "$SCRIPT_DIR/check-task-tracking.sh" "$TARGET")"
GITIGNORE="$(bash "$SCRIPT_DIR/check-gitignore.sh" "$TARGET")"
COMMITS="$(python3 "$SCRIPT_DIR/check-commit-style.py" "$TARGET")"
SECRETS="$(bash "$SCRIPT_DIR/check-secrets.sh" "$TARGET")"

python3 - "$TARGET" "$OUTPUT" "$PERSISTENT" "$TASKS" "$GITIGNORE" "$COMMITS" "$SECRETS" <<'PY'
import json
import sys
from pathlib import Path

target, output = sys.argv[1], sys.argv[2]
items = [json.loads(arg) for arg in sys.argv[3:]]
by_name = {item["checker"]: item for item in items}

def level(name):
    return int(by_name[name].get("suggested_level", 0))

f_score = max(level("gitignore"), level("commit_style"))
summary = {
    "target": target,
    "dimension_suggestions": {
        "B": level("persistent_instructions"),
        "C": level("task_tracking"),
        "F": f_score,
        "G": level("secrets"),
    },
    "raw": by_name,
    "notes": [
        "Suggestions are machine-readable hints, not final scores.",
        "The scanner does not modify the scanned target.",
        "Manual review is still required for A, D, E, H, I and for content quality.",
    ],
}

text = json.dumps(summary, ensure_ascii=False, indent=2)
Path(output).write_text(text + "\n", encoding="utf-8")
print(text)
PY
