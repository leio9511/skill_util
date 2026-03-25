# Skill Util - Local AgentSkills Toolbox
This sub-project houses all native OpenClaw tools and scripts (AgentSkills) developed to support the global workflow (e.g., kanban, issue-tracker, CI scripts). 

- **Current Milestone**: M8.5 (Toolbox Initialization)
- **Active Branch**: `master`
- **Current Status**: [Completed] - PR_011 merged. ISSUE-006 resolved. Both kanban and issue_tracker are now active native skills.
- **Next Action**: Await Boss instructions (e.g. resolve remaining high-priority bugs).

**Principles:**
1. Each tool is an independent folder matching the `AgentSkill_Archetype`.
2. Must have `SKILL.md` for LLM routing and a `deploy.sh` for installation to `~/.openclaw/skills/`.

**Current Skills:**
- `kanban`: Monorepo state visualizer.
- `issue_tracker`: Native task and bug tracking.
