# Plan 072: Smooth Monospace-Proportioned "ASCII Painting" GPU Shader Transition

## Goal
Refine `assets/shaders/wallpaper_dissolve.frag` and `modules/background/Wallpaper.qml` so the transition feels smooth, unhurried, and genuinely like tiny ASCII characters being softly painted across the desktop (eliminating abrupt jumps, chunky mosaic squares, and harsh binary flicker).

## Files to Edit (2 files only; architect will recompile `.frag.qsb` after edit)

1. `assets/shaders/wallpaper_dissolve.frag`
   - Keep the exact same `#version 440` `std140` uniform block (`qt_Matrix`, `qt_Opacity`, `progress`, `seed`, `origin1`, `origin2`, `accentColor`) and `layout(binding = 1) uniform sampler2D source;` so QML bindings stay 100% compatible.
   - Use a fine monospace-proportioned character grid: `const vec2 grid = vec2(160.0, 54.0);` (tall character cells matching real ASCII proportions) and wider soft transition band `const float band = 0.22;`.
   - Compute a smooth, full-screen propagation threshold `t` spanning the full `[0.0, 0.78]` range (no compressed `[0.1..0.5]` burst!):
     - Combine a gentle diagonal typing sweep (`cellUv.y * 0.42 + cellUv.x * 0.30`), soft radial ripple from `origin1`, and subtle per-character + per-line organic noise so characters paint smoothly line-by-line and organically across the whole screen.
   - Smooth 3-stage painting without harsh jumps or mosaic blur:
     - `p = progress * (0.78 + band)`
     - If `p <= t`: `fragColor = vec4(0.0); return;`
     - If `progress >= 1.0 || p >= t + band`: `fragColor = texture(source, qt_TexCoord0) * qt_Opacity; return;`
     - Active paint front (`f = clamp((p - t) / band, 0.0, 1.0)`):
       - Sample the crisp real texture `vec4 c = texture(source, qt_TexCoord0);` (so actual ASCII glyphs stay sharp as they appear, never blurry mosaic blocks).
       - Within each tall character cell (`local = fract(qt_TexCoord0 * grid)`), softly reveal the glyph top-to-bottom (`float glyphFill = smoothstep(local.y - 0.35, local.y + 0.15, f * 1.25);`).
       - Smooth alpha fade: `float a = smoothstep(0.0, 0.85, f) * mix(0.25, 1.0, glyphFill);`
       - Delicate phosphor/cursor highlight bell curve (`float glow = sin(f * 3.14159265) * (1.0 - f);`) adding a subtle `accentColor.rgb * c.a * glow * 0.30` (soft, zero harsh binary flicker!).
       - Output premultiplied `fragColor = vec4((c.rgb + accentColor.rgb * c.a * glow * 0.30) * a, c.a * a) * qt_Opacity;`.

2. `modules/background/Wallpaper.qml`
   - Update `anim` (`NumberAnimation` on `revealProgress`): `duration: 1350`, `easing.type: Easing.InOutSine`.
   - Update cleanup `Timer` interval from `1100` to `1420`.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `assets/shaders/wallpaper_dissolve.frag` and `modules/background/Wallpaper.qml` (architect will compile `.frag.qsb` and commit).
- Do NOT edit `docs/` and do NOT run `git push`.
