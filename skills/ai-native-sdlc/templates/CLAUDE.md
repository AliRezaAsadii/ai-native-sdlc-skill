# <Project name>

<!-- Keep under one page. Cut anything stale. Mistake made twice -> add it. -->

## Commands
- Build: make build   (healthy: "Build succeeded")
- Test: make test     (all green; never skip or delete a failing test)
- Lint: make lint     (zero warnings)
- Run: make run

## Conventions
- <language/framework versions, style rules that matter>
- Every endpoint/feature needs a test in <path>.

## Architecture
- <dir>/ - <what lives here>
- Module map: see CODEMAP.md (read the relevant lines only).
- intent/ holds intent.md, spec.md and plan.md for each change.

## Workflow (adapted)
- Start every change in plan mode. Read intent/<change>/spec.md first.
- Commit the approved plan as intent/<change>/plan.md. Update it in the same commit if the work departs from it.
- Run build, test and lint before reporting a task complete, and paste the output.
- If a test fails, fix the code, not the test.

## Things the agent gets wrong
- <e.g. do not bump dependency versions; platform team owns them>
- <e.g. legacy v1/ package is frozen; changes go in v2/>
