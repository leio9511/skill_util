#!/bin/bash
# Always execute from the monorepo root
cd /root/.openclaw/workspace || exit 1

echo "================================================================="
echo "                 🚀 ITERA MONOREPO - KANBAN BOARD                "
echo "================================================================="
echo ""
echo "📌 [GLOBAL STATE]"
if [ -f "STATE_Global.md" ]; then
    grep -v "^#" STATE_Global.md | grep -v "^$" | sed 's/^/   /'
else
    echo "   (No STATE_Global.md found)"
fi
echo ""
echo "📦 [PROJECT STATES]"
found_proj=0
for d in */; do
    if [ -f "${d}STATE.md" ]; then
        proj_name=$(basename "$d")
        status=$(grep -i "\*\*Current Status\*\*" "${d}STATE.md" | sed -E 's/.*: (.*)/\1/' | head -n 1)
        action=$(grep -i "\*\*Next Action\*\*" "${d}STATE.md" | sed -E 's/.*: (.*)/\1/' | head -n 1)
        
        # skip if no standard fields to keep it clean (like skill_util)
        if [ -n "$status" ] || [ -n "$action" ]; then
            echo "   [${proj_name}]:"
            found_proj=1
            if [ -n "$status" ]; then
                echo "     - Status: $status"
            fi
            if [ -n "$action" ]; then
                echo "     - Next  : $action"
            fi
        fi
    fi
done
if [ $found_proj -eq 0 ]; then
    echo "   (No active project states found)"
fi
echo ""
echo "📚 [ACTIVE SPECS (PRDs & PRs)]"
echo "   [PRDs (Requirements)]:"
ls -1 docs/PRDs/ 2>/dev/null | sed 's/^/     - /' || echo "     (None)"
echo "   [PRs (Contracts)]:"
ls -1 docs/PRs/ 2>/dev/null | sed 's/^/     - /' || echo "     (None)"
echo ""
echo "🐞 [ISSUE BACKLOG (Bugs & Features)]"
if [ -f "skill_util/issue_tracker/scripts/issues.py" ]; then
    python3 skill_util/issue_tracker/scripts/issues.py list | sed 's/^/   /'
else
    echo "   (Issue tracker not found)"
fi
echo ""
echo "================================================================="
