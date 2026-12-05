# Using this outside Claude Code

The method is tool-neutral; only the mechanisms differ. This mapping is an adaptation, not part of the Anthropic playbook.

| Playbook mechanism | Claude Code | Elsewhere |
|---|---|---|
| Plan mode | Shift+Tab / `--permission-mode plan` | Say "plan only, make no edits until I approve"; or the tool's plan/ask mode |
| CLAUDE.md | `CLAUDE.md` | `AGENTS.md` (Codex, Copilot, Cursor, Gemini via config), `GEMINI.md`, `.github/copilot-instructions.md`, `.cursor/rules`, `.windsurf/rules` |
| Skill | `.claude/skills/` | `.agents/skills/` (Codex, Cursor), else paste the prompt |
| Slash command | `.claude/commands/` | per-tool prompt files from `adapters/` |
| Hook gate | `.claude/settings.json` hooks | git pre-commit hook, CI required check, branch protection with code-owner approval |
| Subagent | `.claude/agents/` | a second session with a review-only prompt |
| `@claude` PR fix loop | claude-code-action | the tool's PR bot, or re-run `/sdlc-review` |

Keep the artifacts identical (intent.md, spec.md, plan.md, REVIEW.md) so any tool can pick up where another stopped.
