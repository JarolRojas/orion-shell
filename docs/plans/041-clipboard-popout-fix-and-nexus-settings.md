# Plan 041 — Fix Clipboard Popout Schema & Add Clipboard Settings in Nexus ServicesPage

## Goal
1. Fix three audit findings in `modules/bar/popouts/Clipboard.qml` (`isImage` field match, `imagePreview.visible: active`, and `!OrionConfig.clipboardEnabled`).
2. Add a full **Clipboard** configuration section in `modules/nexus/pages/ServicesPage.qml` so the user can customize history enabled, taskbar icon visibility, image capture, image previews, close-on-copy, history item limit (`10–500`), clear history, and reset defaults.

## Files to Edit
1. `modules/bar/popouts/Clipboard.qml`
2. `modules/nexus/pages/ServicesPage.qml`

## Exact Implementation

### 1. `modules/bar/popouts/Clipboard.qml`
- In `filteredItems` (around line 24): replace `if (filterMode !== "all" && item.type !== filterMode)` with:
  ```qml
  const isImg = Boolean(item.isImage);
  if (filterMode === "image" && !isImg)
      return false;
  if (filterMode === "text" && isImg)
      return false;
  ```
- In `delegate`:
  - On `Loader { id: imagePreview }`: set `active: Boolean(delegate.modelData.isImage) && OrionConfig.clipboardShowImagePreviews && Boolean(delegate.modelData.thumb)` and add `visible: active`.
  - On the fallback image icon `StyledRect`: set `visible: Boolean(delegate.modelData.isImage) && !imagePreview.active`.
  - On the Image title `StyledText` and meta `StyledText`: set `visible: Boolean(delegate.modelData.isImage)` (and `font: Tokens.font.label.small` on the meta text).
  - On the text preview `StyledText`: set `visible: !delegate.modelData.isImage` and `font: Tokens.font.body.small`.
- On the empty-state `StyledText` (line 278): replace `Clipboard.paused` with `!OrionConfig.clipboardEnabled`.
- Add `font: Tokens.font.label.small` on `countText` and `chipText`.

### 2. `modules/nexus/pages/ServicesPage.qml`
Right after the **Notifications** `NavRow` (around line 82, before `// Polling`), add a **Clipboard** section:
- `SectionHeader { text: Tr.tr("Clipboard") }`
- `ToggleRow { first: true; text: Tr.tr("Enable clipboard history"); subtext: Tr.tr("Automatically record copied text and images"); checked: OrionConfig.clipboardEnabled; onToggled: OrionConfig.setClipboardEnabled(checked) }`
- `ToggleRow { text: Tr.tr("Show icon in taskbar"); subtext: Tr.tr("Display quick clipboard button on the taskbar"); checked: OrionConfig.clipboardShowInBar; onToggled: OrionConfig.setClipboardShowInBar(checked) }`
- `ToggleRow { text: Tr.tr("Save images"); subtext: Tr.tr("Store copied images and screenshots in history"); checked: OrionConfig.clipboardSaveImages; onToggled: OrionConfig.setClipboardSaveImages(checked) }`
- `ToggleRow { text: Tr.tr("Show image previews"); subtext: Tr.tr("Render thumbnails for copied images"); checked: OrionConfig.clipboardShowImagePreviews; onToggled: OrionConfig.setClipboardShowImagePreviews(checked) }`
- `ToggleRow { text: Tr.tr("Close after copying"); subtext: Tr.tr("Automatically hide the clipboard popout when an item is selected"); checked: OrionConfig.clipboardCloseOnCopy; onToggled: OrionConfig.setClipboardCloseOnCopy(checked) }`
- `StepperRow { label: Tr.tr("History limit"); subtext: Tr.tr("Maximum number of items kept in clipboard history"); value: OrionConfig.clipboardMaxItems; from: 10; to: 500; stepSize: 10; onMoved: v => OrionConfig.setClipboardMaxItems(v) }`
- `RowButton { icon: "delete_sweep"; text: Tr.tr("Clear clipboard history"); subtext: Tr.tr("%1 items stored").arg(Clipboard.items.length); disabled: Clipboard.items.length === 0; onClicked: Clipboard.wipe() }`
- `RowButton { last: true; icon: "restart_alt"; text: Tr.tr("Reset clipboard settings"); subtext: Tr.tr("Restore default clipboard options"); onClicked: OrionConfig.resetClipboardSettings() }`

## Verification
- Run `./tools/check-gates.sh` (exit 0).
- Commit only `modules/bar/popouts/Clipboard.qml` and `modules/nexus/pages/ServicesPage.qml` with Conventional Commit:
  `feat(clipboard): fix popout item schema and add Nexus settings`
