---
name: claude
description: Escalate directly to Claude Master (--coder claude) ONLY when the user explicitly invokes /claude or asks for Claude, enriching the plan with original task context, prior attempts/commits from docs/ai-trace.md, and the user's latest explanation.
---

# Direct Escalation to Claude Master (`/claude`)

Use **ONLY** when the user explicitly asks for Claude or invokes `/claude`.

1. Gather original task context from `docs/DEVLOG.md`, prior DeepSeek/Kimi commits and failure reasons from `docs/ai-trace.md`, and the user's latest explanation.
2. Write a diagnostic escalation plan (`<= 65` lines) in `docs/plans/NNN-claude-<short-name>.md`.
3. Run `./tools/run-coder.sh docs/plans/NNN-claude-<short-name>.md --coder claude`.
4. Audit the full `git diff`, verify `./tools/check-gates.sh` and `caelestia shell -r -d`, update `docs/DEVLOG.md` & `docs/ai-trace.md`, and report concisely in Spanish.
