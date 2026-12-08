# Plan 016: Launcher Wallpaper Left/Right Navigation & Reliable Live Theme Preview

## Goal
In the launcher `>wallpaper` picker:
1. Support **Up / Left** (previous) and **Down / Right** (next) arrow navigation without affecting Left/Right cursor editing in regular search mode.
2. Ensure the shell's color theme updates reliably in real time on every wallpaper change (even during rapid arrow taps or when a previous `caelestia wallpaper -p` process is still running), and never leaks preview colours after closing.

## Scope (2 files)
1. `modules/launcher/Content.qml`
2. `services/Wallpapers.qml`

## Exact Changes

### 1. `modules/launcher/Content.qml`
- Right below `Keys.onUpPressed` and `Keys.onDownPressed` inside `SearchBar` (around lines 84–86), add:
  - `Keys.onLeftPressed: event => { if (list.showWallpapers) { list.currentList?.decrementCurrentIndex(); event.accepted = true; } else { event.accepted = false; } }`
  - `Keys.onRightPressed: event => { if (list.showWallpapers) { list.currentList?.incrementCurrentIndex(); event.accepted = true; } else { event.accepted = false; } }`

### 2. `services/Wallpapers.qml`
- Add `property string previewColourPath` and `property bool previewColourQueued`.
- Update `preview(path: string)`:
  - If `!path` return.
  - Set `previewPath = path; showPreview = true; previewDebounce.restart();` (do NOT gate on `Colours.scheme === "dynamic"` so browsing wallpapers always previews their theme live).
- Update `stopPreview()`:
  - Call `previewDebounce.stop(); previewColourQueued = false; showPreview = false;`.
  - Keep `if (previewColourLock) pendingPreviewClear = true; else Colours.showPreview = false;`.
- Update `onPreviewColourLockChanged`:
  - When `!previewColourLock && pendingPreviewClear`, reset `pendingPreviewClear = false;` before `Colours.showPreview = false;`.
- Add `Timer { id: previewDebounce; interval: 60; onTriggered: { if (!root.showPreview || !root.previewPath) return; if (getPreviewColoursProc.running) { root.previewColourQueued = true; return; } root.previewColourPath = root.previewPath; getPreviewColoursProc.running = true; } }`.
- Update `getPreviewColoursProc`:
  - `command: ["caelestia", "wallpaper", "-p", root.previewColourPath, ...root.smartArg]`
  - In `stdout.onStreamFinished`: guard `if (!root.showPreview || !text.trim()) return;` and wrap `Colours.load(text, true); Colours.showPreview = true;` in `try { ... } catch (_) {}`.
  - Add `onExited`: if `root.previewColourQueued`, set `root.previewColourQueued = false;`, and if `root.showPreview && root.previewPath && root.previewPath !== root.previewColourPath`, set `root.previewColourPath = root.previewPath; getPreviewColoursProc.running = true;`.

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(launcher): support left/right wallpaper navigation and live theme preview`.
