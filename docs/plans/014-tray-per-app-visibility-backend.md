# Plan 014: Per-App System Tray Visibility Filter Backend

## Goal
Allow users to explicitly show or hide individual system tray applications (including `Status.Passive` apps like `spotify-client`) with persisted per-app lists in `services/OrionConfig.qml`, wired into both `modules/bar/components/Tray.qml` and `modules/bar/popouts/Content.qml`.

## Scope (3 files)
1. `services/OrionConfig.qml`
2. `modules/bar/components/Tray.qml`
3. `modules/bar/popouts/Content.qml`

## Exact Changes

### 1. `services/OrionConfig.qml`
- Add `import Quickshell.Services.SystemTray`.
- Add properties:
  - `property var trayVisibleIds: ["spotify-client"]`
  - `property var trayHiddenIds: []`
  - `property int trayFilterRev: 0`
  - `readonly property bool hasCustomTrayFilters: trayVisibleIds.length > 0 || trayHiddenIds.length > 0`
- Add `function isTrayItemVisible(item: SystemTrayItem): bool`:
  - If `!item` return `false`.
  - If `root.trayHiddenIds.includes(item.id) || GlobalConfig.bar.tray.hiddenIcons.includes(item.id)` return `false`.
  - If `root.trayVisibleIds.includes(item.id)` return `true`.
  - Return `item.status !== Status.Passive`.
- Add `function setTrayItemVisible(id: string, visible: bool): void`:
  - `const clean = id.trim(); if (!clean) return;`
  - Remove `clean` from both `trayVisibleIds` and `trayHiddenIds`; append `clean` to `trayVisibleIds` if `visible`, else to `trayHiddenIds`.
  - Increment `root.trayFilterRev++` and call `root.save()`.
- Add `function resetTrayFilters(): void`:
  - Set `root.trayVisibleIds = []`, `root.trayHiddenIds = []`, `root.trayFilterRev++`, `root.save()`.
- Persist `trayVisibleIds` and `trayHiddenIds` in `save()` and load them in `storage.onLoaded` (validating `Array.isArray(...)` and filtering string items, then incrementing `root.trayFilterRev++`).
- In `IpcHandler` (`target: "orion"`), add `getTrayFilters(): string`, `setTrayItemVisible(id: string, visible: bool): void`, and `resetTrayFilters(): void`.

### 2. `modules/bar/components/Tray.qml`
- Line 74 (`Repeater` `ScriptModel`): replace `values` with `OrionConfig.trayFilterRev >= 0 ? SystemTray.items.values.filter(i => OrionConfig.isTrayItemVisible(i)) : []`.

### 3. `modules/bar/popouts/Content.qml`
- Line 18 (`trayItemsToIndices`): replace the `.filter(...)` source with `(OrionConfig.trayFilterRev >= 0 ? SystemTray.items.values.filter(i => OrionConfig.isTrayItemVisible(i)) : [])`.
- Line 129 (`Repeater` `ScriptModel` `values`): replace with `OrionConfig.trayFilterRev >= 0 ? SystemTray.items.values.filter(i => i.hasMenu && OrionConfig.isTrayItemVisible(i)) : []`.

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(tray): add persisted per-app visibility filter for tray icons`.
