# Plan 002: Improve Empty Notifications Text & Illustration Contrast

## Goal
Make the `"All up to date!"` empty-state label and illustration in the notifications sidebar cleanly readable when shell translucency is lowered.

## Files to Edit
1. `modules/sidebar/NotifDock.qml`
   - Change the empty-state illustration `Colouriser` `colorizationColor` (line 106) from `Colours.palette.m3outlineVariant` to `Colours.palette.m3onSurface` (with `opacity: 0.88` on the `Image` if desired, or full contrast).
   - Change the `"All up to date!"` `StyledText` `color` (line 114) from `Colours.palette.m3outlineVariant` to `Colours.palette.m3onSurface`.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `modules/sidebar/NotifDock.qml` (never `docs/`).
- Commit with `fix(sidebar): increase empty notifications contrast for translucent backgrounds`.
