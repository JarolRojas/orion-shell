---
name: plan-and-delegate
description: Break an Orion Shell task into a surgical <=45-line plan, run the DeepSeek/Kimi coder router, audit full QML/UI diffs, verify live hot-reload, update DEVLOG.md and ai-trace.md, and report in Spanish.
---

# Plan & Delegate Workflow (`orion-shell`)

1. Inspect only the target QML/C++/Lua files needed to specify exact paths, property names, tokens, and coordinates.
2. Write a compact plan (`<= 45` lines) in `docs/plans/NNN-short-name.md` (exact files, exact changes, `./tools/check-gates.sh` verification, Conventional Commit message, never staging `docs/`).
3. Run `./tools/run-coder.sh docs/plans/NNN-short-name.md`:
   - Simple tasks: `--coder deepseek-auto --turns 12` (DeepSeek 4 -> Kimi 3 -> Claude).
   - Complex tasks: `--coder auto --turns 16` (Kimi 5 -> Claude).
   - Never pass `--coder claude` unless the user explicitly invoked `/claude` or asked for Claude.
4. Audit the **full `git diff`** of the coder's commit, run `./tools/check-gates.sh`, and reload live with `caelestia shell -r -d` to verify zero QML errors/warnings.
5. Prepend `[T-NNN]` to `docs/DEVLOG.md` and `docs/ai-trace.md`, commit `docs/` cleanly, and report concisely in Spanish (zero emojis).
