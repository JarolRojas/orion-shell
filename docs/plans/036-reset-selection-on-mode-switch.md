# Plan 036 — Reset Selection When Switching to Region Mode in Picker.qml

## Goal
When switching capture mode to `region` (e.g., from `fullscreen` or `window`), always clear any existing selection so the user immediately gets a clean canvas ready to drag a new region.

## File to Edit
- `modules/areapicker/Picker.qml`

## Exact Change
In `function applyMode(newMode: string): void` (around lines 65–86):
1. Replace the `else` (`region`) branch:
   ```qml
   } else {
       onClient = false;
       hasSelection = false;
       rsx = 0;
       rsy = 0;
       sw = 0;
       sh = 0;
   }
   ```
2. Call `updateCursor(mouseX, mouseY);` at the end of `applyMode()` so the cursor immediately resets to `Qt.CrossCursor`.

## Verification
- Run `./tools/check-gates.sh` and ensure exit 0.
- Commit only `modules/areapicker/Picker.qml` with Conventional Commit:
  `fix(picker): reset selection when switching to region mode`
