# Suggested project tree

Items marked (playbook) are named in Anthropic's article; the rest are suggested conventions.

```
my-project/
├─ CLAUDE.md                      (playbook) short project memory. AGENTS.md for other tools
├─ REVIEW.md                      (playbook) review passes, Important vs Nit, nit cap
├─ CODEMAP.md                     (adapted) stack + one line per module; linked from CLAUDE.md
├─ Makefile                       one-command build / test / lint / run
├─ intent/                        (playbook) shared home for the artifact chain
│  └─ 2026-06-02-claims-status/   per-change folder (suggested)
│     ├─ intent.md                what, why, constraints
│     ├─ spec.md                  numbered requirements + flagged concerns
│     └─ plan.md                  files, order, risks, proof
├─ incidents/                     incident records; each yields a new intent.md (suggested)
│  └─ 2026-06-10-ci-failure-rate.md
├─ evals/                         (playbook) 20-50 real tasks as evals; one per incident
│  ├─ check.sh
│  └─ *.json
├─ ops/                           (suggested path)
│  └─ bands.yaml                  (playbook file) response tiers: log / diagnose / propose
├─ .claude/
│  ├─ settings.json               (playbook) team hooks
│  ├─ hooks/                      production-gate.sh, protect-tests.sh
│  ├─ skills/<name>/SKILL.md      (playbook) institutional knowledge, one policy per skill
│  ├─ agents/verifier.md          (playbook) repeated jobs as subagents
│  └─ commands/                   (suggested) sdlc-* slash commands
├─ .github/workflows/
│  └─ agent-evals.yml             (playbook) evals on CLAUDE.md / .claude changes + nightly
└─ src/ ...
```

Rules of thumb: one folder per change keeps the audit trail greppable; never delete artifacts, supersede them; branch protection requires a code owner on every PR.
