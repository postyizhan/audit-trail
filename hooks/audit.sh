#!/usr/bin/env bash
# audit-trail: 记录会改变状态的工具调用(Bash / Edit / Write / NotebookEdit)。
# 由 PreToolUse hook 调用,从 stdin 读取 hook 的 JSON 负载。
# 只读工具(Read / Glob / Grep)不会触发本脚本,因为 matcher 不匹配它们。
#
# 日志格式(制表符分隔三列):
#   时间戳(YYYY-MM-DD HH:MM:SS) \t 工具名 \t 命令或文件路径
set -euo pipefail

# 日志位置:可用 AUDIT_TRAIL_LOG 覆盖,默认 ~/.claude/audit.log
LOG_FILE="${AUDIT_TRAIL_LOG:-$HOME/.claude/audit.log}"
mkdir -p "$(dirname "$LOG_FILE")"

# 读取 stdin 的 hook JSON
payload="$(cat)"

ts="$(date '+%Y-%m-%d %H:%M:%S')"

# 提取工具名,以及命令(Bash)或文件路径(Edit/Write/NotebookEdit)。
# 多行命令里的换行替换为空格,保证一条记录占一行。
line="$(printf '%s' "$payload" | jq -r --arg ts "$ts" '
  ($ts) as $t
  | (.tool_name // "-") as $tool
  | ((.tool_input.command // .tool_input.file_path // .tool_input.notebook_path // "-")
     | gsub("\n"; " ")) as $target
  | "\($t)\t\($tool)\t\($target)"
')"

printf '%s\n' "$line" >> "$LOG_FILE"
