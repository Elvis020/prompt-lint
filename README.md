# prompt-lint

A Claude Code hook + skill that helps you write leaner, more efficient prompts — saving input tokens and building better prompting habits over time.

## What it does

**Hook (automatic):** Fires on every prompt before it reaches Claude. If it detects token-wasting patterns, it blocks the prompt and shows you exactly what to fix. Zero Claude token cost.

**Skill (manual):** Run `/prompt-lint` for a detailed audit of any prompt — with a rewritten lean version and word count comparison.

### Patterns detected

| Pattern | Example | Why it wastes tokens |
|---|---|---|
| Polite openers | "Can you please..." | Claude needs no social niceties |
| Context re-explanation | "As we discussed, we're building..." | Claude has session memory |
| Vague openers | "So basically..." / "Quick question" | Delays the actual ask |
| Hedge phrases | "I think maybe..." / "if possible" | Weakens the instruction |
| Closing filler | "Thanks in advance" / "Hope that makes sense" | Adds nothing after the last instruction |
| Overlong prompts | 100+ words | Prompts to check if context can be trimmed |

---

## Install

**Requirements:** [`jq`](https://jqlang.github.io/jq/) must be installed.

```bash
# macOS
brew install jq

# Ubuntu/Debian
sudo apt install jq
```

### Hook (automatic linting)

```bash
git clone https://github.com/YOUR_USERNAME/prompt-lint.git
cd prompt-lint
bash install.sh
```

Restart Claude Code. Every prompt will now be linted automatically.

### Skill (manual audits)

Copy `skill.md` to your Claude skills directory:

```bash
cp skill.md ~/.claude/skills/prompt-lint.md
```

Then use it anytime with `/prompt-lint`.

---

## Usage

### Hook

Just prompt normally. If issues are found, you'll see:

```
  Prompt Lint
  ─────────────────────────────────────────
  • Remove polite opener — Claude needs no social niceties
  • Cut context re-explanation — Claude already has session memory

  Edit your prompt and retry.
  To skip linting, prefix your prompt with  !!
```

Fix your prompt and retry. To bypass for a specific prompt (e.g. when you intentionally need to provide context), prefix it with `!!`:

```
!! Here's a long prompt I want to send as-is...
```

### Skill

Invoke manually:

```
/prompt-lint
```

Paste any prompt when asked. Claude will return:
- A list of issues with explanations
- A rewritten lean version
- Word count before/after
- A personalised tip based on your patterns

---

## Uninstall

```bash
bash uninstall.sh
```

---

## Contributing

PRs welcome — especially new pattern detections in `hook.sh`.
