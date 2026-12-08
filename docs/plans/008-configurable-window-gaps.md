# Plan 008: Configurable Tiling Window Gaps in OrionConfig & Nexus

## Goal
Lower default tiling gaps to `gaps_in = 4` / `gaps_out = 8`, persist them in `services/OrionConfig.qml` with live Hyprland application (including on `hyprctl reload`), and expose them as `StepperRow` controls in Nexus `Wallpaper & style`.

## Scope (2 files)
1. `services/OrionConfig.qml`
2. `modules/nexus/pages/WallpaperAndStyle.qml`

## Exact Changes

### 1. `services/OrionConfig.qml`
- Add `import qs.services`.
- Add `property int gapsIn: 4` and `property int gapsOut: 8`.
- Add `function applyHyprGaps(): void`:
  - If `Hypr.usingLua`, call `Hypr.extras.batchMessage([`eval hl.config({ general = { gaps_in = ${root.gapsIn}, gaps_out = ${root.gapsOut} } })`]);`.
  - Else call `Hypr.extras.batchMessage([`keyword general:gaps_in ${root.gapsIn}`, `keyword general:gaps_out ${root.gapsOut}`]);`.
- Add `function setGaps(inner: int, outer: int): void`:
  - Clamp `inner` to `Math.max(0, Math.min(32, inner))` and `outer` to `Math.max(0, Math.min(48, outer))`.
  - Assign `root.gapsIn`, `root.gapsOut`, call `root.save()` and `root.applyHyprGaps()`.
- Update `save()` and `storage.onLoaded` to serialize/deserialize `gapsIn` and `gapsOut` (clamped if numeric), calling `root.applyHyprGaps()` at the end of `onLoaded`.
- Add `Component.onCompleted: root.applyHyprGaps()` and `Connections { target: Hypr; function onConfigReloaded(): void { root.applyHyprGaps(); } }`.
- In `IpcHandler` (`target: "orion"`), add `getGaps(): string` (JSON `{ gapsIn, gapsOut }`) and `setGaps(inner: int, outer: int): void`.

### 2. `modules/nexus/pages/WallpaperAndStyle.qml`
- After the `Dark theme` `ToggleRow`, add:
  - `SectionHeader { text: Tr.tr("Window layout") }`
  - `StepperRow { Layout.topMargin: -parent.spacing; first: true; label: Tr.tr("Window gap"); subtext: Tr.tr("Spacing between tiled windows in pixels"); from: 0; to: 32; stepSize: 1; value: OrionConfig.gapsIn; onMoved: v => OrionConfig.setGaps(Math.round(v), OrionConfig.gapsOut) }`
  - `StepperRow { Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing; last: true; label: Tr.tr("Screen edge gap"); subtext: Tr.tr("Margin between tiled windows and screen edges"); from: 0; to: 48; stepSize: 1; value: OrionConfig.gapsOut; onMoved: v => OrionConfig.setGaps(OrionConfig.gapsIn, Math.round(v)) }`

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(layout): add configurable tiling window gaps in Nexus`.
