# Plan 034 — Add Quick Screenshot Card to Utilities Drawer (Super + U)

## Goal
Add a macOS/Orion-style `Screenshot` quick-action card inside the Utilities drawer (`Super + U`) so the user can launch Region (frozen), Window, Fullscreen, or Live Region captures cleanly after the drawer closes.

## Files to Create / Edit
1. Create `modules/utilities/cards/Screenshot.qml`
2. Edit `modules/utilities/Content.qml`

## Exact Implementation

### 1. `modules/utilities/cards/Screenshot.qml`
Model closely after `modules/utilities/cards/Record.qml` header layout:
- Imports: `QtQuick`, `QtQuick.Layouts`, `Quickshell`, `Caelestia.Config`, `Caelestia.I18n`, `qs.components`, `qs.components.controls`, `qs.services`.
- Root `StyledRect { id: root }`:
  - `required property ScreenState screenState`
  - `readonly property real nonAnimHeight: layout.implicitHeight + layout.anchors.margins * 2`
  - `implicitHeight: nonAnimHeight`
  - `radius: Tokens.rounding.large`
  - `color: Colours.tPalette.m3surfaceContainer`
- Helper function:
  ```qml
  function launch(cmd: string): void {
      root.screenState.utilities = false;
      root.screenState.sidebar = false;
      Quickshell.execDetached(["sh", "-c", "sleep 0.28 && exec caelestia shell picker \"$1\"", "_", cmd]);
  }
  ```
- Inside `RowLayout { id: layout; anchors.fill: parent; anchors.margins: Tokens.padding.large; spacing: Tokens.spacing.medium }`:
  - Circular icon badge matching `Record.qml`: `StyledRect` (`radius: Tokens.rounding.full`, `color: Colours.palette.m3secondaryContainer`, `implicitWidth: implicitHeight`, `implicitHeight` = even `icon.implicitHeight + Tokens.padding.small * 2`) with `MaterialIcon { id: icon; anchors.centerIn: parent; text: "photo_camera"; color: Colours.palette.m3onSecondaryContainer; fontStyle: Tokens.font.icon.large }`.
  - `ColumnLayout { Layout.fillWidth: true; spacing: 0 }`:
    - `StyledText` title: `Tr.tr("Screenshot")`, `font: Tokens.font.body.medium`, `elide: Text.ElideRight`
    - `StyledText` subtitle: `Tr.tr("Region, window or screen")`, `color: Colours.palette.m3onSurfaceVariant`, `font: Tokens.font.body.small`, `elide: Text.ElideRight`
  - `SplitButton`:
    - `active: menuItems[0]`
    - `menuItems`:
      1. `MenuItem { icon: "crop_free"; text: Tr.tr("Capture region"); activeText: Tr.trCtx("Region", "screenshot mode"); onClicked: root.launch("openFreeze") }`
      2. `MenuItem { icon: "web_asset"; text: Tr.tr("Capture window"); activeText: Tr.trCtx("Window", "screenshot mode"); onClicked: root.launch("openWindow") }`
      3. `MenuItem { icon: "fullscreen"; text: Tr.tr("Capture fullscreen"); activeText: Tr.trCtx("Screen", "screenshot mode"); onClicked: root.launch("openFullscreen") }`
      4. `MenuItem { icon: "motion_photos_on"; text: Tr.tr("Capture live region"); activeText: Tr.trCtx("Live", "screenshot mode"); onClicked: root.launch("open") }`

### 2. `modules/utilities/Content.qml`
- Update `enabledCards` to include `+ (screenshot.active ? 1 : 0)`.
- Update `nonAnimHeight` to include `+ ((screenshot.item as Screenshot)?.nonAnimHeight ?? 0)`.
- Add `Loader { id: screenshot }` inside `ColumnLayout { id: layout }` right before `record`, with `Layout.fillWidth: true`, `active: true`, `visible: active`, `z: 2` (above `record`'s `z: 1` so its `SplitButton` dropdown never renders behind `Record`), and `sourceComponent: Screenshot { objectName: "utilitiesScreenshot"; screenState: root.screenState }`.

## Verification
- Run `./tools/check-gates.sh` and ensure exit 0.
- Commit only `modules/utilities/cards/Screenshot.qml` and `modules/utilities/Content.qml` with Conventional Commit:
  `feat(utilities): add quick screenshot card`
