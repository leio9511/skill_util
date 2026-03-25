#!/bin/bash
# ==========================================
# skill_test_runner.sh
# Universal AgentSkill Integration Test Engine
# ==========================================

show_help() {
    cat << 'EOF'
================================================================================
🛠️ OpenClaw Universal AgentSkill Test Runner
================================================================================

DESCRIPTION:
  This engine spawns a sandboxed Sub-agent to perform black-box integration testing 
  on any OpenClaw AgentSkill. It verifies if the skill's Natural Language interface 
  (SKILL.md) and toolchain are functioning correctly.

USAGE:
  bash skill_test_runner.sh <SKILL_PATH> [TEST_PROMPT]

PARAMETERS:
  SKILL_PATH    (Required) Absolute or relative path to the skill directory.
                Example: /root/.openclaw/workspace/skill_util/kanban

  TEST_PROMPT   (Optional) Natural language instruction to trigger the skill.
                If omitted, defaults to a basic "READY?" check.
                Example: "展示所有项目状态"

EXIT CODES:
  0 : ✅ SUCCESS. The sub-agent successfully executed the task and returned the dynamic token.
  1 : ❌ FAILURE. The test timed out, errored, or the token was not returned.

HOW IT WORKS (Anti-Cheating):
  To prevent LLM "hallucination matching" or "prompt echoing", this script generates 
  a dynamic Validation Token on the fly (e.g., PASSED_12345). The sub-agent MUST 
  concatenate and output this exact token upon successful execution. The script 
  only greps for this dynamic token.

EXAMPLES:
  1. Test the Kanban skill:
     bash skill_test_runner.sh ../kanban "看看板"

  2. Test the Issue Tracker:
     bash skill_test_runner.sh ../issue_tracker "列出所有 open 的 high priority bugs"

  3. Quick health check (no prompt):
     bash skill_test_runner.sh /root/.openclaw/workspace/leio-sdlc
================================================================================
EOF
}

if [[ "$1" == "-h" || "$1" == "--help" || -z "$1" ]]; then
    show_help
    exit 0
fi

SKILL_PATH="$1"
TEST_PROMPT="${2:-READY?}"

# Generate a unique validation token to prevent false positives from prompt echoing
V_TOKEN="$(date +%s)_$RANDOM"

echo "=================================================="
echo "[skill_test_runner] 🚀 Spawning sub-agent test runner..."
echo "[skill_test_runner] 📂 Target Skill: $SKILL_PATH"
echo "[skill_test_runner] 💬 Test Prompt: $TEST_PROMPT"
echo "[skill_test_runner] 🔑 Validation Token: $V_TOKEN"
echo "=================================================="

SESSION_ID="test-runner-$(date +%s)-$RANDOM"

META_PROMPT="You are an autonomous QA Test Runner sub-agent.
Your strict protocol:
1. Locate and read the skill documentation at: $SKILL_PATH/SKILL.md to understand its behavior.
2. Execute the user's test prompt: '$TEST_PROMPT' using whatever tools the skill provides.
3. Critically evaluate if the test prompt was successfully executed according to the skill's defined purpose.
4. MANDATORY: If the execution was successful and valid, you MUST output the exact string 'PASSED_' concatenated with the validation token '$V_TOKEN' (e.g., if token is 123, output PASSED_123) on a new line at the very end of your final response. If it fails or errors, output 'FAILED_' concatenated with the token.
Begin execution now."

TMP_LOG=$(mktemp)
openclaw agent --session-id "$SESSION_ID" -m "$META_PROMPT" | tee "$TMP_LOG"

echo ""
echo "=================================================="
echo "[skill_test_runner] 📊 Evaluation Phase"

# Since the prompt explains concatenation, the exact string PASSED_$V_TOKEN will only exist if the agent generated it.
if grep -q "PASSED_$V_TOKEN" "$TMP_LOG"; then
    echo "[skill_test_runner] ✅ SUCCESS: Valid verification token (PASSED_$V_TOKEN) detected."
    rm -f "$TMP_LOG"
    exit 0
else
    echo "[skill_test_runner] ❌ FAILURE: Verification token not found or test failed."
    rm -f "$TMP_LOG"
    exit 1
fi
