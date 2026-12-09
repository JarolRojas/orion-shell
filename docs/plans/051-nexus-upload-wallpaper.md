# Plan 051 — Upload Custom Wallpapers from Nexus (REVERTED)

## Status
Implemented in `ad2649db` and removed again by `ac56b892` (revert). Kept here as history so the
approach is not re-invented blindly. Do not re-apply without a new plan.

## Goal
Let the user pick an image from any folder inside Nexus (Wallpaper & style → Wallpapers) and have it
copied into the wallpapers library, so it persists and shows up in the "Local wallpapers" grid.

## Files Touched (at implementation time)
- `services/Wallpapers.qml`: new `importWallpaper(path)`.
- `modules/nexus/pages/wallandstyle/WallpaperSelect.qml`: new "Upload" `IconTextButton` with its own `FileDialog`.

## Implementation Summary
1. `importWallpaper(path)` runs a single `Process` (`sh -c`, positional args, no string interpolation of
   the path). It creates `Paths.wallsdir` if missing, copies the file with `cp --`, and if a file with the
   same name already exists it prefixes the copy with `$(date +%s)-` so nothing is overwritten.
2. The `Process` prints the destination path on stdout; `StdioCollector.onStreamFinished` calls
   `setWallpaper(dest)`, which applies the copy through `caelestia wallpaper -f`.
3. The "Browse" button (existing) is unchanged: it applies the file in place without copying.

## Known Facts
- `Wallpapers.list` is a recursive `FileSystemModel` over `Paths.wallsdir` filtered to images, so a copied
  file appears automatically.
- Qt `FileDialog` opens in `~/Downloads` by default. On systems where the folder is `~/Descargas`, the user
  must navigate manually.

## Why It Was Reverted
Removed on user request together with the video support, to keep the wallpaper code at its previous state.
