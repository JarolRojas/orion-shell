# Multi-Agent Roles & Token Optimization (`orion-shell`)

## 1. Multi-Tier Hierarchy
- **Antigravity (`agy` / Gemini) — Head / Architect:** Clarifies requirements, inspects QML/Hyprland architecture, writes surgical plans (`docs/plans/NNN-short-name.md`, `<= 45` lines), selects `--coder deepseek-auto` (simple tasks) vs `--coder auto` (complex tasks), audits full `git diff`, runs live `caelestia shell -r -d` verification, maintains `docs/DEVLOG.md` & `docs/ai-trace.md`, and reports in Spanish. Does NOT directly edit QML/C++/Lua unless user explicitly requests bypassing delegation.
- **DeepSeek (`deepseek-flash` via `claude -p`) — Tier 1A:** Fast coder for straightforward QML styling, config wiring, isolated tweaks (`--coder deepseek-auto`, 4 attempts -> Kimi 3 attempts -> Claude).
- **Kimi (`kimi-k3.1-pro` via `claude -p`) — Tier 1B:** Primary coder for complex multi-file QML/SDF/drawer/C++/Hyprland work (`--coder auto`, 5 attempts -> Claude) and automatic fallback for DeepSeek.
- **Claude (`sonnet` / `opus`) — Tier 2 Master:** Auto-triggered ONLY after Tier-1 exhaustion, or manually ONLY when user explicitly invokes `/claude` or asks for Claude.

## 2. Transparent Attempt Reporting & Immutability
- Whenever a DeepSeek or Kimi attempt fails, briefly tell the user in Spanish why it failed and what the next attempt is fixing.
- Never amend, squash, or delete commits linked in `docs/ai-trace.md`. Never `git push` without explicit user permission.
- Credentials are shared cleanly from `~/.config/orion/deepseek.env` and `~/.config/orion/kimi.env` (never committed).
