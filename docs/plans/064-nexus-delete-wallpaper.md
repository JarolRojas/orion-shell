# Plan 064: Delete Local Wallpapers from Nexus

## Goal
Allow deleting local wallpapers directly from Nexus (`WallpaperSelect.qml` and `WallpaperCategory.qml`) with a safe 2-click inline confirmation on each wallpaper tile, restricted strictly to files inside `Paths.wallsdir`, and falling back cleanly if the active wallpaper is deleted.

## Files to Edit (4 files)

1. `services/Wallpapers.qml`
   - Add `function deleteWallpaper(path: string): void`:
     - If `!path`, return.
     - Run `Quickshell.execDetached(["sh", "-c", "base=$(realpath -- \"$2\") && real=$(realpath -- \"$1\") && case \"$real\" in \"$base\"/*) rm -f -- \"$real\" ;; esac", "_", path, Paths.wallsdir])`.
     - If `path === root.actualCurrent`: pick the first entry `w` in `root.list` with `w.path !== path`, or `root.fallback` if none, and call `root.setWallpaper(nextPath)`.

2. `modules/nexus/common/WallItem.qml`
   - Add `property bool deletable: false`, `property bool confirmingDelete: false`, and `signal deleteRequested()`.
   - Give the existing `StateLayer` `id: itemStateLayer`.
   - Add a `Timer { id: confirmResetTimer; interval: 3000; onTriggered: root.confirmingDelete = false }`.
   - When `!itemStateLayer.containsMouse && !deleteBtn.hovered`, reset `confirmingDelete = false` (via `onContainsMouseChanged` / `onHoveredChanged` or a small binding).
   - Add a small circular `IconButton` (`id: deleteBtn`, `z: 2`) anchored to `imgWrapper` top-right (`anchors.top: imgWrapper.top; anchors.right: imgWrapper.right; anchors.margins: Tokens.padding.small`):
     - `implicitWidth: 32; implicitHeight: 32; radius: Tokens.rounding.full`
     - `icon: root.confirmingDelete ? "delete_forever" : "delete"`
     - `inactiveColour: root.confirmingDelete ? Colours.palette.m3error : Qt.alpha(Colours.palette.m3surface, 0.82)`
     - `inactiveOnColour: root.confirmingDelete ? Colours.palette.m3onError : Colours.palette.m3onSurface`
     - `opacity: root.deletable && (itemStateLayer.containsMouse || deleteBtn.hovered || root.confirmingDelete) ? 1 : 0`
     - `visible: opacity > 0`
     - `Behavior on opacity { Anim { type: Anim.DefaultEffects } }`
     - `onClicked`:
       ```qml
       if (root.confirmingDelete) {
           confirmResetTimer.stop();
           root.confirmingDelete = false;
           root.deleteRequested();
       } else {
           root.confirmingDelete = true;
           confirmResetTimer.restart();
       }
       ```

3. `modules/nexus/pages/wallandstyle/WallpaperSelect.qml`
   - On the `WallItem` inside `localWalls` `Repeater`:
     - Add `deletable: Boolean(modelData && modelData.parentDir === Paths.wallsdir)`
     - Add `onDeleteRequested: if (modelData) Wallpapers.deleteWallpaper(modelData.path)`

4. `modules/nexus/pages/wallandstyle/WallpaperCategory.qml`
   - On the `WallItem` inside the `Repeater`:
     - Add `deletable: Boolean(modelData)`
     - Add `onDeleteRequested: if (modelData) Wallpapers.deleteWallpaper(modelData.path)`

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `services/Wallpapers.qml`, `modules/nexus/common/WallItem.qml`, `modules/nexus/pages/wallandstyle/WallpaperSelect.qml`, `modules/nexus/pages/wallandstyle/WallpaperCategory.qml`.
- Commit with: `feat(nexus): allow deleting local wallpapers with two-click confirmation`
- Do NOT edit `docs/` and do NOT run `git push`.
