# Plan 073: Ultra-Fluid Liquid-Glass / Holographic Ripple Wallpaper Shader

## Goal
Replace the quantized cell-grid transition in `assets/shaders/wallpaper_dissolve.frag` with a silky, continuous, cinema-grade **liquid-ink / holographic ripple expansion** shader (smooth organic FBM noise contour, subtle refractive water-glass displacement along the wavefront, delicate chromatic sheen, and soft Orion accent rim glow) that looks effortlessly fluid at 60–144 FPS for both ASCII toggles and normal wallpaper changes.

## Files to Edit (2 files only; architect will recompile `.frag.qsb` atomically)

1. `assets/shaders/wallpaper_dissolve.frag`
   - Keep the exact same `#version 440` `std140` uniform block (`qt_Matrix`, `qt_Opacity`, `progress`, `seed`, `origin1`, `origin2`, `accentColor`) and `layout(binding = 1) uniform sampler2D source;`.
   - Implement smooth 2D value noise (`vnoise(vec2 p)`) and 3-octave FBM (`fbm(vec2 p)`) — NO blocky `floor(cell)` quantization!
   - Compute a smooth organic expanding wavefront from `origin` (keep origin gracefully near the center `vec2 center = mix(vec2(0.5, 0.5), origin1, 0.45);` so the bloom always feels balanced and fills the screen smoothly):
     - Aspect-corrected radial distance `vec2 delta = (qt_TexCoord0 - center) * vec2(1.7778, 1.0);`
     - `float r = length(delta);`
     - `vec2 dir = r > 0.0001 ? delta / r : vec2(1.0, 0.0);`
     - Organic fluid warp: `float warp = fbm(delta * 2.6 + vec2(seed * 0.13, -seed * 0.09)) * 0.32 + fbm(delta * 5.2 - progress * 0.6) * 0.10;`
     - `float field = r * 0.58 + warp;` (normalized cleanly so `p = progress * 1.48 - 0.12` starts completely invisible at `progress == 0.0` and finishes 100% solid & settled across all 4 corners well before `progress == 1.0`).
     - Soft feathered mask: `float reveal = smoothstep(-0.10, 0.06, p - field);`
     - If `reveal <= 0.001`: `fragColor = vec4(0.0); return;`
     - If `progress >= 1.0`: `fragColor = texture(source, qt_TexCoord0) * qt_Opacity; return;`
     - Silky wavefront ribbon (`float front = exp(-pow((p - field) / 0.055, 2.0)) * (1.0 - smoothstep(0.85, 1.0, progress));`):
       - Liquid-glass refraction offset: `vec2 refractUv = clamp(qt_TexCoord0 - dir * 0.016 * front, 0.001, 0.999);`
       - Delicate prismatic chromatic sheen along `dir`:
         `float ca = 0.0045 * front;`
         `float cr = texture(source, clamp(refractUv + dir * ca, 0.001, 0.999)).r;`
         `vec4 cg = texture(source, refractUv);`
         `float cb = texture(source, clamp(refractUv - dir * ca, 0.001, 0.999)).b;`
         `vec3 rgb = vec3(cr, cg.g, cb);`
       - Subtle luminous Orion accent rim glow: `rgb += accentColor.rgb * cg.a * front * 0.28;`
       - Output premultiplied `fragColor = vec4(rgb * reveal, cg.a * reveal) * qt_Opacity;`.

2. `modules/background/Wallpaper.qml`
   - Update `anim` (`NumberAnimation` on `revealProgress`): `duration: 1150`, `easing.type: Easing.OutCubic` (snappy start, silky long deceleration tail).
   - Update cleanup `Timer` interval to `1220`.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `assets/shaders/wallpaper_dissolve.frag` and `modules/background/Wallpaper.qml` (architect will compile `.frag.qsb` and commit).
- Do NOT edit `docs/` and do NOT run `git push`.
