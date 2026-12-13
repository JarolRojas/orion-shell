# Plan 063: Upload Custom Wallpapers from Nexus

## Goal
Allow users to upload/import any image from Nexus (Wallpaper & style -> Wallpapers) into `Paths.wallsdir` so it is copied into the local wallpapers library, appears in the "Local wallpapers" grid, and is applied immediately.

## Files to Edit (2 files only)

1. `services/Wallpapers.qml`
   - Add `function importWallpaper(path: string): void`:
     - If `!path`, return.
     - Set `importProc.command = ["sh", "-c", "mkdir -p -- \"$2\"; base=$(basename -- \"$1\"); dest=\"$2/$base\"; if [ \"$1\" != \"$dest\" ]; then if [ -e \"$dest\" ]; then dest=\"$2/$(date +%s)-$base\"; fi; cp -- \"$1\" \"$dest\" || exit 1; fi; printf '%s\\n' \"$dest\"", "_", path, Paths.wallsdir]` and `importProc.running = true`.
   - Add `Process { id: importProc }` with `stdout: StdioCollector`:
     - On `onStreamFinished`: `const dest = text.trim(); if (dest) root.setWallpaper(dest);`.

2. `modules/nexus/pages/wallandstyle/WallpaperSelect.qml`
   - Inside `ButtonRow`, right after the `Browse` `IconTextButton` and before `Random`, add an `Upload` `IconTextButton`:
     - `icon: "upload"`
     - `text: Tr.tr("Upload")`
     - `font: Tokens.font.body.large`
     - `isRound: true`
     - `shapeMorph: true`
     - `horizontalPadding: Tokens.padding.extraLarge`
     - `verticalPadding: Tokens.padding.medium`
     - `type: IconTextButton.Tonal`
     - `onClicked: uploadDialog.open()`
     - Child `FileDialog { id: uploadDialog; title: Tr.tr("Upload a wallpaper"); filterLabel: Tr.tr("Image files"); filters: Images.validImageExtensions; onAccepted: path => { Wallpapers.importWallpaper(path); root.nState.closeSubPage(); } }`

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `services/Wallpapers.qml` and `modules/nexus/pages/wallandstyle/WallpaperSelect.qml`.
- Commit with: `feat(nexus): add upload wallpaper button to import images into library`
- Do NOT edit `docs/` and do NOT run `git push`.
