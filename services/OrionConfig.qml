pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.utils

Singleton {
    id: root

    property string barPosition: "right"
    readonly property bool barOnRight: barPosition === "right"
    property bool loaded: false

    function setBarPosition(position: string): void {
        const normalized = position === "left" ? "left" : "right";
        if (barPosition === normalized && loaded)
            return;
        barPosition = normalized;
        save();
    }

    function toggleBarPosition(): void {
        setBarPosition(barOnRight ? "left" : "right");
    }

    function save(): void {
        const payload = JSON.stringify({
            barPosition: root.barPosition
        }, null, 2) + "\n";
        storage.setText(payload);
    }

    FileView {
        id: storage

        printErrors: false
        path: `${Paths.config}/orion.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const data = JSON.parse(text());
                if (data && (data.barPosition === "left" || data.barPosition === "right"))
                    root.barPosition = data.barPosition;
            } catch (_) {
            }
            root.loaded = true;
        }
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound) {
                root.loaded = true;
                Qt.callLater(() => root.save());
            }
        }
    }

    IpcHandler {
        target: "orion"

        function getBarPosition(): string {
            return root.barPosition;
        }

        function setBarPosition(position: string): void {
            root.setBarPosition(position);
        }

        function toggleBarPosition(): void {
            root.toggleBarPosition();
        }
    }
}
