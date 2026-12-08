pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.services
import qs.utils

Singleton {
    id: root

    property string barPosition: "right"
    readonly property bool barOnRight: barPosition === "right"
    property bool loaded: false

    readonly property int defaultGapsIn: 4
    readonly property int defaultGapsOut: 8
    property int gapsIn: defaultGapsIn
    property int gapsOut: defaultGapsOut
    readonly property bool hasCustomGaps: gapsIn !== defaultGapsIn || gapsOut !== defaultGapsOut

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

    function applyHyprGaps(): void {
        if (Hypr.usingLua)
            Hypr.extras.batchMessage([`eval hl.config({ general = { gaps_in = ${root.gapsIn}, gaps_out = ${root.gapsOut} } })`]);
        else
            Hypr.extras.batchMessage([`keyword general:gaps_in ${root.gapsIn}`, `keyword general:gaps_out ${root.gapsOut}`]);
    }

    function resetGaps(): void {
        setGaps(defaultGapsIn, defaultGapsOut);
    }

    function setGaps(inner: int, outer: int): void {
        root.gapsIn = Math.max(0, Math.min(32, inner));
        root.gapsOut = Math.max(0, Math.min(48, outer));
        root.save();
        root.applyHyprGaps();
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
            gapsIn: root.gapsIn,
            gapsOut: root.gapsOut,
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
                if (data && typeof data.gapsIn === "number")
                    root.gapsIn = Math.max(0, Math.min(32, data.gapsIn));
                if (data && typeof data.gapsOut === "number")
                    root.gapsOut = Math.max(0, Math.min(48, data.gapsOut));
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
            root.applyHyprGaps();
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

    Component.onCompleted: root.applyHyprGaps()

    Connections {
        target: Hypr

        function onConfigReloaded(): void {
            root.applyHyprGaps();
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

        function getGaps(): string {
            return JSON.stringify({
                gapsIn: root.gapsIn,
                gapsOut: root.gapsOut
            });
        }

        function setGaps(inner: int, outer: int): void {
            root.setGaps(inner, outer);
        }

        function resetGaps(): void {
            root.resetGaps();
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
