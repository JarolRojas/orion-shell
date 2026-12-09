# Plan 039 — Clipboard Singleton Service, Background Watchers & ServiceLoader Wiring

## Goal
Create the `Clipboard` singleton service (`services/Clipboard.qml`) that runs `wl-paste` text/image watchers synced with `OrionConfig`, keeps a live `items` list via `tools/clipboard-helper.sh`, exposes copy/delete/wipe/refresh actions and `IpcHandler { target: "clipboard" }`, and register it in `modules/ServiceLoader.qml`.

## Files to Create / Edit
1. Create `services/Clipboard.qml`
2. Edit `modules/ServiceLoader.qml`

## Exact Implementation

### 1. `services/Clipboard.qml`
- `pragma Singleton`
- Imports: `QtQuick`, `Quickshell`, `Quickshell.Io`, `qs.services`.
- Properties & signals on `Singleton { id: root }`:
  - `property var items: []`
  - `property bool loading: false`
  - `property bool refreshQueued: false`
  - `property int revision: 0`
  - `readonly property string helperPath: Quickshell.shellPath("tools/clipboard-helper.sh")`
  - `signal toggleRequested()`
  - `signal openRequested()`
- Methods:
  - `function refresh(): void`: if `listProc.running`, set `refreshQueued = true; return;`. Else set `loading = true`, `listProc.command = [helperPath, "list", String(OrionConfig.clipboardMaxItems), OrionConfig.clipboardShowImagePreviews ? "1" : "0"]`, `listProc.running = true`.
  - `function copyItem(id: string): void`: if `!id`, return. Run `Quickshell.execDetached([helperPath, "copy", id])` and `refreshTimer.restart()`.
  - `function deleteItem(id: string): void`: if `!id`, return. Optimistically filter `items = items.filter(i => i.id !== id); revision++;`, run `Quickshell.execDetached([helperPath, "delete", id])`, and `refreshTimer.restart()`.
  - `function wipe(): void`: set `items = []; revision++;`, run `Quickshell.execDetached([helperPath, "wipe"])`.
  - `function restartWatchers(): void`: set `textWatcher.running = false; imageWatcher.running = false; watcherRestartTimer.restart();`.
- `Timer { id: refreshTimer; interval: 180; onTriggered: root.refresh() }`
- `Timer { id: watcherRestartTimer; interval: 80; onTriggered: { textWatcher.command = ["wl-paste", "--type", "text", "--watch", root.helperPath, "store", String(OrionConfig.clipboardMaxItems)]; imageWatcher.command = ["wl-paste", "--type", "image", "--watch", root.helperPath, "store", String(OrionConfig.clipboardMaxItems)]; textWatcher.running = OrionConfig.clipboardEnabled; imageWatcher.running = OrionConfig.clipboardEnabled && OrionConfig.clipboardSaveImages; } }`
- `Process { id: textWatcher; stdout: SplitParser { onRead: refreshTimer.restart() } }`
- `Process { id: imageWatcher; stdout: SplitParser { onRead: refreshTimer.restart() } }`
- `Process { id: listProc; stdout: StdioCollector { onStreamFinished: { root.loading = false; try { const parsed = JSON.parse(text); if (Array.isArray(parsed)) { root.items = parsed; root.revision++; } } catch (_) {} if (root.refreshQueued) { root.refreshQueued = false; root.refresh(); } } } }`
- `Connections { target: OrionConfig }` listening to:
  - `onClipboardEnabledChanged`: `root.restartWatchers(); if (OrionConfig.clipboardEnabled) refreshTimer.restart();`
  - `onClipboardSaveImagesChanged`: `root.restartWatchers();`
  - `onClipboardMaxItemsChanged`: `root.restartWatchers(); refreshTimer.restart();`
  - `onClipboardShowImagePreviewsChanged`: `refreshTimer.restart();`
  - `onLoadedChanged`: `if (OrionConfig.loaded) { root.restartWatchers(); refreshTimer.restart(); }`
- `Component.onCompleted`: `root.restartWatchers(); root.refresh();`
- `IpcHandler { target: "clipboard" }`:
  - `function toggle(): void { root.toggleRequested(); }`
  - `function open(): void { root.openRequested(); }`
  - `function refresh(): void { root.refresh(); }`
  - `function wipe(): void { root.wipe(); }`
  - `function count(): int { return root.items.length; }`

### 2. `modules/ServiceLoader.qml`
- Add `Clipboard;` inside `Component.onCompleted` alongside `IdleInhibitor;`, `Notifs;`, etc.

## Verification
- Run `./tools/check-gates.sh` (exit 0).
- Commit only `services/Clipboard.qml` and `modules/ServiceLoader.qml` with Conventional Commit:
  `feat(clipboard): add Clipboard service with live wl-paste watchers`
