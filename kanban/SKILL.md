# Skill Name: Kanban Board

## Description
Provides a one-click global state overview of the `itera` monorepo. Use this whenever the user types `/kanban`, `看看板`, `当前状态`, or `项目状态`.

## ⚡ BYPASS DIRECTIVE (CRITICAL) ⚡
When the user invokes this skill (e.g., `/kanban`), you MUST:
1. **DO NOT** output any `<think>` block.
2. **DO NOT** add any conversational filler ("Here is the board...").
3. IMMEDIATELY call the `exec` tool to run the script.
4. Return ONLY the exact raw string output from the script.

## Execution
Run the script via: `bash scripts/kanban.sh`
