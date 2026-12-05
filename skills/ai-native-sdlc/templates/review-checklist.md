# PR review checklist

Findings never approve or block alone. A human code owner approves. The agent that wrote the code never approves it.

## Inputs
- [ ] intent.md, spec.md, plan.md for this change
- [ ] REVIEW.md, CLAUDE.md
- [ ] Evidence: pasted build/test/lint output or CI check run

## Pass 1 - Bugs
- [ ] Logic errors, broken edge cases, subtle regressions
- [ ] Tests exist for each requirement; no test weakened, skipped or deleted

## Pass 2 - Security
- [ ] Injection risks, authentication gaps
- [ ] No PII or secrets in logs, errors or the diff
- [ ] Protected paths untouched (or change ticket linked)

## Pass 3 - Compliance
- [ ] Diff satisfies every Rn in spec.md
- [ ] Diff matches plan.md (or plan.md updated in the same commit)
- [ ] Design principles and org policies followed

## Report
Tag each finding with its pass and severity. Important = breaks behavior, leaks data or breaches policy. Style and naming = Nit. Cap nits (default 5), summarize the rest as a count. Skip generated files and anything CI already enforces.

## Feedback
- [ ] Same mistake flagged twice -> propose a CLAUDE.md line
- [ ] CLAUDE.md made outdated by this change -> propose the edit
