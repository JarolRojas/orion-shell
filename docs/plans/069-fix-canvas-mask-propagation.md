# Plan 069: Fix Canvas Block-Propagation Mask Rendering in Wallpaper.qml

## Root Cause
In `modules/background/Wallpaper.qml`, `Canvas { id: dissolveMask }` had `visible: false` (Qt6 skips `Canvas.onPaint` when `visible: false`) and was nested as a child of `CachingImage` (circular `layer.enabled` dependency), causing the image to stay invisible until `revealProgress === 1` and then pop in abruptly with no visible animation.

## File to Edit (1 file only)

1. `modules/background/Wallpaper.qml`
   - Line 16: change `property CachingImage current` to `property Item current`.
   - Inside `Component { id: imgComp }`, make the root an `Item { id: slide; property string path; readonly property int status: img.status; property real revealProgress: root.completed ? 0 : 1; anchors.fill: parent }`:
     - `onRevealProgressChanged`: `if (revealProgress < 1) dissolveMask.requestPaint();`
     - Sibling 1: `Canvas { id: dissolveMask; visible: true; smooth: false; width: 64; height: 36; property var thresholds: []; ... }` (same precomputed radial + noise `thresholds` and two-stage `onPaint` logic, reading `slide.revealProgress`).
     - Sibling 2: `ShaderEffectSource { id: maskSrc; visible: false; sourceItem: dissolveMask; hideSource: true; live: true; smooth: false }`.
     - Sibling 3: `CachingImage { id: img; anchors.fill: parent; path: slide.path; opacity: root.completed ? 0 : 1; layer.enabled: slide.revealProgress < 1; layer.effect: MultiEffect { maskEnabled: true; maskSource: maskSrc; maskThresholdMin: 0.0; maskSpreadAtMin: 0.05 } }`.
     - Start `anim` when `img.status === Image.Ready` (in both `img.onStatusChanged` and `img.Component.onCompleted`, guarded by `property bool started: false` so it runs once): if `root.completed`, call `dissolveMask.requestPaint(); anim.start();`, else set `img.opacity = 1; slide.revealProgress = 1;`.
     - `ParallelAnimation { id: anim }`:
       - `NumberAnimation { target: img; property: "opacity"; from: 0; to: 1; duration: 80; easing.type: Easing.OutQuad }`
       - `NumberAnimation { target: slide; property: "revealProgress"; from: 0; to: 1; duration: 920; easing.type: Easing.InOutCubic }`
     - Cleanup `Timer`: `running: root.current !== slide && root.current?.status === Image.Ready; interval: 960; onTriggered: slide.destroy()`.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `modules/background/Wallpaper.qml`.
- Commit with: `fix(wallpaper): render dissolve canvas via ShaderEffectSource sibling so block animation plays`
- Do NOT edit `docs/` and do NOT run `git push`.
