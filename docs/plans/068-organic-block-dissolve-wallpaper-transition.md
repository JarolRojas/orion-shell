# Plan 068: Organic Digital Block-Propagation Dissolve Transition for Wallpapers

## Goal
Replace the simple horizontal gradient wipe in `modules/background/Wallpaper.qml` with a dramatic, organic digital block-decomposition wave that propagates outward from the center across the whole screen on every wallpaper change (Launcher, Nexus, Random, Upload, and ASCII toggle).

## File to Edit (1 file only)

1. `modules/background/Wallpaper.qml`
   - Inside `Component { id: imgComp; CachingImage { id: img ... } }`:
     - Replace `scale: root.completed ? 1.035 : 1.0` with `scale: 1.0` (keep crisp 1:1 pixel alignment so ASCII characters stay razor-sharp during decomposition).
     - Keep `property real revealProgress: root.completed ? 0 : 1` and `opacity: root.completed ? 0 : 1`.
     - Trigger `dissolveMask.requestPaint()` in `onRevealProgressChanged` whenever `revealProgress < 1`.
     - Replace `Item { id: wipeMask ... }` with a `Canvas` (`id: dissolveMask`):
       - `visible: false`, `smooth: false`
       - `width: 64`, `height: 36`
       - `layer.enabled: img.revealProgress < 1`, `layer.smooth: false`
       - `property var thresholds: []`
       - `Component.onCompleted`: precompute `64 * 36` thresholds with a fresh `const seed = Math.random() * 1000;`:
         for each `(x, y)`:
         - `const dx = (x / 64 - 0.5) * 1.45;`
         - `const dy = (y / 36 - 0.5);`
         - `const dist = Math.min(1, Math.hypot(dx, dy) / 0.88);`
         - `const s = Math.sin(x * 127.1 + y * 311.7 + seed) * 43758.5453;`
         - `const noise = s - Math.floor(s);`
         - `arr.push(dist * 0.58 + noise * 0.34);`
         set `thresholds = arr`.
       - `onPaint`:
         ```qml
         const ctx = getContext("2d");
         ctx.clearRect(0, 0, width, height);
         const p = img.revealProgress;
         if (p <= 0)
             return;
         if (p >= 1) {
             ctx.fillStyle = "#ffffff";
             ctx.fillRect(0, 0, width, height);
             return;
         }
         const arr = thresholds;
         if (!arr || arr.length !== 64 * 36)
             return;
         let idx = 0;
         for (let y = 0; y < 36; y++) {
             for (let x = 0; x < 64; x++) {
                 const t = arr[idx++];
                 if (p >= t + 0.08) {
                     ctx.fillStyle = "#ffffff";
                     ctx.fillRect(x, y, 1, 1);
                 } else if (p >= t) {
                     ctx.fillStyle = "rgba(255,255,255,0.45)";
                     ctx.fillRect(x, y, 1, 1);
                 }
             }
         }
         ```
     - Update `MultiEffect`: `maskEnabled: true`, `maskSource: dissolveMask`, `maskThresholdMin: 0.0`, `maskSpreadAtMin: 0.05`.
     - Update `ParallelAnimation { id: anim }`:
       - `NumberAnimation { target: img; property: "opacity"; from: 0; to: 1; duration: 90; easing.type: Easing.OutQuad }`
       - `NumberAnimation { target: img; property: "revealProgress"; from: 0; to: 1; duration: 920; easing.type: Easing.InOutCubic }`
     - Update cleanup `Timer` interval to `960` ms so the previous wallpaper remains underneath until the propagation finishes.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `modules/background/Wallpaper.qml`.
- Commit with: `feat(wallpaper): add organic digital block-propagation dissolve transition`
- Do NOT edit `docs/` and do NOT run `git push`.
