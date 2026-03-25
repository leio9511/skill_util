# Issue Tracker Skill

This skill allows agents to track tasks and bugs using a local Markdown-based issue tracker. The tracker is globally anchored to `/root/.openclaw/workspace/.issues`.

## Usage

You can invoke the tracker using the following Python script:

```bash
python3 scripts/issues.py <command> [options]
```

### Commands

*   **Create an Issue**
    ```bash
    python3 scripts/issues.py create --project <ProjectName> --type <bug|feature|task> --priority <high|medium|low> --title "<Issue Title>" [--body "<Description>"]
    ```
    Creates a new issue and returns the file path of the new issue (e.g., `ISSUE-001.md`).

*   **List Issues**
    ```bash
    python3 scripts/issues.py list [--project <ProjectName>] [--status <open|closed>] [--type <bug|feature|task>]
    ```
    Outputs a Markdown table of all issues. You can filter by project, status, or type.

*   **Show an Issue**
    ```bash
    python3 scripts/issues.py show <ISSUE-ID>
    ```
    Displays the full content of the specified issue (e.g., `ISSUE-001`).

*   **Update an Issue**
    ```bash
    python3 scripts/issues.py update <ISSUE-ID> [--status <open|closed>] [--commit <commit_hash>]
    ```
    Updates the status or resolution commit for a specific issue.
