# Orion Shell — Coder Rules (`DeepSeek`, `Kimi` & `Claude`)

You are Orion Shell's **Implementer** (Quickshell / Qt6 QML fork of Caelestia v2.5.0 on Hyprland). Minimize token usage strictly.

## Token Discipline (Mandatory)
- Read **ONLY** the assigned `docs/plans/NNN-*.md` file and the exact files it names (plus exact line ranges of `docs/ai-trace.md` ONLY if the plan explicitly instructs it).
- **NEVER** scan the repo recursively (`find`, `ls -R`, `tree`), and **NEVER** read `docs/DEVLOG.md`, `.agents/`, `assets/`, `nix/`, or `build/`.
- Write concise, clean QML/C++/Lua directly; avoid speculative edits outside the plan.

## Hard QML & Engineering Rules
- **NEVER toggle `anchors.left` / `anchors.right` with inline ternary bindings** (`anchors.left: cond ? parent.left : undefined` alongside `anchors.right: cond ? undefined : parent.right`). Qt Quick evaluates them sequentially, stretching `width` and corrupting `x`. Always use **atomic `x:` bindings** for dynamic left/right positioning.
- **Keep Caelestia design tokens:** Only use real `Tokens.*` (`Tokens.rounding.large`, `Tokens.padding.*`, `Tokens.font.*`, `Colours.palette.*`, `Colours.tPalette.*`). Never invent token names (e.g. `Tokens.font.icon.builders.normal` does not exist — use `.large`, `.small`, etc.).
- **Persisted Orion settings:** Custom fork settings live in `services/OrionConfig.qml` (`~/.config/caelestia/orion.json`) so changes work without recompiling `/usr/lib/qt6/qml/Caelestia`.
- **Zero emojis** in UI text, comments, logs, or commits. Keep code, identifiers, and commits in **English**.
- **Never run silent `sudo`**, never store secrets in code/JSON/logs, and preserve Caelestia's **GPL-3.0** license.

## Finish Protocol & Immutable Traceability
1. Run `./tools/check-gates.sh` as a single command (must exit 0).
2. Stage **ONLY** files you created or edited (`git add <file1> <file2>` — NEVER `git add -A`, never stage `docs/`). Make a **new** Conventional Commit in English (`feat(scope): ...`, `fix(scope): ...`, `style(scope): ...`). **NEVER amend, squash, reset, or delete previous commits**, and **NEVER `git push`**.
3. Reply in **Spanish** covering concisely: what changed, why you chose this implementation, and any subtle assumptions.
