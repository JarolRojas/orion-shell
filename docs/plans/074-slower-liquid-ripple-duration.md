# Plan 074: Slow Down Liquid Holographic Wallpaper Transition Slightly

## Goal
Make the liquid holographic wallpaper ripple transition in `modules/background/Wallpaper.qml` slightly slower and more cinematic (`1750 ms` instead of `1150 ms`).

## File to Edit (1 file only)

1. `modules/background/Wallpaper.qml`
   - On `NumberAnimation { id: anim }`: change `duration: 1150` to `duration: 1750`.
   - On cleanup `Timer`: change `interval: 1220` to `interval: 1820`.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `modules/background/Wallpaper.qml`.
- Commit with: `style(wallpaper): slow liquid ripple transition to 1750ms`
- Do NOT edit `docs/` and do NOT run `git push`.
