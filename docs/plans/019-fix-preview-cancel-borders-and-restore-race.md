# Plan 019: Fix Stale Border Colour & Restore Race When Cancelling Wallpaper Preview

## Root Cause
1. In `services/Colours.qml`, `onShowPreviewChanged` calls `syncHyprBorders()` before QML re-evaluates the `palette` binding (`showPreview ? preview : current`), so cancelling preview with `Escape` reads the old `preview` colours and leaves Hyprland window borders stuck on the cancelled wallpaper.
2. In `services/Wallpapers.qml`, pressing `Escape` while `getPreviewColoursProc` is still mid-flight can launch `--restore` before the in-flight `--wallpaper` script finishes `apply_live_apps()`, overwriting terminal/GTK colours after cancel.

## Scope (2 files)
1. `services/Colours.qml`
2. `services/Wallpapers.qml`

## Exact Changes

### 1. `services/Colours.qml`
- In `syncHyprBorders()`: read directly from `const src = root.showPreview ? root.preview : root.current;` (instead of `palette`) so `active = hexRgb(src.m3primary)` and `inactive = hexRgb(src.m3outlineVariant)` are always exact the instant `showPreview` toggles.

### 2. `services/Wallpapers.qml`
- Add `property bool restoreAfterExit: false`.
- In `preview(path)` and `setWallpaper(path)`: reset `restoreAfterExit = false;`.
- In `stopPreview()`:
  - When `!previewColourLock`:
    - If `getPreviewColoursProc.running`: set `restoreAfterExit = true; previewSystemThemeDirty = false;` (defer restore until the in-flight process exits).
    - Else if `previewSystemThemeDirty`: set `previewSystemThemeDirty = false;` and run `Quickshell.execDetached(["python3", Quickshell.shellPath("tools/apply-preview-theme.py"), "--restore"]);`.
- In `getPreviewColoursProc.onExited`:
  - First check `if (root.restoreAfterExit)`: set `root.restoreAfterExit = false;`, run `Quickshell.execDetached(["python3", Quickshell.shellPath("tools/apply-preview-theme.py"), "--restore"]);`, and `return;`.

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `fix(launcher): restore borders and system theme cleanly on wallpaper preview cancel`.
