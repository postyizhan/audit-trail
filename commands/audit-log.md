---
description: 查看 audit-trail 审计日志(最近的 Bash/Edit/Write/NotebookEdit 记录)
---

读取审计日志并以易读方式展示给用户。

审计日志位置:`${AUDIT_TRAIL_LOG:-$HOME/.claude/audit.log}`,每行三列(制表符分隔):时间戳、工具名、命令或文件路径。

请执行以下步骤:

1. 运行 `tail -n 50 "${AUDIT_TRAIL_LOG:-$HOME/.claude/audit.log}"` 读取最近 50 条记录(若用户在 $ARGUMENTS 指定了数字 N,则用 N 替换 50)。
2. 若文件不存在,告诉用户审计日志还是空的——说明插件可能刚装好、尚未触发过 Bash/Edit/Write/NotebookEdit,或 hook 未生效。
3. 把记录整理成清晰的表格(时间 / 工具 / 命令或路径)展示。
4. 如果 $ARGUMENTS 包含关键词(如某个工具名或路径片段),用它过滤后再展示。
