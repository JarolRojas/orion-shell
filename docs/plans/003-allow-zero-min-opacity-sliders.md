# Plan 003: Allow Full 0%–100% Range on Nexus Translucency Sliders

## Goal
Remove the forced minimum opacity clamps (`0.2` and `0.1`) on the Nexus translucency sliders so the user can freely set any opacity from `0%` to `100%`.

## Files to Edit
1. `modules/nexus/pages/WallpaperAndStyle.qml`
   - In the `Surface opacity` `SliderRow` (`onMoved`), replace `Math.max(0.2, Math.min(1, v))` with `Math.max(0, Math.min(1, v))`.
   - In the `Card opacity` `SliderRow` (`onMoved`), replace `Math.max(0.1, Math.min(1, v))` with `Math.max(0, Math.min(1, v))`.
2. `services/Colours.qml`
   - In `reloadHyprRules()` (Lua branch), change `const alpha = Math.max(0.05, ...)` to `const alpha = Math.max(0, Math.round((transparency.base - 0.03) * 100) / 100);` so very low / zero surface opacity still keeps clean Hyprland blur thresholds.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `modules/nexus/pages/WallpaperAndStyle.qml` and `services/Colours.qml` (never `docs/`).
- Commit with `feat(appearance): allow 0-100% range on Nexus opacity sliders`.
