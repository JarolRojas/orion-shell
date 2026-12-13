# Plan 071 (Claude Escalation): Real GPU Fragment Shader (`ShaderEffect` + `.qsb`) for Organic Wallpaper Decomposition

## Root Cause Confirmed on Live Arch System
In commit `9ce8bac0` (`[T-047]`), `Canvas { id: dissolveMask; visible: false; layer.enabled: slide.masking }` STILL produced zero visible animation because Qt 6 `QQuickCanvasItem` skips `onPaint()` completely whenever `visible: false`, leaving `dissolveMask` empty for 920 ms until `layer.enabled` turned off and the new wallpaper popped in abruptly.

**Available tool verified on this machine:** `/usr/lib/qt6/bin/qsb` (`qsb 6.12.1`) is installed (the repo already uses `#version 440` `std140` shaders in `plugin/src/Caelestia/Blobs/shaders/blob.frag`).

## Goal
Replace the `Canvas` + `MultiEffect` hack in `modules/background/Wallpaper.qml` with a real, 60–144 FPS **Qt6 GPU `ShaderEffect`** compiled via `/usr/lib/qt6/bin/qsb` that renders a crisp, dramatic **organic digital block-decomposition wave** propagating across the desktop on EVERY wallpaper change (Nexus, Launcher, Random, Upload, and `>ascii` toggle), with `0%` idle GPU overhead when finished. Also fix the unrelated anchor warning in `modules/nexus/common/WallItem.qml`.

## Files (4 files)

1. **Create `assets/shaders/wallpaper_dissolve.frag`** (`#version 440`, Qt 6.12 RHI `std140`):
   - Inputs: `layout(location = 0) in vec2 qt_TexCoord0; layout(location = 0) out vec4 fragColor;`
   - Uniform block (`layout(std140, binding = 0) uniform buf`):
     - `mat4 qt_Matrix;`
     - `float qt_Opacity;`
     - `float progress;` (`0.0 -> 1.0`)
     - `float seed;`
     - `vec2 origin1;`
     - `vec2 origin2;`
     - `vec4 accentColor;`
   - Sampler: `layout(binding = 1) uniform sampler2D source;`
   - Effect design (crisp, unmistakable, badass):
     - Digital cell grid `vec2 grid = vec2(96.0, 54.0);` (`cell = floor(qt_TexCoord0 * grid)`, `cellUv = (cell + 0.5) / grid`).
     - Organic threshold per cell combining aspect-corrected min distance to `origin1` and `origin2`, medium-cluster noise (`floor(cell * 0.25)`), and per-cell hash noise, mapped cleanly into `[0.0, 0.84]` so `progress == 0.0` is 100% transparent and `progress == 1.0` is 100% solid sharp new wallpaper.
     - 3 visual stages per cell:
       1. `progress < t`: `fragColor = vec4(0.0); return;` (old wallpaper remains visible underneath).
       2. `t <= progress < t + 0.15` (active decomposition front): quantized cell sample `texture(source, cellUv)` with subtle horizontal RGB split + glowing `accentColor` edge highlight & digital scanline/flicker pulse so the propagating wave front looks unmistakably like digital/ASCII decomposition!
       3. `progress >= t + 0.15`: sharp final pixel `texture(source, qt_TexCoord0) * qt_Opacity`.

2. **Compile `assets/shaders/wallpaper_dissolve.frag.qsb`**:
   - Run `/usr/lib/qt6/bin/qsb --glsl "100 es,120,150" --hlsl 50 --msl 12 -o assets/shaders/wallpaper_dissolve.frag.qsb assets/shaders/wallpaper_dissolve.frag`.
   - Commit BOTH the `.frag` source AND the compiled `.frag.qsb` binary so the repo stays self-contained with zero runtime shader-compilation dependencies.

3. **Edit `modules/background/Wallpaper.qml`**:
   - Remove `import QtQuick.Effects` and the entire `Canvas { id: dissolveMask }` block.
   - Keep the fixed `animate: current !== null` lifecycle from `9ce8bac0`.
   - On `CachingImage { id: img }`:
     - `opacity: 1` (shader itself controls alpha from 0 to 1 via `progress`!).
     - `layer.enabled: slide.masking` (`animate && revealProgress < 1`)
     - `layer.effect: ShaderEffect { property variant source; property real progress: slide.revealProgress; property real seed: slide.seed; property vector2d origin1: slide.origin1; property vector2d origin2: slide.origin2; property color accentColor: Colours.palette.m3primary; fragmentShader: Qt.resolvedUrl("../../assets/shaders/wallpaper_dissolve.frag.qsb") }`
       *(Verify exact URL resolution in Quickshell — `Qt.resolvedUrl("../../assets/shaders/wallpaper_dissolve.frag.qsb")` works relative to `modules/background/Wallpaper.qml` and returns a `file://` URL directly!)*
     - Generate random `seed`, `origin1`, `origin2` per `slide` on creation.
     - Animate `slide.revealProgress` from `0` to `1` over `1050 ms` (`Easing.InOutCubic`); keep cleanup `Timer` at `1100 ms`.

4. **Edit `modules/nexus/common/WallItem.qml`** (tiny 2-line cleanup from log warning):
   - Change `anchors.top: imgWrapper.top; anchors.right: imgWrapper.right` on `deleteBtn` to `anchors.top: parent.top; anchors.right: parent.right` (eliminates `Cannot anchor to an item that isn't a parent or sibling`).

## Verification & Commit
- Verify `/usr/lib/qt6/bin/qsb` succeeds with exit 0 and `assets/shaders/wallpaper_dissolve.frag.qsb` exists.
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `assets/shaders/wallpaper_dissolve.frag`, `assets/shaders/wallpaper_dissolve.frag.qsb`, `modules/background/Wallpaper.qml`, `modules/nexus/common/WallItem.qml`.
- Commit with: `feat(wallpaper): replace canvas mask with GPU qsb ShaderEffect block-decomposition wave`
- Do NOT edit `docs/` and do NOT run `git push`.
