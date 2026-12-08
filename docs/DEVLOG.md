# Orion Shell Development Log

Reverse-chronological record of completed tasks in `~/orion-shell` (fork of `caelestia-dots/shell` v2.5.0, GPL-3.0). Entries and commit links are permanent (`docs/ai-trace.md`).

## [T-001] 2026-12-08 — Fork Caelestia v2.5.0, Configurable Left/Right Bar Position & Compact Notifications/Toasts (`orion`)
- **Requested task:** Fork `caelestia-dots/shell` into `JarolRojas/orion-shell`, add a live Nexus setting to anchor the vertical bar on Left or Right (mirroring opposing side drawers cleanly), and make notifications and system toasts slightly more compact.
- **Solution summary:**
  - Created `services/OrionConfig.qml` (`barPosition` persisted in `~/.config/caelestia/orion.json` + IPC target `orion`) and added a native **Position (`Left` / `Right`)** `SelectRow` in `modules/nexus/pages/panels/TaskbarPanel.qml` (`f02f9777`).
  - Made `Exclusions.qml`, `BarWrapper.qml`, `ClipWrapper.qml`, `Panels.qml`, `ContentWindow.qml`, `Regions.qml`, `Interactions.qml`, and all side-drawer wrappers react dynamically to `OrionConfig.barOnRight`, replacing conditional `anchors.left`/`anchors.right` ternary pairs with atomic `x:` bindings so live Left <-> Right switching never stretches widths (`f02f9777`, `5d75cf2a`).
  - Compacted popup notifications (`84%` width, tight `notifsBg` width when sidebar is closed) and system toasts (`86%` width while preserving original rounded Material 3 proportions) (`f02f9777`, `5d75cf2a`, `864e21bc`, `31f269aa`).
- **Files touched:** `services/OrionConfig.qml`, `modules/nexus/pages/panels/TaskbarPanel.qml`, `modules/drawers/{Exclusions,Panels,ContentWindow,Regions,Interactions}.qml`, `modules/bar/{BarWrapper,popouts/ClipWrapper}.qml`, `modules/{osd,session,sidebar}/Wrapper.qml`, `modules/notifications/{Wrapper,Content,Notification}.qml`, `modules/utilities/toasts/{Toasts,ToastItem}.qml`.
- **Traceability:** `docs/ai-trace.md#t-001` | Commits: `f02f9777`, `5d75cf2a`, `864e21bc`, `31f269aa`
- **Verification:** `./tools/check-gates.sh` (pass), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors), live `reserved: 10 10 60 10` <-> `60 10 10 10` verified in Hyprland.
- **Next step:** Delegate all subsequent `orion-shell` features through `./tools/run-coder.sh` (DeepSeek/Kimi).
