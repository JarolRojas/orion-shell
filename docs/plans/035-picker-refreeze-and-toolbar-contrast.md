# Plan 035 — Clean Re-Freeze Toggle and High-Contrast Toolbar Selection in Picker.qml

## Goal
1. Ensure toggling Freeze OFF -> ON hides the overlay/toolbar for 60ms before `ScreencopyView` captures, so toggling Freeze never snapshots the dimmed overlay or toolbar.
2. Make selected (`checked`) toolbar options (`Region`, `Window`, `Screen`, `Freeze`) and the primary `Capture` CTA clearly distinguishable with high-contrast Material 3 tokens and hover feedback.

## File to Edit
- `modules/areapicker/Picker.qml`

## Exact Changes
1. Add two properties on `root`:
   - `property bool hidingForCapture: false`
   - `property bool refreezing: false`
2. Add a `Timer` inside `root`:
   ```qml
   Timer {
       id: refreezeTimer
       interval: 60
       onTriggered: {
           screencopy.visible = true;
           root.loader.freeze = true;
       }
   }
   ```
3. Add `function toggleFreeze(): void`:
   - If `loader.freeze`: `refreezeTimer.stop(); refreezing = false; hidingForCapture = false; loader.freeze = false;`
   - Else: `refreezing = true; hidingForCapture = true; refreezeTimer.restart();`
4. Wire `toggleFreeze()` in both `Keys.onPressed` (`Qt.Key_F`) and the `Freeze` `ToolbarButton.onClicked`.
5. Update `triggerCapture(actionMode)` when `!loader.freeze` to set `hidingForCapture = true; screencopy.visible = false; screencopy.active = true;` (instead of mutating individual `.visible` properties directly).
6. Update `ScreencopyView.onHasContentChanged`:
   ```qml
   onHasContentChanged: {
       if (!hasContent)
           return;
       if (root.refreezing) {
           root.refreezing = false;
           root.hidingForCapture = false;
       } else if (!root.loader.freeze) {
           root.hidingForCapture = false;
           root.save();
       }
   }
   ```
7. Prefix `visible:` on `overlay`, `border`, `handles`, `sizeBadge`, and `toolbar` with `!root.hidingForCapture` (e.g. `overlay`: `visible: !root.hidingForCapture`, others `&& !root.hidingForCapture`).
8. Improve toolbar & selected-option contrast:
   - On `sizeBadge` and `toolbar`: set `color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.92)` and `border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.7)`.
   - On `component ToolbarButton: StyledRect`:
     - Add `id: btnArea` to its `MouseArea`.
     - Add `readonly property color fgColor: primary ? Colours.palette.m3onTertiary : checked ? Colours.palette.m3onPrimary : Colours.palette.m3onSurfaceVariant`.
     - Set `color: primary ? Colours.palette.m3tertiary : checked ? Colours.palette.m3primary : (btnArea.containsMouse && enabled) ? Qt.alpha(Colours.palette.m3onSurface, 0.12) : "transparent"`.
     - Use `color: button.fgColor` on both its `MaterialIcon` and `StyledText`.
     - Add `Behavior on color { CAnim {} }`.

## Verification
- Run `./tools/check-gates.sh` and ensure exit 0.
- Commit only `modules/areapicker/Picker.qml` with Conventional Commit:
  `fix(picker): prevent overlay capture on refreeze and boost toolbar contrast`
