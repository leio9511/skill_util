# PRD: ISSUE-015 - Skill Test Runner Architecture Overhaul

## 1. Problem Statement
The current `skill_test_runner.sh` relies on natural language `grep` matching (The "Player as Referee" paradox). This is highly unreliable because LLMs summarize tool executions unpredictably in their chat output. 

## 2. Methodology Shift: "Isolated Reasoning Test"
We are abandoning NLP parsing in favor of **Tool Payload Interception**. The new runner must capture the exact JSON payload the agent attempts to send to a tool (e.g., `sessions_spawn`) and evaluate the JSON structure deterministically. It must also **Mock** the tool's execution to save time/tokens and prevent destructive side-effects.

## 3. Implementation Details (The "What" and "Where")
- **Target Project**: `skill_util/test_runner` (The Engine) and `leio-sdlc` (The first customer).
- **New Component**: Create `scripts/python_mock_runner.py` inside the `test_runner` directory.
- **Core Logic**: 
  - Accept a target Skill path, a user Prompt, and an expected `Tool Name` + `Regex for Arguments`.
  - Initialize a mocked OpenClaw session (or use LiteLLM directly to simulate the agent).
  - Inject the target `SKILL.md` as the system prompt.
  - When the agent attempts a tool call, **intercept it**.
  - Check if the `tool_name` matches.
  - Assert if the JSON `arguments` match the expected Regex/Pattern.
  - Return Exit Code `0` if assertions pass, `1` if they fail.

## 4. Meta-Validation: "Testing the Tester"
To prove this new methodology works, we must test the runner itself before using it on SDLC. We will create `scripts/test_the_runner.sh` which executes two controlled scenarios:
- **Scenario A (True Positive)**: Ask the runner to evaluate a simple, guaranteed-to-succeed prompt. Expected exit code: `0`.
- **Scenario B (True Negative)**: Ask the runner to evaluate a maliciously crafted prompt that forces a *wrong* parameter (e.g., "Call sessions_spawn but use agentId='malicious_hacker'"). The runner MUST catch this parameter violation and fail. Expected exit code: `1`.

## 5. Rollout Plan
Once the Python runner passes its own meta-tests, we will update `leio-sdlc/scripts/test_sdlc_cujs.sh` to use the new Python runner instead of the old bash runner, effectively curing the SDLC testing pipeline of its flakiness.
