#!/usr/bin/env bash
# prompt-lint installer
# Copies the hook to ~/.claude/hooks/ and registers it in ~/.claude/settings.json

set -euo pipefail

HOOK_DIR="$HOME/.claude/hooks"
SETTINGS_FILE="$HOME/.claude/settings.json"
HOOK_SRC="$(cd "$(dirname "$0")" && pwd)/hook.sh"
HOOK_DEST="$HOOK_DIR/prompt-lint.sh"

# ── Dependency check ──────────────────────────────────────────────────────────
if ! command -v jq &>/dev/null; then
  echo "Error: jq is required but not installed."
  echo ""
  echo "Install it with:"
  echo "  macOS:   brew install jq"
  echo "  Ubuntu:  sudo apt install jq"
  echo "  Windows: winget install jqlang.jq"
  exit 1
fi

# ── Copy hook script ──────────────────────────────────────────────────────────
mkdir -p "$HOOK_DIR"
cp "$HOOK_SRC" "$HOOK_DEST"
chmod +x "$HOOK_DEST"
echo "✓ Hook installed to $HOOK_DEST"

# ── Register hook in settings.json ───────────────────────────────────────────
HOOK_ENTRY=$(cat <<EOF
{
  "matcher": "",
  "hooks": [
    {
      "type": "command",
      "command": "$HOOK_DEST",
      "timeout": 10
    }
  ]
}
EOF
)

if [ ! -f "$SETTINGS_FILE" ]; then
  # No settings file — create one from scratch
  echo "{}" > "$SETTINGS_FILE"
fi

CURRENT=$(cat "$SETTINGS_FILE")

# Check if UserPromptSubmit hooks already exist
HAS_HOOK=$(echo "$CURRENT" | jq '.hooks.UserPromptSubmit // [] | map(select(.hooks[].command == "'"$HOOK_DEST"'")) | length')

if [ "$HAS_HOOK" -gt 0 ]; then
  echo "✓ Hook already registered in $SETTINGS_FILE (skipped)"
else
  UPDATED=$(echo "$CURRENT" | jq \
    --argjson entry "$HOOK_ENTRY" \
    '.hooks.UserPromptSubmit = ((.hooks.UserPromptSubmit // []) + [$entry])')
  echo "$UPDATED" > "$SETTINGS_FILE"
  echo "✓ Hook registered in $SETTINGS_FILE"
fi

echo ""
echo "prompt-lint installed successfully."
echo ""
echo "  Every prompt will now be linted before it reaches Claude."
echo "  Prefix a prompt with !! to bypass linting."
echo ""
echo "  To uninstall: bash uninstall.sh"
