---
name: issue_tracker
description: 强制指令：当要求创建、更新、列出或查询 Issue/任务追踪记录时，必须且只能调用此 Skill 下的 issues.py 脚本。绝对禁止手动在任何目录创建或修改 issue 相关的 Markdown 文件。
---
# Issue Tracker Skill

This skill allows agents to track tasks and bugs using a local Markdown-based issue tracker. The tracker is globally anchored to `/root/.openclaw/workspace/.issues`.

## Usage

You can invoke the tracker using the `exec` tool with `background: true`:

```
python3 scripts/issues.py <command> [options]
```

### Commands

*   **Create an Issue**
    ```
    python3 scripts/issues.py create --project <ProjectName> --type <bug|feature|task> --priority <high|medium|low> --title "<Issue Title>" [--body "<Description>"]
    ```
    Creates a new issue and returns the file path of the new issue (e.g., `ISSUE-001.md`).

*   **List Issues**
    ```
    python3 scripts/issues.py list [--project <ProjectName>] [--status <open|closed>] [--type <bug|feature|task>]
    ```
    Outputs a Markdown table of all issues. You can filter by project, status, or type.

*   **Show an Issue**
    ```
    python3 scripts/issues.py show <ISSUE-ID>
    ```
    Displays the full content of the specified issue (e.g., `ISSUE-001`).

*   **Update an Issue**
    ```
    python3 scripts/issues.py update <ISSUE-ID> [--status <open|closed>] [--commit <commit_hash>]
    ```
    Updates the status or resolution commit for a specific issue.
