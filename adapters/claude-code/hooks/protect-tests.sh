#!/bin/bash
# Adapted example: block edits to test files while fixing a bug (SDLC_FIX_TASK=1).
# The agent must make the committed failing test pass without rewriting it.
[ "$SDLC_FIX_TASK" = "1" ] || exit 0
path=$(jq -r '.tool_input.file_path // .tool_input.path // empty' < /dev/stdin)
case "$path" in
  *test_*|*_test.*|*.test.*|*.spec.*|*/tests/*|*/test/*|*/__tests__/*)
    echo "Test files are locked during a fix task. Fix the code, not the test. Ask the human to unlock." >&2
    exit 2 ;;
esac
exit 0
