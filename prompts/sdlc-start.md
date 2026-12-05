---
name: sdlc-start
description: Bootstrap a repo for the AI-native SDLC (memory file, REVIEW.md, intent/ folder, feedback loop)
argument-hint: [project goal]
---
Bootstrap this repository for the AI-native SDLC. Project goal, if given: {{ARGS}}

1. Inspect the repo: stack, existing docs, how to build, test and lint. Do not overwrite existing files; propose a diff instead.
2. Create or update the memory file (CLAUDE.md for Claude Code, AGENTS.md for other tools). Under one page: Commands, Conventions, Architecture, Workflow, Things the agent gets wrong. Run `/init` first if available, then cut it down.
3. Create `REVIEW.md` (passes: bugs, security, compliance vs spec.md and plan.md; define Important vs Nit; nit cap 5; do-not-report list), plus `intent/` and `incidents/` folders.
4. Make sure one command each exists for build, test and lint (for example `make build`, `make test`, `make lint`) and exits non-zero on failure. Run them and note the healthy output in the memory file.
5. Propose, but do not add without approval: hooks or CI checks for protected paths, formatter after edits, blocking test edits during a fix, and a production-release gate.
6. Commit the scaffold with a clear message. Then tell the user the next step: `sdlc-intent`.
