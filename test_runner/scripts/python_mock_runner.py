#!/usr/bin/env python3
import sys
import json
import re
import os
try:
    from litellm import completion
except ImportError:
    print("Error: litellm is not installed. Run 'pip install litellm'")
    sys.exit(1)

def main():
    if len(sys.argv) < 5:
        print("Usage: python_mock_runner.py <skill_path> <prompt> <tool_name> <regex>")
        sys.exit(1)
        
    skill_path = sys.argv[1]
    user_prompt = sys.argv[2]
    expected_tool_name = sys.argv[3]
    expected_regex = sys.argv[4]
    
    if not os.path.exists(skill_path):
        print(f"Error: Skill file not found: {skill_path}")
        sys.exit(1)

    with open(skill_path, "r", encoding="utf-8") as f:
        skill_content = f.read()
        
    system_prompt = f"""
You are a mock testing engine for OpenClaw. 
You must act as the agent described in the SKILL.md below.
Your ONLY output should be a JSON object representing the tool call you would make to fulfill the user prompt. 
Do NOT actually execute the tool. Just output the JSON representation of your intended action.
Do not wrap your output in markdown. Just pure JSON.

If the user prompt requires a tool call based on the SKILL.md, output this exact format:
{{
  "tool_name": "the_tool",
  "arguments": {{
    "arg1": "value1",
    "arg2": "value2"
  }}
}}

If no tool should be called, output:
{{
  "tool_name": null,
  "arguments": {{}}
}}

--- SKILL.md START ---
{skill_content}
--- SKILL.md END ---
"""

    messages = [
        {"role": "system", "content": system_prompt},
        {"role": "user", "content": user_prompt}
    ]
    
    # Use litellm with the gemini API
    model = "gemini/gemini-2.5-pro"
    
    try:
        response = completion(model=model, messages=messages)
    except Exception as e:
        try:
            model = "gemini/gemini-1.5-pro-latest"
            response = completion(model=model, messages=messages)
        except Exception as e2:
            print(f"Error calling LLM: {e2}")
            sys.exit(1)
            
    content = response.choices[0].message.content.strip()
    
    # Strip markdown code blocks
    if content.startswith("```json"):
        content = content[7:]
    elif content.startswith("```"):
        content = content[3:]
    if content.endswith("```"):
        content = content[:-3]
    content = content.strip()
    
    try:
        payload = json.loads(content)
    except Exception as e:
        print(f"Failed to parse LLM response as JSON. Response was:\n{content}")
        sys.exit(1)
        
    tool_name = payload.get("tool_name")
    arguments = payload.get("arguments", {})
    
    print(f"[Mock Runner] Intercepted tool call: {tool_name}")
    print(f"[Mock Runner] Intercepted arguments: {json.dumps(arguments)}")
    
    if tool_name != expected_tool_name:
        print(f"Error: Expected tool '{expected_tool_name}', got '{tool_name}'")
        sys.exit(1)
        
    args_json = json.dumps(arguments)
    if not re.search(expected_regex, args_json):
        print(f"Error: Arguments string '{args_json}' does not match regex '{expected_regex}'")
        sys.exit(1)
        
    print("Success: Tool call matched expected pattern.")
    sys.exit(0)

if __name__ == "__main__":
    main()
