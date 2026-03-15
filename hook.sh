#!/usr/bin/env bash
# prompt-lint — UserPromptSubmit hook for Claude Code
# Blocks prompts with common token-wasting patterns.
# Prefix your prompt with !! to bypass linting.
#
# Install: see install.sh or README.md

set -euo pipefail

INPUT=$(cat)
PROMPT=$(echo "$INPUT" | jq -r '.prompt // empty')

# Skip empty or very short prompts
WORD_COUNT=$(echo "$PROMPT" | wc -w | tr -d ' ')
if [ "$WORD_COUNT" -lt 4 ]; then
  exit 0
fi

# !! prefix = user explicitly bypasses linting for this prompt
if echo "$PROMPT" | grep -qE '^\s*!!'; then
  exit 0
fi

ISSUES=()

# ── Pattern checks ────────────────────────────────────────────────────────────

# 1. Polite openers — add no information, waste tokens
if echo "$PROMPT" | grep -qiE '^\s*(can you please|could you please|i was wondering|i would like you to|would you mind|please could you|hey claude|hi claude)'; then
  ISSUES+=("Remove polite opener (e.g. 'Can you please') — Claude needs no social niceties")
fi

# 2. Re-stating known context — Claude has session memory
if echo "$PROMPT" | grep -qiE '(as you know|as we discussed|like i mentioned|as i said|you already know|remember when we|we are building|we'\''re building)'; then
  ISSUES+=("Cut context re-explanation — Claude already has session memory")
fi

# 3. Vague openers that delay the actual ask
if echo "$PROMPT" | grep -qiE '^\s*(so,?\s|basically,?\s|just a quick one|quick question[,.]|hey,?\s|um,?\s|ok so)'; then
  ISSUES+=("Remove vague opener — lead directly with the ask")
fi

# 4. Hedge phrases — be direct
if echo "$PROMPT" | grep -qiE "(i think maybe|i'\''m not sure but|not sure if this is right|if that makes sense|if possible|if you can|i guess)"; then
  ISSUES+=("Remove hedge phrases — be direct and specific")
fi

# 5. Unnecessary sign-off or filler at the end
if echo "$PROMPT" | grep -qiE "(thank you in advance|thanks in advance|i appreciate it|let me know what you think\.?\s*$|hope that makes sense\.?\s*$)"; then
  ISSUES+=("Remove closing filler — end at the last instruction")
fi

# 6. Prompt length warning
if [ "$WORD_COUNT" -gt 100 ]; then
  ISSUES+=("Prompt is ${WORD_COUNT} words — can the context be trimmed?")
fi

# ── Clean prompt — exit silently, zero cost ───────────────────────────────────
if [ ${#ISSUES[@]} -eq 0 ]; then
  exit 0
fi

# ── Issues found — block and show suggestions ─────────────────────────────────
{
  echo ""
  echo "  Prompt Lint  "
  echo "  ─────────────────────────────────────────"
  for issue in "${ISSUES[@]}"; do
    echo "  • $issue"
  done
  echo ""
  echo "  Edit your prompt and retry."
  echo "  To skip linting, prefix your prompt with  !!"
  echo ""
} >&2

exit 2
