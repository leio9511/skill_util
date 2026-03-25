#!/bin/bash
# AgentSkill Standard Deployment Script
set -e

SKILL_DIR="$HOME/.openclaw/skills/kanban"
echo "Deploying Kanban Skill to $SKILL_DIR..."

mkdir -p "$SKILL_DIR/scripts"
cp SKILL.md "$SKILL_DIR/"
cp scripts/kanban.sh "$SKILL_DIR/scripts/"
chmod +x "$SKILL_DIR/scripts/kanban.sh"

echo "Deploy complete! OpenClaw will automatically load the skill."
