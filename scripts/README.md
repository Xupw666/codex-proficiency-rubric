# Scripts

这些脚本提供机器可判定项的初步建议分。它们只扫描目标目录，不修改目标目录，不联网，不假设用户采用某一种治理形态。

## Usage

```bash
bash scripts/scan.sh /path/to/workspace
```

默认会在当前目录写出 `result.json`，也可以指定输出文件：

```bash
bash scripts/scan.sh /path/to/workspace /tmp/result.json
```

## Checkers

| 脚本 | 识别重点 | 建议维度 |
|---|---|---|
| `check-persistent-instructions.sh` | AGENTS.md、CLAUDE.md、README、NOTES、docs、wiki、.cursor/rules、.github/copilot-instructions.md、prompt 模板等 | B |
| `check-task-tracking.sh` | TASK、TODO、CHANGELOG、issue template、todo.txt、markdown checklist 等 | C |
| `check-gitignore.sh` | node_modules、dist、build、coverage、.env、日志、缓存、媒体二进制等边界 | F |
| `check-commit-style.py` | 最近提交主题的一致性，不强制特定前缀 | F |
| `check-secrets.sh` | 常见 token、key、password、secret 模式粗筛 | G |
| `scan.sh` | 汇总所有 checker 并输出 JSON | B/C/F/G |

## Sample

```bash
bash scripts/scan.sh scripts/samples/minimal-workspace /tmp/result.json
cat /tmp/result.json
```

示例摘要：

```json
{
  "target": "scripts/samples/minimal-workspace",
  "dimension_suggestions": {
    "B": 2,
    "C": 2,
    "F": 2,
    "G": 3
  }
}
```

## Limits

- 脚本只能给建议分，不能替代人工评审。
- 脚本识别的是线索，不判断内容质量。
- 如果你的工作流载体没有被识别，请通过 `new-form-support` issue 模板提交。
