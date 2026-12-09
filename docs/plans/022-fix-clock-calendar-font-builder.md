# Plan 022: Fix Duplicate `font` Assignment in `ClockCalendar.qml`

## Root Cause
In `modules/bar/popouts/ClockCalendar.qml` lines 98–99, assigning both `font: Tokens.font.label.medium` and `font.capitalization: Font.Capitalize` triggers QML runtime load error `Property has already been assigned a value`.

## Scope (1 file)
1. `modules/bar/popouts/ClockCalendar.qml`

## Exact Changes
- Replace lines:
  ```qml
  font: Tokens.font.label.medium
  font.capitalization: Font.Capitalize
  ```
  with:
  ```qml
  font: Tokens.font.label.builders.medium.capitalisation(Font.Capitalize).build()
  ```

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `fix(bar): use font builder capitalization in ClockCalendar`.
