# Incident: <metric or ticket> - <date>
Detected by: <script / alert / ticket / channel>   Band: <1sigma | 2sigma | 3sigma>
Status: triage.   <!-- triage | fix now | scheduled | dismissed -->

## Anomaly and evidence
What moved, by how much, vs baseline. Links to logs, queries, runs.

## Diagnosis
Most likely cause and confidence. Read-only findings only.

## Action taken
None / PR #<n> through the review gate / runbook <name> (pre-approved).

## Proposed outcome
What should be true after the fix.

## Affected systems
<services, users, data>

## Open questions
<what the next Plan stage must answer>

## Follow-ups
- [ ] New intent.md: intent/<change>/intent.md
- [ ] Eval added for this incident: evals/<name>.json
- [ ] Lesson added to CLAUDE.md or lessons file
- [ ] Bands tuned (if dismissed as noise)
