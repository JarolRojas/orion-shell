# Plan 040 — Clipboard Popout UI, Taskbar Icon & Super+Shift+V Focus Wiring

## Goal
Build the Clipboard History popout (`modules/bar/popouts/Clipboard.qml`), add the Clipboard icon to the taskbar (`modules/bar/Bar.qml`), and wire hover + `Super + Shift + V` IPC toggle with keyboard search focus.

## Files to Create / Edit
1. Create `modules/bar/popouts/Clipboard.qml`
2. Edit `modules/bar/popouts/PopoutState.qml`
3. Edit `modules/bar/popouts/Content.qml`
4. Edit `modules/bar/popouts/Wrapper.qml`
5. Edit `modules/bar/Bar.qml`
6. Edit `modules/drawers/Interactions.qml`

## Exact Implementation

### 1. `modules/bar/popouts/PopoutState.qml`
- Add `property bool shortcutOpen: false`.

### 2. `modules/bar/popouts/Clipboard.qml`
- `pragma ComponentBehavior: Bound`
- Imports: `QtQuick`, `QtQuick.Controls`, `QtQuick.Layouts`, `Caelestia.Config`, `Caelestia.I18n`, `qs.components`, `qs.components.containers`, `qs.components.controls`, `qs.services`.
- Root `ColumnLayout { id: root; required property PopoutState popouts; implicitWidth: 340; spacing: Tokens.spacing.small }`.
- Properties: `property string query: ""`, `property string filterMode: "all"`, `property string copiedId: ""`, and `readonly property var filteredItems` filtering `Clipboard.revision >= 0 ? Clipboard.items : []` by `filterMode` (`"all"`, `"text"`, `"image"`) and case-insensitive `query` against `preview`/`meta`.
- `Component.onCompleted`: call `Clipboard.refresh()`; if `popouts.shortcutOpen`, `Qt.callLater(() => searchField.forceActiveFocus())`.
- `Connections { target: root.popouts; function onShortcutOpenChanged(): void { if (root.popouts.shortcutOpen && root.popouts.currentName === "clipboard") Qt.callLater(() => searchField.forceActiveFocus()); } }`.
- Header `RowLayout`: `MaterialIcon { text: "content_paste"; color: Colours.palette.m3primary; fontStyle: Tokens.font.icon.medium; fill: 1 }`, `StyledText { text: Tr.tr("Clipboard"); font: Tokens.font.title.small; Layout.fillWidth: true }`, count badge (`StyledRect` with `m3secondaryContainer` + `String(Clipboard.items.length)`), and clear-all `IconButton` (`icon: "delete_sweep"`, `type: IconButton.Text`, `disabled: Clipboard.items.length === 0`, `onClicked: Clipboard.wipe()`).
- Search `StyledTextField { id: searchField; Layout.fillWidth: true; leadingIcon: "search"; placeholderText: Tr.tr("Search clipboard..."); verticalPadding: Tokens.padding.small; horizontalPadding: Tokens.padding.medium; radius: Tokens.rounding.full; onTextChanged: root.query = text }` with `Keys.onEscapePressed` closing `popouts` and `Keys.onReturnPressed` copying `filteredItems[0]` if present.
- Filter pills row (`All`, `Text`, `Images`): selected chip uses `m3primary`/`m3onPrimary`, unselected uses `tPalette.m3surfaceContainerHigh`/`m3onSurfaceVariant`.
- `ListView { id: listView; Layout.fillWidth: true; Layout.preferredHeight: root.filteredItems.length === 0 ? 110 : Math.min(340, Math.max(64, contentHeight)); clip: true; boundsBehavior: Flickable.StopAtBounds; spacing: Tokens.spacing.extraSmall; model: root.filteredItems; ScrollBar.vertical: StyledScrollBar {} }`:
  - Delegate (`StyledRect`, `width: listView.width`, `radius: Tokens.rounding.medium`): click copies via `Clipboard.copyItem(modelData.id)`, sets `root.copiedId = modelData.id`, restarts `copiedTimer` (1200ms), and if `OrionConfig.clipboardCloseOnCopy` closes `popouts` (`hasCurrent = false; shortcutOpen = false`).
  - Image row: if `OrionConfig.clipboardShowImagePreviews && modelData.thumb`, show 64x42 rounded `StyledClippingRect` + `Image { source: "file://" + modelData.thumb; fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false }`, else `image` icon badge; plus `Tr.tr("Image")` + `modelData.meta` subtitle.
  - Text row: 2-line `StyledText` (`wrapMode: Text.WrapAnywhere`, `elide: Text.ElideRight`).
  - Trailing check icon when `root.copiedId === modelData.id` + delete `IconButton` (`icon: "close"`, `type: IconButton.Text`, `onClicked: Clipboard.deleteItem(modelData.id)`).
- Empty state centered inside `listView` when `root.filteredItems.length === 0` (`content_paste_off` icon + paused / no match / empty text).

### 3. `modules/bar/popouts/Content.qml`
- Add `Popout { name: "clipboard"; sourceComponent: Clipboard { popouts: root.popouts } }`.

### 4. `modules/bar/popouts/Wrapper.qml`
- Add `property alias shortcutOpen: popoutState.shortcutOpen`.
- In `close()`: also set `popoutState.shortcutOpen = false;`.
- In `Keys.onPressed`: allow `currentName === "clipboard"` (alongside `"wirelesspassword"`) to receive keys (`event.accepted = false`).
- Update `HyprlandFocusGrab.active`: `root.isDetached || (root.hasCurrent && root.currentName === "clipboard" && popoutState.shortcutOpen)`.
- Update `WlrLayershell.keyboardFocus` `Binding.when`: `root.isDetached || (root.hasCurrent && (root.currentName === "wirelesspassword" || root.currentName === "clipboard"))`.
- Add `Connections { target: Clipboard }` for `onToggleRequested` and `onOpenRequested` when `!Hypr.focusedMonitor || Hypr.focusedMonitor.name === root.screen.name`: toggle/open `"clipboard"` at `currentCenter = root.screen.height * 0.5`, setting `popoutState.shortcutOpen = true` and `root.hasCurrent = true`.

### 5. `modules/bar/Bar.qml`
- In `DelegateChoice { roleValue: "statusIcons" }`: wrap `StatusIcons` in `ColumnLayout { property alias clipboardBtn: clipboardBtn; property alias statusIcons: statusIcons; spacing: clipboardBtn.visible ? Tokens.spacing.medium : 0 }` with a top pill `StyledRect { id: clipboardBtn; Layout.alignment: Qt.AlignHCenter; visible: OrionConfig.clipboardEnabled && OrionConfig.clipboardShowInBar; implicitWidth: Tokens.sizes.bar.innerWidth; implicitHeight: visible ? Tokens.sizes.bar.innerWidth : 0; radius: Tokens.rounding.full; color: Colours.tPalette.m3surfaceContainer }` holding `MaterialIcon { anchors.centerIn: parent; text: "content_paste"; color: Colours.palette.m3secondary; fontStyle: Tokens.font.icon.medium; fill: 1 }`, followed by `StatusIcons { id: statusIcons; Layout.alignment: Qt.AlignHCenter; objectName: "taskbarStatusIcons" }`.
- In `checkPopout(y)` for `id === "statusIcons"`: if `clipboardBtn.visible` and cursor `y` falls inside `clipboardBtn`, open `popouts.currentName = "clipboard"`, `popouts.shortcutOpen = false`, `popouts.currentCenter = Qt.binding(() => clipBtn.mapToItem(root, 0, clipBtn.implicitHeight / 2).y)`, `popouts.hasCurrent = true`; else fall through to `statusItem.items` hit-test. Also clear `popouts.shortcutOpen = false` when switching popouts via hover.

### 6. `modules/drawers/Interactions.qml`
- In `onContainsMouseChanged`: do not set `popouts.hasCurrent = false` when `popouts.currentName === "clipboard" && popouts.shortcutOpen`.

## Verification
- Run `./tools/check-gates.sh` (exit 0).
- Commit only these 6 files with Conventional Commit:
  `feat(clipboard): add taskbar icon, popout UI, and shortcut focus wiring`
