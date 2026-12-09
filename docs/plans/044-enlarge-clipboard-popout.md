# Plan 044 — Enlarge ClipboardPopout Dimensions & Thumbnails

## Goal
Give `ClipboardPopout.qml` a more comfortable size so text snippets and image thumbnails are easier to read and scan.

## File to Edit
- `modules/bar/popouts/ClipboardPopout.qml`

## Exact Changes
1. Line 54: change `implicitWidth: 340` -> `implicitWidth: 420`.
2. Line 160 (`listView`): change `Layout.preferredHeight: root.filteredItems.length === 0 ? 110 : Math.min(340, Math.max(64, contentHeight))` -> `Layout.preferredHeight: root.filteredItems.length === 0 ? 140 : Math.min(460, Math.max(120, contentHeight))`.
3. Lines 195–199 and 214–215 (image thumbnail `Loader`, `StyledClippingRect`, and fallback `StyledRect`): change `64` -> `84` and `42` -> `56`.
4. Line 253 (text preview `StyledText`): change `maximumLineCount: 2` -> `maximumLineCount: 3`.

## Verification
- Run `./tools/check-gates.sh` (exit 0).
- Commit only `modules/bar/popouts/ClipboardPopout.qml` with Conventional Commit:
  `style(clipboard): enlarge popout dimensions and thumbnail previews`
