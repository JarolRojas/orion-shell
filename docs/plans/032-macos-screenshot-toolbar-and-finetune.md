# Plan 032: macOS Floating Screenshot Toolbar, Live Freeze Toggle & Fine-Tuning Selection

## Goal
Upgrade `modules/areapicker/AreaPicker.qml` and `modules/areapicker/Picker.qml` with a macOS-inspired bottom floating toolbar (Region / Window / Fullscreen modes, live Freeze toggle, Edit / Capture / Cancel actions), live `WxH` dimensions badge, and post-drag fine-tuning (drag to move + 8 resize handles) before confirming capture via `tools/screenshot-finish.sh`.

## Scope (2 files)
1. `modules/areapicker/AreaPicker.qml`
2. `modules/areapicker/Picker.qml`

## Exact Changes

### 1. `modules/areapicker/AreaPicker.qml`
- Add `property string initialMode: "region"` on `LazyLoader { id: root }`.
- In existing IPC handlers (`open`, `openFreeze`, `openClip`, `openFreezeClip`) and `CustomShortcut`s, reset `root.initialMode = "region"`.
- Add IPC handlers `openWindow()` (`freeze = true; closing = false; clipboardOnly = false; initialMode = "window"; activeAsync = true;`) and `openFullscreen()` (`freeze = true; closing = false; clipboardOnly = false; initialMode = "fullscreen"; activeAsync = true;`).

### 2. `modules/areapicker/Picker.qml`
- Add imports `QtQuick.Layouts`, `Caelestia.Config`, `qs.components.controls`.
- Replace `sx/sy/ex/ey` with direct clamped geometry properties `rsx`, `rsy`, `sw`, `sh` plus:
  - `property string captureMode: loader.initialMode` (`"region"`, `"window"`, `"fullscreen"`)
  - `property bool hasSelection: false`
  - `property string dragMode: ""` (`""`, `"create"`, `"move"`, `"nw"`, `"n"`, `"ne"`, `"e"`, `"se"`, `"s"`, `"sw"`, `"w"`)
  - `property real startX`, `startY`, `origRsx`, `origRsy`, `origSw`, `origSh`
  - `property string pendingAction: "save-copy"`
  - `readonly property bool validSelection: sw >= 8 && sh >= 8`
- Add helpers:
  - `applyMode(newMode: string)`: sets `captureMode = newMode`, `dragMode = ""`; for `"fullscreen"` sets `onClient = false; hasSelection = true; rsx = 0; rsy = 0; sw = screen.width; sh = screen.height;`; for `"window"` sets `hasSelection = false; checkClientRects(mouseX, mouseY);`; for `"region"` sets `onClient = false; if (!hasSelection) { sw = 0; sh = 0; }`.
  - `hitTest(x: real, y: real): string`: tests 4 corners (`nw`, `ne`, `sw`, `se`), 4 edges (`n`, `s`, `w`, `e`) with 10px tolerance, inside (`move`), else `create`.
  - `updateCursor(x: real, y: real)`: sets `cursorShape` (`SizeFDiagCursor`, `SizeBDiagCursor`, `SizeVerCursor`, `SizeHorCursor`, `SizeAllCursor`, `PointingHandCursor` in window hover, `CrossCursor`).
  - `triggerCapture(actionMode: string)`: guards `closeAnim.running || !validSelection`; sets `pendingAction = actionMode`; if `loader.freeze` calls `save()`, else hides overlay/border/handles/sizeBadge/toolbar and activates `screencopy` (`screencopy.visible = false; screencopy.active = true;`) so `ScreencopyView.onHasContentChanged` invokes `save()`.
  - `save()`: calls `CUtils.saveItem(screencopy, tmpfile, Qt.rect(Math.ceil(rsx), Math.ceil(rsy), Math.floor(sw), Math.floor(sh)), path => { Quickshell.execDetached([Quickshell.shellPath("tools/screenshot-finish.sh"), path, root.pendingAction]); closeAnim.start(); })`.
- Interaction:
  - In `region` mode: dragging creates the box; releasing keeps it active (`hasSelection = true`) for moving or 8-handle resizing (clamped inside screen, min `16x16`). Double-click inside selection captures immediately.
  - In `window` mode: hovering highlights window under cursor; clicking locks it into `hasSelection = true` (adjustable or ready to confirm).
  - Keyboard: `Escape` cancels; `Return`/`Enter` captures (`loader.clipboardOnly ? "copy" : "save-copy"`); `E` triggers `"edit"`; `F` toggles `loader.freeze`.
- Visual UI:
  - 8 crisp circular resize handles (`8x8`, `Colours.palette.m3primary`, `border.color: Colours.palette.m3onPrimary`) visible when `hasSelection && captureMode !== "fullscreen" && !closeAnim.running`.
  - Live `WxH` dimensions pill (`sizeBadge`) above selection top-left (flips inside if `rsy < 36`), showing `${Math.round(sw)} × ${Math.round(sh)}`.
  - macOS-style floating bottom pill toolbar (`id: toolbar`, `z: 20`, `anchors.horizontalCenter: parent.horizontalCenter`, `anchors.bottom: parent.bottom`, `anchors.bottomMargin: 28`, `StyledRect` with `Colours.tPalette.m3surfaceContainer`, `radius: Tokens.rounding.full`, `1px` `m3outlineVariant` border, background `MouseArea` eating clicks) with `RowLayout`:
    - Mode buttons (`IconTextButton` or compact pill buttons): `crop_free` ("Region"), `web_asset` ("Window"), `fullscreen` ("Screen") highlighting active mode.
    - Divider (`1x20`, `m3outlineVariant`).
    - Freeze toggle (`ac_unit` "Freeze", highlighted when `loader.freeze`).
    - Divider (`1x20`, `m3outlineVariant`).
    - `edit` ("Edit", disabled `!validSelection`, calls `triggerCapture("edit")`), `photo_camera` ("Capture", primary filled pill, disabled `!validSelection`, calls `triggerCapture(loader.clipboardOnly ? "copy" : "save-copy")`), `close` icon button (`closeAnim.start()`).

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(screenshot): add macOS floating toolbar, freeze toggle, and fine-tuning selection`.
