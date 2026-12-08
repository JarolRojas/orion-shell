# Orion Shell AI Traceability & Technical Memory

Immutable reverse-chronological technical log linking every `[T-NNN]` task in `docs/DEVLOG.md`, exact Git commits, technical reasoning, and handoff notes for subsequent agents. Never delete historical entries or commit hashes.

## [T-001] 2026-12-08 — Fork Caelestia v2.5.0, Configurable Left/Right Bar Position & Compact Notifications/Toasts (`orion`) {#t-001}
- **Linked DEVLOG:** `docs/DEVLOG.md` (`[T-001]`)
- **Commits (immutable):**
  - `f02f9777` — `feat(bar): make left/right bar position configurable and compact notifications`
  - `5d75cf2a` — `fix(bar): use atomic x bindings for live switching and tighten notification group width`
  - `864e21bc` — `style(toasts): make system toast popups more compact`
  - `31f269aa` — `fix(toasts): preserve rounded toast design and fix notification top padding`
- **Execution:** Direct bootstrap by `agy` prior to installing `tools/run-coder.sh` in `orion-shell`. All future coding tasks must delegate via `./tools/run-coder.sh`.
- **Technical reasoning & mental model:**
  - Branched `orion` from `origin/stable` (`v2.5.0`, `d999d487`) to match the system-installed `/usr/lib/qt6/qml/Caelestia` Qt6 plugin ABI; `~/.config/quickshell/caelestia` symlinks to `~/orion-shell` for live hot-reload.
  - Conditional `anchors.left`/`anchors.right` ternary pairs evaluate sequentially in Qt Quick, briefly activating both anchors and stretching item width to parent width; atomic `x:` bindings completely eliminate the bug and are now enforced by `./tools/check-gates.sh`.
  - `modules/notifications/Wrapper.qml` originally used `Math.max(sidebarPanel.width, content.implicitWidth)` unconditionally; gating it on `sidebarPanel.visible` ensures `notifsBg` hugs compact notifications when the sidebar is closed.
  - `ToastItem.qml` must keep `Tokens.rounding.large` and `Tokens.font.icon.builders.large.scale(...)` (`.normal` does not exist on `icon.builders`).
- **Handoff notes for next AI:**
  - Use `OrionConfig.qml` (`~/.config/caelestia/orion.json`) for new fork settings so no C++ plugin rebuild is needed.
  - Run `./tools/check-gates.sh` before every commit and never push without explicit user permission.
