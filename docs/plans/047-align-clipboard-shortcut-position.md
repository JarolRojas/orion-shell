# Plan 047 — Align Shortcut-Opened Clipboard Popout With Taskbar Button Position

## Goal
Make `Super + Shift + V` (`caelestia shell clipboard toggle`) open the Clipboard popout at the exact same bottom-right position next to the taskbar as hovering the taskbar Clipboard icon, instead of vertically centered at `screen.height * 0.5`.

## Files to Edit
1. `modules/bar/popouts/Wrapper.qml`
2. `modules/bar/Bar.qml`

## Exact Changes

### 1. `modules/bar/popouts/Wrapper.qml`
- Add `property real clipboardCenter: -1` next to `property real currentCenter`.
- In `Connections { target: Clipboard }` (`onToggleRequested` and `onOpenRequested`):
  Replace `root.currentCenter = root.screen.height * 0.5;` with:
  `root.currentCenter = root.clipboardCenter > 0 ? root.clipboardCenter : root.screen.height;`

### 2. `modules/bar/Bar.qml`
- Inside `DelegateChoice { roleValue: "statusIcons" }` -> `ColumnLayout` (give the `ColumnLayout` `id: statusCol` if not named):
  Add a `Binding` (or update on geometry changes) so `root.popouts.clipboardCenter` always tracks the live center Y of `clipboardBtn` when visible:
  ```qml
  Binding {
      when: clipboardBtn.visible
      target: root.popouts
      property: "clipboardCenter"
      value: {
          // Reference layout geometry so QML re-evaluates when bar layout updates
          void statusCol.y;
          void clipboardBtn.y;
          void root.height;
          return clipboardBtn.mapToItem(root, 0, clipboardBtn.implicitHeight / 2).y;
      }
  }
  ```
  And when `!clipboardBtn.visible`, `root.popouts.clipboardCenter` stays `-1` (falling back to `root.screen.height`, which `ClipWrapper` clamps cleanly to the bottom edge next to the taskbar).

## Verification
- Run `./tools/check-gates.sh` (exit 0).
- Commit only `modules/bar/popouts/Wrapper.qml` and `modules/bar/Bar.qml` with Conventional Commit:
  `fix(clipboard): align shortcut popout position with taskbar button`
