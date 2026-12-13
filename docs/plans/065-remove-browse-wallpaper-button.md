# Plan 065: Remove Redundant Browse Button from Nexus WallpaperSelect

## Goal
Remove the `Browse` button from `modules/nexus/pages/wallandstyle/WallpaperSelect.qml` so only `Upload` (primary Filled) and `Random` (Tonal) remain.

## File to Edit (1 file only)

1. `modules/nexus/pages/wallandstyle/WallpaperSelect.qml`
   - Inside `ButtonRow`, remove the entire `Browse` `IconTextButton` (including its `browseDialog`).
   - On the `Upload` `IconTextButton`, remove `type: IconTextButton.Tonal` so it uses the primary Filled style (matching what `Browse` previously had), keeping `Random` as `IconTextButton.Tonal`.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `modules/nexus/pages/wallandstyle/WallpaperSelect.qml`.
- Commit with: `refactor(nexus): remove browse wallpaper button and make upload primary`
- Do NOT edit `docs/` and do NOT run `git push`.
