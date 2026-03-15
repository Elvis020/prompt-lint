#!/usr/bin/env bash
# prompt-lint uninstaller

set -euo pipefail

HOOK_DEST="$HOME/.claude/hooks/prompt-lint.sh"
SETTINGS_FILE="$HOME/.claude/settings.json"

if ! command -v jq &>/dev/null; then
  echo "Error: jq is required. Install it first."
  exit 1
fi

# Remove hook script
if [ -f "$HOOK_DEST" ]; then
  rm "$HOOK_DEST"
  echo "✓ Removed $HOOK_DEST"
else
  echo "  Hook script not found (already removed?)"
fi

# Remove hook entry from settings.json
if [ -f "$SETTINGS_FILE" ]; then
  UPDATED=$(jq \
    --arg dest "$HOOK_DEST" \
    'if .hooks.UserPromptSubmit then
       .hooks.UserPromptSubmit = [
         .hooks.UserPromptSubmit[] |
         select(.hooks | map(.command) | index($dest) | not)
       ]
     else . end' \
    "$SETTINGS_FILE")
  echo "$UPDATED" > "$SETTINGS_FILE"
  echo "✓ Removed hook from $SETTINGS_FILE"
fi

echo ""
echo "prompt-lint uninstalled."
