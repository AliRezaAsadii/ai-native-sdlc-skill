#!/usr/bin/env bash
# Install the AI-native SDLC skill + prompts for one tool.
# Usage: scripts/install.sh <claude|codex|cursor|copilot|windsurf|gemini|generic> [--global | --project DIR]
# Default is --project . (current directory). Existing files are never overwritten (a .new copy is written instead).
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
TOOL="${1:-}"; shift || true
MODE=project; DEST="$PWD"
while [ $# -gt 0 ]; do case "$1" in
  --global) MODE=global ;;
  --project) DEST="$(cd "${2:?--project needs a directory}" && pwd)"; shift ;;
  *) echo "unknown option $1" >&2; exit 2 ;; esac; shift; done

copy() { # src dst  (file or dir contents); never overwrite
  local src="$1" dst="$2"
  if [ -d "$src" ]; then
    mkdir -p "$dst"; (cd "$src" && find . -type f) | while read -r f; do copy "$src/$f" "$dst/$f"; done
  else
    mkdir -p "$(dirname "$dst")"
    if [ -e "$dst" ] && ! cmp -s "$src" "$dst"; then cp "$src" "$dst.new"; echo "exists, wrote $dst.new"
    else cp "$src" "$dst"; echo "installed $dst"; fi
  fi
}
SKILL="$REPO/skills/ai-native-sdlc"
A="$REPO/adapters"
case "$TOOL" in
  claude)
    if [ $MODE = global ]; then B="$HOME/.claude"; else B="$DEST/.claude"; fi
    copy "$SKILL" "$B/skills/ai-native-sdlc"
    copy "$A/claude-code/commands" "$B/commands"
    [ $MODE = project ] && { copy "$A/claude-code/hooks" "$B/hooks"; echo "Hooks copied. Merge adapters/claude-code/settings.example.json into $B/settings.json yourself (not auto-merged)."; } || true ;;
  codex)
    if [ $MODE = global ]; then
      copy "$SKILL" "$HOME/.agents/skills/ai-native-sdlc"
      copy "$A/codex/prompts" "$HOME/.codex/prompts"
      copy "$A/codex/AGENTS.md" "$HOME/.codex/AGENTS.md"
    else
      copy "$SKILL" "$DEST/.agents/skills/ai-native-sdlc"
      copy "$A/codex/AGENTS.md" "$DEST/AGENTS.md"
      echo "Custom prompts (deprecated by OpenAI) are user-level only: run with --global to install them to ~/.codex/prompts."
    fi ;;
  cursor)
    [ $MODE = global ] && { echo "Cursor rules/commands are per project; use --project." >&2; exit 2; }
    copy "$SKILL" "$DEST/.agents/skills/ai-native-sdlc"
    copy "$A/cursor/rules" "$DEST/.cursor/rules"
    copy "$A/cursor/commands" "$DEST/.cursor/commands" ;;
  copilot)
    [ $MODE = global ] && { echo "Copilot instructions are per repository; use --project." >&2; exit 2; }
    copy "$SKILL" "$DEST/.agents/skills/ai-native-sdlc"
    copy "$A/copilot/.github" "$DEST/.github" ;;
  windsurf)
    [ $MODE = global ] && { echo "Windsurf rules are per project; use --project." >&2; exit 2; }
    copy "$SKILL" "$DEST/.agents/skills/ai-native-sdlc"
    copy "$A/windsurf/rules" "$DEST/.windsurf/rules"
    copy "$A/windsurf/workflows" "$DEST/.windsurf/workflows" ;;
  gemini)
    if [ $MODE = global ]; then B="$HOME/.gemini"; copy "$A/gemini/GEMINI.md" "$B/GEMINI.md"; else B="$DEST/.gemini"; copy "$A/gemini/GEMINI.md" "$DEST/GEMINI.md"; fi
    copy "$SKILL" "$DEST/.agents/skills/ai-native-sdlc" 2>/dev/null || true
    copy "$A/gemini/commands" "$B/commands" ;;
  generic)
    copy "$SKILL" "$DEST/.agents/skills/ai-native-sdlc"
    echo "Paste adapters/generic/system-prompt.md as the system prompt and adapters/generic/prompts/*.md as needed." ;;
  *) echo "usage: $0 <claude|codex|cursor|copilot|windsurf|gemini|generic> [--global | --project DIR]" >&2; exit 2 ;;
esac
