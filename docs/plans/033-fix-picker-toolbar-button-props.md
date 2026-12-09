# Plan 033 — Fix ToolbarButton properties, fonts, i18n, and double-click in Picker.qml

## Goal
Fix missing `property string text` in `ToolbarButton`, replace raw `font.pixelSize` with `fontStyle` / `Tokens.font.*`, wrap toolbar labels in `Tr.tr(...)`, and allow double-click capture in both Region and Window modes.

## File to Edit
- `modules/areapicker/Picker.qml`

## Exact Changes
1. In `onDoubleClicked` (around line 281):
   Change `if (captureMode === "region" && hasSelection && ...)` to:
   `if (hasSelection && event.x >= rsx && event.x <= rsx + sw && event.y >= rsy && event.y <= rsy + sh)`
2. In `sizeBadge`'s `StyledText` (`id: sizeText`, around line 513):
   Add `font: Tokens.font.label.small`
3. In `toolbarRow` (around lines 552–590):
   Wrap the 6 toolbar labels in `Tr.tr(...)`:
   - `text: Tr.tr("Region")`
   - `text: Tr.tr("Window")`
   - `text: Tr.tr("Screen")`
   - `text: Tr.tr("Freeze")`
   - `text: Tr.tr("Edit")`
   - `text: Tr.tr("Capture")`
4. In `component ToolbarButton: StyledRect` (around lines 599–641):
   - Add `property string text` right after `property string icon`.
   - On the `MaterialIcon`: replace `font.pixelSize: 18` with `fontStyle: Tokens.font.icon.medium`.
   - On the `StyledText`: add `font: Tokens.font.label.medium`.

## Verification
- Run `./tools/check-gates.sh` and ensure exit 0.
- Commit only `modules/areapicker/Picker.qml` with Conventional Commit:
  `fix(picker): add missing text prop and token fonts in toolbar`
