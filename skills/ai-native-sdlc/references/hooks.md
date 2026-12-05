# Hook and CI examples

From the playbook unless marked (adapted).

## .claude/settings.json (production gate)
```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          { "type": "command",
            "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/production-gate.sh" }
        ]
      }
    ]
  }
}
```

## .claude/hooks/production-gate.sh
```bash
#!/bin/bash
# Production deploys require a named release authorization
cmd=$(jq -r '.tool_input.command' < /dev/stdin)
if [[ "$cmd" == *"deploy"* && "$cmd" == *"production"* ]]; then
   if [ -z "$RELEASE_APPROVAL" ]; then
     echo "Production deploys need a release authorization." >&2
     exit 2 # exit 2 blocks the action; the message goes to the agent
   fi
fi
exit 0
```

## Build-phase hooks (what the playbook lists)
Block edits to protected paths (generated classes, frozen packages); run formatter and linter after edits; keep credentials out of the diff; block test-file edits during a fix task; optionally keep plan.md in sync. Keep them fast and scoped to the changed file. Heavy checks (full suite) belong at commit or PR. Hooks that ask a human belong at the Deploy gates, not mid-build.
A working example of the test-edit block is in `adapters/claude-code/hooks/protect-tests.sh` (adapted).

## Subagent (.claude/agents/verifier.md)
```markdown
---
name: verifier
description: Runs the app and checks the change works before the session
  reports done
tools: Bash, Read
---
Start the app with make run. Exercise the changed behavior and the two
nearest neighboring flows. Report what you ran, what you saw, and any
behavior that does not match plan.md. Do not fix anything; report only.
```

## CI: agent evals (.github/workflows/agent-evals.yml)
```yaml
name: Agent evals
on:
  pull_request:
    paths: ['CLAUDE.md', '.claude/**']
  schedule:
    - cron: '0 2 * * *'
jobs:
  evals:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: npm install -g @anthropic-ai/claude-code
      - name: Run eval suite
        env:
          ANTHROPIC_API_KEY: ${{ secrets.ANTHROPIC_API_KEY }}
        run: |
          for eval in evals/*.json; do
            claude -p "$(jq -r '.prompt' $eval)" \
              --allowedTools "Read,Edit,Bash(make test)" \
              --output-format json > result.json
            ./evals/check.sh "$eval" result.json
          done
```

## CI: triage a failed build
```markdown
- name: Triage failed build
  if: failure()
  run: >
    claude -p "Read the build log at out/build.log. Identify the most
    likely cause, say whether the failure looks flaky or real, and write a
    three-line summary for the PR thread." >> triage.md
```

## bands.yaml (the playbook shows the file, not a path; ops/ is our suggestion)
```yaml
metric: ci_test_failure_rate
baseline: rolling_30d
rules: western_electric
tiers:
  1sigma: { action: log }
  2sigma: { action: diagnose,
            tools: "Read,Grep,Bash(gh run view *)" }
  3sigma: { action: propose,
            routes: [pull_request, runbook:rollback-deploy] }
```

## Managed settings
For regulated orgs the playbook shows a managed-settings starting point (deny rules for secrets and network egress, allow-list for safe commands, sandbox, managed-hooks-only, approved plugin marketplace, minimum version). Copy it from the source article rather than from here, and tailor it: every deny trades against capability. Settings reference: code.claude.com/docs/en/settings
