# audit-trail

一个 Claude Code 插件:对**会改变状态的操作**留痕,只读操作不记录。

- ✅ **记录**:`Bash`(执行命令)、`Edit` / `Write` / `NotebookEdit`(修改文件)
- ⬜ **不记录**:`Read` / `Glob` / `Grep`(查阅文件)

每条记录写入审计日志,格式为制表符分隔三列:

```
时间戳(YYYY-MM-DD HH:MM:SS)	工具名	命令或文件路径
```

例:

```
2026-06-23 00:35:12	Bash	pacman -Syu
2026-06-23 00:35:40	Write	/home/postyizhan/notes.md
2026-06-23 00:36:01	Edit	/home/postyizhan/config.toml
```

## 工作原理

插件注册了一个 `PreToolUse` hook(matcher:`Bash|Edit|Write|NotebookEdit`),在工具执行前由 Claude Code 本地调用 `hooks/audit.sh`。脚本从 stdin 读取 hook 的 JSON,追加一行到审计日志。**全程不经过模型,零 token 成本**,且无法被绕过。

## 日志位置

默认 `~/.claude/audit.log`。可通过环境变量 `AUDIT_TRAIL_LOG` 覆盖,例如在 `~/.claude/settings.json` 的 `env` 里:

```json
{ "env": { "AUDIT_TRAIL_LOG": "/home/postyizhan/.local/share/claude-audit.log" } }
```

## 命令

- `/audit-log` — 查看最近的审计记录(可带数字指定条数或关键词过滤)。

## 安装

```
/plugin marketplace add postyizhan/audit-trail
/plugin install audit-trail@audit-trail
/reload-plugins
```

## 依赖

- `jq`(解析 hook 的 JSON 负载)
- `bash`、`date`(coreutils)

## 隐私说明

审计日志会记录你执行过的命令原文和被修改的文件路径,属于本地敏感信息。日志默认存放在 `~/.claude/` 下,不会上传到任何地方。注意不要把 `audit.log` 提交进公开仓库。
