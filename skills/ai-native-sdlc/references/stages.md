# Stage details

Condensed from Anthropic's AI-native SDLC playbook. Read the matching section when running a stage.

## Plan: intent.md
- Entry routes: a person's idea, a filed ticket, or an incident alert (Maintain).
- Originator describes the problem in their own words (what they cannot do today, who is affected, what better looks like, what is out of scope). No formal language needed.
- Brainstorm until concrete. Ask the questions an analyst would: scope, users, constraints, success.
- Write with the intent template (problem, proposed outcome, affected users and systems, constraints, open questions). Originator corrects. Commit: author and timestamp join the record.
- Home: an `intent/` folder in the product repo. Contributors without git can use a VCS connector so the agent commits markdown for them.
- Accept/reject decision = merge or closed review. Accepting starts Design.
- Measure: time from first conversation to committed intent.md; share of intents accepted into Design; later edits to intent.md after the first spec.md commit.

## Design: spec.md
- Input: accepted intent.md plus org skills for brand, security, compliance, UX.
- Prompt pattern: read intent.md, produce a requirements and design spec for our codebase, apply available skills, write spec.md, describe areas of concern especially contradicting policies.
- Numbered requirements (R1..Rn) so the plan can cite them; flagged concerns numbered too (adapted: the numbering is ours, not the playbook's).
- Product owner reviews the spec (does not write it): solves the stated problem? open questions answered or carried forward? Resolve flagged concerns first, with the policy owner.
- Commit spec.md next to intent.md. A human decides whether it goes to build.
- Later automation: accepting intent.md triggers a non-interactive job that commits spec.md as a PR.
- Measure: time intent.md commit to spec.md commit; spec.md commits after first plan.md commit (rework).

## Build: plan.md
- Start in plan mode (read-only; the agent cannot edit until the plan is accepted).
- Give it intent.md and spec.md (whichever exist); let it interview you; ask for files that change, order of work, tests that prove it.
- Interrogate: what could it break, which step is riskiest, what options were not chosen.
- Iterate until an engineer who never saw the conversation could implement it from the plan alone.
- Commit plan.md. The PR review later checks the diff against it.
- Accept and implement; with a solid plan often one pass. Departure from plan -> update plan.md in the same commit (a hook can enforce this).
- Auto mode (apply without per-edit prompts) becomes the default for routine work once guardrails mature: tuned CLAUDE.md, skills, hooks, a runnable test suite; tight spec, small blast radius, code the tests already cover.
- Measure: share of changes merging from first pass; rework cycles; how often merged diff matches plan.md.

## Parallel sessions and subagents
- Parallel session = another full instance in its own git worktree (`claude --worktree feature-auth`). Sessions know nothing about each other. Split work by files from the plan; tasks that share files run in one session, in order.
- Start with two or three; the ceiling is how many streams you can review properly.
- Subagent = scoped helper inside one session (own context window and tool limits), defined in `.claude/agents/*.md` (name, when to use, tools). Examples: code simplifier, verifier, researcher. Commit them.
- Measure: concurrent sessions per engineer while review quality holds; merged changes per engineer read with rework rate.

## Source of truth (legacy systems sidebar)
For every artifact name one system of record; others hold a copy or link. Options: repo is the record; Jira/ServiceNow is the record and markdown is a working copy (agent reads it at session start and writes back through an MCP connector); minimum bar = linkage (record ID in the file, commit SHA in the ticket).

## CLAUDE.md
- Run `/init`, then cut to what a new joiner needs on day one: build/test/lint commands, conventions that matter, things the agent gets wrong.
- Root of the repo, in git, changes reviewed like code, under a page.
- Mistake made twice -> into CLAUDE.md.
- Sections: Commands, Conventions, Architecture, Things Claude gets wrong (see `templates/CLAUDE.md`).

## Skills vs CLAUDE.md vs hook
- CLAUDE.md: always-on context, short.
- Skill: institutional knowledge applied consistently, loaded when the description matches. Folder with SKILL.md (frontmatter says when it triggers). Lives at `.claude/skills/<name>/` or in a plugin. Test that it triggers by asking different ways.
- Hook: deterministic; use when a policy must hold without exception. Skill makes violations rare, hook makes them close to impossible.

## Test
- Feedback loop: tests, build, or screenshot diff, run by the agent through the whole task.
- Wrap checks in single targets (`make test`) that exit non-zero on failure. List them in CLAUDE.md with an example of healthy output.
- Make the target quantifiable ("all tests in test_status.py pass", "endpoint returns 200 with the new field").
- Bug fix: reproduce as a failing test, confirm it fails for the expected reason, commit it, then fix without editing the test (hook-enforced or rejected in review).
- UI: implement, screenshot, compare to the mock, adjust. Two or three rounds is normal.
- Done means: run build, test, lint; paste the output. If a test fails fix the code, not the test.
- Optional verifier subagent: fresh context runs the app after the session thinks it is done; reports only, fixes nothing.
- Measure: first-pass CI success for agent changes; review time per PR; change failure rate.
- Continuous evals: 20 to 50 real tasks as evals (prompt plus checks). Run in CI on a schedule and on any change to CLAUDE.md, skills or hooks. Gate config changes on the pass rate. Each incident becomes an eval.

## Deploy: PR review
- All PRs get the same review passes with findings ranked by severity.
- `REVIEW.md` at repo root: passes (bugs, security, compliance vs spec.md/plan.md/design principles), what counts as Important vs Nit, nit cap, what not to report (generated files, anything CI enforces).
- Findings do not approve or block alone; branch protection still needs a code owner.
- `@claude` on a review comment: the agent addresses it and pushes the fix. For its own PRs it can sweep unresolved comments and failing checks until green and waiting on the code owner.
- Review finding made twice -> CLAUDE.md. Review also flags when a change makes CLAUDE.md outdated.
- Monthly: rate findings, cap nits.
- Separation of duties: the agent that wrote the code cannot approve it.
- Setup: managed Code Review service (admin enables it; `@claude review` asks for a fresh review) or `claude-code-action` in your CI (`@claude` fix loop). A platform engineer can gate merges on the check run's machine-readable severity counts.
- Measure: time to first review; defects caught before merge vs escaping.

## Deploy: gates and CI/CD
- List the human approvals that must survive (change sign-off, release authorization, protected path edits). Express each as a hook. Team hooks in `.claude/settings.json`; non-negotiable ones in managed settings that engineers cannot switch off. A block explains itself and says how to get approval.
- Run the agent non-interactively in CI (`claude -p`), sandboxed, short-lived scoped tokens, no standing production credentials. Start read-only (triage a failed build, draft a changelog), then write steps that arrive as PRs.
- Expose deploy, status and rollback as scoped tools. Tier autonomy by environment: dev deploys freely; production: agent prepares, release manager authorizes.
- Rollback: single command, rehearsed in staging.
- Principle: the agent may act up to the production gate and cannot pass it.

## Maintain: close the loop
- Pick one metric with a stable rolling baseline (CI failure rate, post-deploy 5xx rate, PR cycle time).
- Deterministic detection script (rolling mean and sigma, rules like Western Electric); no model involved.
- Tiers in versioned config (`bands.yaml`): 1 sigma log; 2 sigma agent diagnoses read-only; 3 sigma agent may act only by opening a PR or triggering a pre-approved runbook.
- Agent writes the diagnosis as intent.md (anomaly and evidence, proposed outcome, affected systems, open questions). Service owner triages: fix now, schedule, dismiss. Dismissals tune the bands.
- When a fix ships, add an eval for the incident.
- Headless loop (agent starts it, no person in the path): put an independent confidence gate between stages, a deterministic check or an adversarial reviewing agent, that decides whether the previous output continues or escalates to a human. Claude runs stateless.
- Example responses: CI failure rate at 3 sigma -> quarantine the flaky test or open a revert PR; post-deploy 5xx at 3 sigma with a deploy in the window -> trigger the existing rollback pipeline; PR cycle time drift -> report to leadership.
- Measure: time from breach to intent.md in the triage queue; share of findings that become merged fixes; repeat incidents of the same class.
- Also: scheduled codebase security scans (findings through the same gates; anything larger than one PR becomes an intent.md), and an incident channel where findings and post-mortem lessons are written to a version-controlled lessons file.
