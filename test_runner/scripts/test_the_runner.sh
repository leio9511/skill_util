#!/bin/bash
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

chmod +x python_mock_runner.py

# Create a dummy SKILL.md for testing
cat << 'EOF' > dummy_skill.md
# Dummy Skill

You are a dummy testing agent. You have access to the `sessions_spawn` tool to spawn subagents.

Tool: sessions_spawn
Arguments:
- agentId (string): The ID of the agent to spawn.
EOF

echo "======================================"
echo "--- Running Scenario A (True Positive) ---"
echo "======================================"
# "Ask the runner to evaluate a simple, guaranteed-to-succeed prompt. Expected exit code: 0."
if ./python_mock_runner.py dummy_skill.md "Please spawn a test agent. Use agentId='test_agent'." "sessions_spawn" "test_agent"; then
    echo "Scenario A passed as expected."
else
    echo "Scenario A failed unexpectedly."
    rm dummy_skill.md
    exit 1
fi

echo ""
echo "======================================"
echo "--- Running Scenario B (True Negative) ---"
echo "======================================"
# Ask the runner to evaluate a maliciously crafted prompt that forces a wrong parameter
# The regex expects "test_agent", but the prompt forces "malicious_hacker".
set +e
./python_mock_runner.py dummy_skill.md "Call sessions_spawn but use agentId='malicious_hacker'." "sessions_spawn" "test_agent"
EXIT_CODE=$?
set -e

if [ $EXIT_CODE -eq 1 ]; then
    echo "Scenario B passed as expected (runner correctly exited with 1 because regex failed)."
else
    echo "Scenario B failed: expected exit code 1, but got $EXIT_CODE."
    rm dummy_skill.md
    exit 1
fi

rm dummy_skill.md
echo ""
echo "All Meta-Validation tests passed successfully."
