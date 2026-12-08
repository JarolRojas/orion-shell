# Orion Shell Development Log

Reverse-chronological record of completed tasks in `~/orion-shell` (fork of `caelestia-dots/shell` v2.5.0, GPL-3.0). Entries and commit links are permanent (`docs/ai-trace.md`).

## [T-002] 2026-12-08 — Configurable Global Translucency Sliders in Nexus & Live Hyprland Blur (`orion`)
- **Requested task:** Add subtle translucency across the bar, launcher, drawers, and toasts, and make it configurable directly from Nexus.
- **Solution summary:**
  - Added two live `SliderRow` controls (`Surface opacity` -> `GlobalConfig.appearance.transparency.base`, `Card opacity` -> `GlobalConfig.appearance.transparency.layers`) directly below the `Transparency` toggle in `modules/nexus/pages/WallpaperAndStyle.qml` (`15207867`).
  - Updated `services/Colours.qml::reloadHyprRules()` to emit a valid named Hyprland 0.57.2 Lua `hl.layer_rule` (`name = "caelestia-drawers-blur"`) with dynamic `ignore_alpha` so Kawase blur updates in real time as the sliders move (`15207867`).
  - Switched `modules/utilities/toasts/ToastItem.qml` background colors to `Colours.tPalette.*` so system toasts share shell translucency (`15207867`).
  - Applied an initial frosted-glass preset (`base: 0.76, layers: 0.48`) in `~/.config/caelestia/shell.json` and lowered `ignore_alpha` to `0.15` in `~/.config/hypr/hyprland.lua`.
- **Files touched:** `modules/nexus/pages/WallpaperAndStyle.qml`, `services/Colours.qml`, `modules/utilities/toasts/ToastItem.qml`, `docs/plans/001-nexus-translucency-sliders-and-blur.md`, `docs/DEVLOG.md`, `docs/ai-trace.md`.
- **Traceability:** `docs/ai-trace.md#t-002` | Plan: `docs/plans/001-nexus-translucency-sliders-and-blur.md` | Commits: `15207867`
- **Verification:** `./tools/check-gates.sh` (pass: 19 QML files), `caelestia shell -r -d` (`Configuration Loaded`, 0 errors), `hyprctl reload` (`ok`).
- **Next step:** User tests `Super + I` -> `Wallpaper & style` -> `Surface opacity` / `Card opacity` live sliders across bar, launcher, dashboard, and toasts.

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
