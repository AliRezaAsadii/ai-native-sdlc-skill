# AI-native SDLC rules

Method: every stage commits one artifact; the next stage reads it. Small, low-risk changes may skip intent and spec (lite mode: short plan, build, test, review); nothing is implemented without a plan. Start spec, plan and review in a fresh session that reads only the previous artifact, the memory file and CODEMAP.md. Unofficial adaptation of Anthropic's "AI-native SDLC playbook" (https://claude.com/resources/articles/the-ai-native-sdlc-playbook).

## Artifacts and where they live
- `intent/<change>/intent.md` what is wanted, why, constraints, open questions
- `intent/<change>/spec.md` numbered requirements (R1..) and flagged concerns
- `intent/<change>/plan.md` files that change, order of work, risks, proof (tests)
- code diff + tests, with pasted build/test/lint output
- PR + review findings, judged against `REVIEW.md`, spec.md and plan.md
- `incidents/<id>.md` incident record, which becomes a new intent.md
- `AGENTS.md` / `CLAUDE.md` short project memory at repo root (under one page)
- `CODEMAP.md` stack and one line per module (purpose, entry point, key files, dependencies, tests); read only the lines you need; update in the same commit when structure changes

## Rules
1. Project definition lives in the repo, not in chat. Read the existing artifact before starting a stage; write the next one before leaving it.
2. Plan before code: make no edits until a plan is written and the human accepts it. Then interrogate it: what could break, riskiest step, options not chosen.
3. If the work departs from plan.md, update plan.md in the same commit.
4. Feedback loop: build, test and lint each run with one command and exit non-zero on failure. Run them before saying "done" and paste the real output.
5. Bug fix: write the failing test first and commit it; then make it pass without editing the test. If a test fails, fix the code, not the test.
6. Keep the memory file short. A mistake made twice goes into it. Long procedures become skills or prompts, not memory lines.
7. Anything that must always hold (protected paths, secrets, production release) is enforced by a hook, CI check or branch protection, not by instruction alone.
8. Review: tag findings by pass (bugs, security, compliance) and severity (Important vs Nit, cap nits). Findings never approve alone; a human code owner approves. The author agent never approves its own PR.
9. Act up to the production gate, never past it. No direct push to main; changes arrive as PRs. Humans decide: accepting intent, spec and plan, risk, merge, and production release (named authorization).
10. Incidents: deterministic detection; the agent diagnoses read-only and writes intent.md (see sdlc-incident).

Templates for each artifact: `.agents/skills/ai-native-sdlc/templates/` (or `.claude/skills/ai-native-sdlc/templates/`) if installed.
Stage prompts: sdlc-start, sdlc-lite, sdlc-intent, sdlc-spec, sdlc-plan, sdlc-build, sdlc-test, sdlc-review, sdlc-deploy, sdlc-incident.
