# Plan 001: Configurable Global Translucency Sliders in Nexus & Live Hyprland Blur

## Goal
Expose Caelestia's built-in global translucency controls (`base` and `layers` opacity) as live sliders inside Nexus (`Wallpaper & style`), make system toasts (`ToastItem.qml`) respect `Colours.tPalette`, and ensure `Colours.qml::reloadHyprRules()` emits a valid named Hyprland 0.57.2 Lua `hl.layer_rule` so Kawase blur tracks any slider value live.

## Files to Edit
1. `modules/nexus/pages/WallpaperAndStyle.qml`
   - Directly below the existing `ToggleRow` for `Transparency` (`GlobalConfig.appearance.transparency.enabled`), add two `SliderRow` items (with `Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing` and `visible: Colours.transparency.enabled` so they group cleanly inside the same `ConnectedRect` stack):
     - **Base opacity (`icon: "opacity"`):**
       - `label: Tr.tr("Surface opacity")`
       - `value: GlobalConfig.appearance.transparency.base`
       - `valueLabel: `${Math.round(GlobalConfig.appearance.transparency.base * 100)}%``
       - `onMoved: v => GlobalConfig.appearance.transparency.base = Math.round(Math.max(0.2, Math.min(1, v)) * 100) / 100`
     - **Layers opacity (`icon: "layers"`):**
       - `label: Tr.tr("Card opacity")`
       - `value: GlobalConfig.appearance.transparency.layers`
       - `valueLabel: `${Math.round(GlobalConfig.appearance.transparency.layers * 100)}%``
       - `onMoved: v => GlobalConfig.appearance.transparency.layers = Math.round(Math.max(0.1, Math.min(1, v)) * 100) / 100`
2. `services/Colours.qml`
   - In `reloadHyprRules()` (lines 85-95), when `Hypr.usingLua` is true, emit a single valid named Lua rule:
     ```qml
     const alpha = Math.max(0.05, Math.round((transparency.base - 0.05) * 100) / 100);
     Hypr.extras.batchMessage([`eval hl.layer_rule({ name = "caelestia-drawers-blur", match = { namespace = "caelestia-drawers" }, blur = ${transparency.enabled}, ignore_alpha = ${alpha} })`]);
     ```
   - Keep the existing non-Lua (`keyword layerrule`) branch unchanged.
3. `modules/utilities/toasts/ToastItem.qml`
   - Change the default toast background color (`Colours.palette.m3surface`) to `Colours.tPalette.m3surface` (and `m3successContainer` / `m3secondary` / `m3errorContainer` to `Colours.tPalette.*`) so toasts share the shell's translucency.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `modules/nexus/pages/WallpaperAndStyle.qml`, `services/Colours.qml`, and `modules/utilities/toasts/ToastItem.qml` (never `docs/`).
- Commit with `feat(appearance): add Nexus translucency sliders and live Hyprland blur`.
