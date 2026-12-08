pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.utils

Singleton {
    id: root

    property string barPosition: "right"
    readonly property bool barOnRight: barPosition === "right"
    property bool loaded: false

    property string customPrimary: ""
    property string customSecondary: ""
    property string customTertiary: ""
    property string customSurface: ""
    property string customOnSurface: ""
    readonly property bool hasCustomColours: customPrimary !== "" || customSecondary !== "" || customTertiary !== "" || customSurface !== "" || customOnSurface !== ""

    signal customColoursChanged()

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

    function normalizeHex(hex: string): var {
        const trimmed = hex.trim();
        if (trimmed === "")
            return "";
        const candidate = /^[0-9a-fA-F]{6}$/.test(trimmed) ? `#${trimmed}` : trimmed;
        return /^#[0-9a-fA-F]{6}$/.test(candidate) ? candidate.toLowerCase() : null;
    }

    function setCustomColour(role: string, hex: string): bool {
        const normalized = normalizeHex(hex);
        if (normalized === null)
            return false;
        switch (role) {
        case "primary":
            root.customPrimary = normalized;
            break;
        case "secondary":
            root.customSecondary = normalized;
            break;
        case "tertiary":
            root.customTertiary = normalized;
            break;
        case "surface":
            root.customSurface = normalized;
            break;
        case "onSurface":
            root.customOnSurface = normalized;
            break;
        default:
            return false;
        }
        root.save();
        root.customColoursChanged();
        return true;
    }

    function resetCustomColours(): void {
        root.customPrimary = "";
        root.customSecondary = "";
        root.customTertiary = "";
        root.customSurface = "";
        root.customOnSurface = "";
        root.save();
        root.customColoursChanged();
    }

    function save(): void {
        const payload = JSON.stringify({
            barPosition: root.barPosition,
            customColours: {
                primary: root.customPrimary,
                secondary: root.customSecondary,
                tertiary: root.customTertiary,
                surface: root.customSurface,
                onSurface: root.customOnSurface
            }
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
                const custom = data && data.customColours;
                if (custom && typeof custom === "object") {
                    root.customPrimary = typeof custom.primary === "string" ? custom.primary : "";
                    root.customSecondary = typeof custom.secondary === "string" ? custom.secondary : "";
                    root.customTertiary = typeof custom.tertiary === "string" ? custom.tertiary : "";
                    root.customSurface = typeof custom.surface === "string" ? custom.surface : "";
                    root.customOnSurface = typeof custom.onSurface === "string" ? custom.onSurface : "";
                }
            } catch (_) {
            }
            root.loaded = true;
            root.customColoursChanged();
        }
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound) {
                GlobalConfig.appearance.transparency.enabled = true;
                GlobalConfig.appearance.transparency.base = 0.7;
                GlobalConfig.appearance.transparency.layers = 0.4;
                GlobalConfig.utilities.toasts.capsLockChanged = false;
                GlobalConfig.utilities.toasts.numLockChanged = false;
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

        function getCustomColours(): string {
            return JSON.stringify({
                primary: root.customPrimary,
                secondary: root.customSecondary,
                tertiary: root.customTertiary,
                surface: root.customSurface,
                onSurface: root.customOnSurface
            });
        }

        function setCustomColour(role: string, hex: string): bool {
            return root.setCustomColour(role, hex);
        }

        function resetCustomColours(): void {
            root.resetCustomColours();
        }
    }
}
