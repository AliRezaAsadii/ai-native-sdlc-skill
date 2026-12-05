# Contributing / working in this repo

- Source of truth: `skills/ai-native-sdlc/` (the skill) and `prompts/` (stage prompts + `_core.md`).
- `adapters/` is generated: edit `prompts/`, then run `python3 scripts/build.py`. Hand-written exceptions: `adapters/claude-code/hooks/` and `settings.example.json`.
- Stay faithful to Anthropic's playbook. Anything that is our own addition must be labeled "adapted" or "suggested".
- Keep SKILL.md concise; put detail in `skills/ai-native-sdlc/references/`.
