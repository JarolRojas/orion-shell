pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root

    property var items: []
    property bool loading: false
    property bool refreshQueued: false
    property int revision: 0
    readonly property string helperPath: Quickshell.shellPath("tools/clipboard-helper.sh")

    signal toggleRequested()
    signal openRequested()

    function refresh(): void {
        if (listProc.running) {
            refreshQueued = true;
            return;
        }
        loading = true;
        listProc.command = [helperPath, "list", String(OrionConfig.clipboardMaxItems), OrionConfig.clipboardShowImagePreviews ? "1" : "0"];
        listProc.running = true;
    }

    function copyItem(id: string): void {
        if (!id)
            return;
        Quickshell.execDetached([helperPath, "copy", id]);
        refreshTimer.restart();
    }

    function deleteItem(id: string): void {
        if (!id)
            return;
        items = items.filter(i => i.id !== id);
        revision++;
        Quickshell.execDetached([helperPath, "delete", id]);
        refreshTimer.restart();
    }

    function wipe(): void {
        items = [];
        revision++;
        Quickshell.execDetached([helperPath, "wipe"]);
    }

    function restartWatchers(): void {
        textWatcher.running = false;
        imageWatcher.running = false;
        watcherRestartTimer.restart();
    }

    Component.onCompleted: {
        root.restartWatchers();
        root.refresh();
    }

    Connections {
        target: OrionConfig

        function onClipboardEnabledChanged(): void {
            root.restartWatchers();
            if (OrionConfig.clipboardEnabled)
                refreshTimer.restart();
        }

        function onClipboardSaveImagesChanged(): void {
            root.restartWatchers();
        }

        function onClipboardMaxItemsChanged(): void {
            root.restartWatchers();
            refreshTimer.restart();
        }

        function onClipboardShowImagePreviewsChanged(): void {
            refreshTimer.restart();
        }

        function onLoadedChanged(): void {
            if (OrionConfig.loaded) {
                root.restartWatchers();
                refreshTimer.restart();
            }
        }
    }

    Timer {
        id: refreshTimer

        interval: 180
        onTriggered: root.refresh()
    }

    Timer {
        id: watcherRestartTimer

        interval: 80
        onTriggered: {
            textWatcher.command = ["wl-paste", "--type", "text", "--watch", root.helperPath, "store", String(OrionConfig.clipboardMaxItems)];
            imageWatcher.command = ["wl-paste", "--type", "image", "--watch", root.helperPath, "store", String(OrionConfig.clipboardMaxItems)];
            textWatcher.running = OrionConfig.clipboardEnabled;
            imageWatcher.running = OrionConfig.clipboardEnabled && OrionConfig.clipboardSaveImages;
        }
    }

    Process {
        id: textWatcher

        stdout: SplitParser {
            onRead: refreshTimer.restart()
        }
    }

    Process {
        id: imageWatcher

        stdout: SplitParser {
            onRead: refreshTimer.restart()
        }
    }

    Process {
        id: listProc

        stdout: StdioCollector {
            onStreamFinished: {
                root.loading = false;
                try {
                    const parsed = JSON.parse(text);
                    if (Array.isArray(parsed)) {
                        root.items = parsed;
                        root.revision++;
                    }
                } catch (_) {
                }
                if (root.refreshQueued) {
                    root.refreshQueued = false;
                    root.refresh();
                }
            }
        }
    }

    IpcHandler {
        target: "clipboard"

        function toggle(): void {
            root.toggleRequested();
        }

        function open(): void {
            root.openRequested();
        }

        function refresh(): void {
            root.refresh();
        }

        function wipe(): void {
            root.wipe();
        }

        function count(): int {
            return root.items.length;
        }
    }
}
