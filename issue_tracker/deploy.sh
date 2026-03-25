#!/bin/bash
set -e

mkdir -p ~/.openclaw/skills/issue_tracker/scripts
cp -r . ~/.openclaw/skills/issue_tracker/
chmod +x ~/.openclaw/skills/issue_tracker/scripts/issues.py
echo "Deployed issue_tracker skill successfully."
