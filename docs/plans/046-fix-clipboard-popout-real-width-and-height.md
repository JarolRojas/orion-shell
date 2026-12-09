# Plan 046 — Fix ClipboardPopout Real Width (Item Root) & Compact Height

## Goal
In `modules/bar/popouts/ClipboardPopout.qml`, `ColumnLayout` as the root element overwrote `implicitWidth` with its children's narrow natural width (~220px), making the popout look tall and narrow. Wrap the layout in an `Item` root (matching `AudioPopout.qml` and `ClockCalendar.qml`) so the real width is `460px` and the list height is compact (`max 300px`).

## File to Edit
- `modules/bar/popouts/ClipboardPopout.qml`

## Exact Changes
1. Change the root element from `ColumnLayout { id: root ... }` to `Item { id: root ... }`:
   - Keep all root properties (`popouts`, `query`, `filterMode`, `copiedId`, `filteredItems`), `copyItem()`, `Component.onCompleted`, `Connections`, `Timer`, and `component FilterChip` directly under `Item { id: root }`.
   - Set on `Item { id: root }`:
     - `implicitWidth: 460`
     - `implicitHeight: layout.implicitHeight`
2. Place the header `RowLayout`, `searchField`, filter chips `RowLayout`, and `listView` inside a child `ColumnLayout`:
   ```qml
   ColumnLayout {
       id: layout

       anchors.left: parent.left
       anchors.right: parent.right
       spacing: Tokens.spacing.small
       ...
   }
   ```
3. Inside `listView`:
   - Set `Layout.preferredHeight: root.filteredItems.length === 0 ? 110 : Math.min(300, Math.max(96, contentHeight))`.
   - Set image thumbnail dimensions (`imagePreview` `Loader`, `StyledClippingRect`, and fallback `StyledRect`) to `96` × `60`.
   - Set text preview `maximumLineCount: 2`.

## Verification
- Run `./tools/check-gates.sh` (exit 0).
- Commit only `modules/bar/popouts/ClipboardPopout.qml` with Conventional Commit:
  `fix(clipboard): use Item root so popout width applies and reduce height`
