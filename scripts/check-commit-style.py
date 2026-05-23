#!/usr/bin/env python3
import json
import re
import subprocess
import sys
from collections import Counter
from pathlib import Path

target = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
try:
    subprocess.run(["git", "-C", str(target), "rev-parse", "--is-inside-work-tree"], check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
except subprocess.CalledProcessError:
    print(json.dumps({
        "checker": "commit_style",
        "dimension": "F",
        "findings": [],
        "message": "not a git repository",
        "suggested_level": 0,
    }, ensure_ascii=False))
    raise SystemExit

log = subprocess.run(["git", "-C", str(target), "log", "--format=%s", "-n", "30"], check=False, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
subjects = [line.strip() for line in log.stdout.splitlines() if line.strip()]
pattern = re.compile(r"^([A-Za-z][A-Za-z0-9_-]*)(\([^)]+\))?:\s+.+")
prefixes = []
patterned = 0
for subject in subjects:
    match = pattern.match(subject)
    if match:
        patterned += 1
        prefixes.append(match.group(1).lower())
    else:
        prefixes.append(subject.split()[0].lower() if subject.split() else "")

total = len(subjects)
ratio = patterned / total if total else 0
score = 0
if total:
    score = 1
if total >= 3 and ratio >= 0.5:
    score = 2
if total >= 5 and ratio >= 0.75:
    score = 3
if total >= 10 and ratio >= 0.85:
    score = 4

print(json.dumps({
    "checker": "commit_style",
    "dimension": "F",
    "findings": [{
        "commits_checked": total,
        "patterned_subjects": patterned,
        "pattern_ratio": round(ratio, 2),
        "common_prefixes": Counter(prefixes).most_common(5),
    }],
    "suggested_level": score,
}, ensure_ascii=False))
