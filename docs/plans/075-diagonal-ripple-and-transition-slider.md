# Plan 075: Top-Left to Bottom-Right Liquid Ripple & Configurable Transition Duration in Nexus

## Goal
1. Anchor the liquid holographic wallpaper ripple so it expands smoothly from **top-left `(0, 0)`** diagonally across the screen to **bottom-right `(1, 1)`**.
2. Persist a configurable `wallpaperTransitionMs` setting in `services/OrionConfig.qml` (default `2400` ms, range `400..4400` ms), wire it to `modules/background/Wallpaper.qml`, and expose a `SliderRow` control in Nexus (`modules/nexus/pages/WallpaperAndStyle.qml`).

## Files to Edit (4 files; architect will recompile `.frag.qsb` atomically)

1. `assets/shaders/wallpaper_dissolve.frag`
   - Keep the exact same `#version 440` `std140` uniform block and `sampler2D source`.
   - Replace the radial `center` calculation with a fixed **top-left `(0, 0)` to bottom-right `(1, 1)`** expansion:
     - `vec2 delta = qt_TexCoord0 * vec2(1.7778, 1.0);`
     - `float r = length(delta) / 2.04;` (`0.0` at top-left, `1.0` at bottom-right)
     - `vec2 dir = length(delta) > 0.0001 ? normalize(delta) : vec2(0.87, 0.49);`
     - `float warp = fbm(delta * 2.2 + vec2(seed * 0.13, -seed * 0.09)) * 0.24 + fbm(delta * 4.5 - progress * 0.5) * 0.08;`
     - `float field = r * 0.85 + warp;`
     - `float p = progress * 1.38 - 0.05;`
   - Keep the existing `reveal`, `front`, liquid-glass refraction, chromatic sheen, and accent rim glow logic intact.

2. `services/OrionConfig.qml`
   - Add `readonly property int defaultWallpaperTransitionMs: 2400` and `property int wallpaperTransitionMs: defaultWallpaperTransitionMs`.
   - Persist `wallpaperTransitionMs` in `save()` JSON and restore it in `FileView.onLoaded` (clamped `400..4400`).
   - Add `function setWallpaperTransitionMs(ms: int): void` (clamps `400..4400`, sets property, calls `save()`).

3. `modules/background/Wallpaper.qml`
   - On `NumberAnimation { id: anim }`: set `duration: OrionConfig.wallpaperTransitionMs` and `easing.type: Easing.InOutSine`.
   - On cleanup `Timer`: set `interval: OrionConfig.wallpaperTransitionMs + 100`.

4. `modules/nexus/pages/WallpaperAndStyle.qml`
   - Directly below the `ASCII wallpaper` `ToggleRow`, add a `SliderRow`:
     ```qml
     SliderRow {
         Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

         visible: Config.background.wallpaperEnabled
         icon: "animation"
         label: Tr.tr("Wallpaper transition")
         value: (OrionConfig.wallpaperTransitionMs - 400) / 4000
         valueLabel: `${(OrionConfig.wallpaperTransitionMs / 1000).toFixed(1)}s`
         onMoved: v => OrionConfig.setWallpaperTransitionMs(Math.round((400 + Math.max(0, Math.min(1, v)) * 4000) / 100) * 100)
     }
     ```

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `assets/shaders/wallpaper_dissolve.frag`, `services/OrionConfig.qml`, `modules/background/Wallpaper.qml`, `modules/nexus/pages/WallpaperAndStyle.qml` (architect will recompile `.frag.qsb`).
- Commit with: `feat(wallpaper): expand liquid ripple top-left to bottom-right and add Nexus speed slider`
- Do NOT edit `docs/` and do NOT run `git push`.
