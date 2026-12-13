pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import Caelestia.Config
import qs.services
import qs.utils

Singleton {
    id: root

    property string barPosition: "right"
    readonly property bool barOnRight: barPosition === "right"
    property bool loaded: false

    readonly property string defaultMediaGif: "root:/assets/mascots/duck.gif"
    readonly property var builtinMediaGifs: [
        { name: "Duck", path: "root:/assets/mascots/duck.gif" },
        { name: "Bongo Cat", path: "root:/assets/bongocat.gif" },
        { name: "Kuru Kuru", path: "root:/assets/kurukuru.gif" },
        { name: "Cat 1", path: "root:/assets/mascots/cat_1.gif" },
        { name: "Cat 2", path: "root:/assets/mascots/cat_2.gif" },
        { name: "Lisa", path: "root:/assets/mascots/lisa.gif" }
    ]
    property var customMediaGifs: []
    property int mediaGifRev: 0
    property bool showMediaLyrics: true
    property bool asciiWallpaper: false
    property string asciiDensity: "high"
    property string asciiColorMode: "truecolor"

    readonly property int defaultWallpaperTransitionMs: 2400
    property int wallpaperTransitionMs: defaultWallpaperTransitionMs

    readonly property int defaultClipboardMaxItems: 50
    property bool clipboardEnabled: true
    property bool clipboardShowInBar: true
    property bool clipboardSaveImages: true
    property bool clipboardShowImagePreviews: true
    property int clipboardMaxItems: defaultClipboardMaxItems
    property bool clipboardCloseOnCopy: true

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

    property var trayVisibleIds: ["spotify-client"]
    property var trayHiddenIds: []
    property int trayFilterRev: 0
    readonly property bool hasCustomTrayFilters: trayVisibleIds.length > 0 || trayHiddenIds.length > 0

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

    function isTrayItemVisible(item: SystemTrayItem): bool {
        if (!item)
            return false;
        if (root.trayHiddenIds.includes(item.id) || GlobalConfig.bar.tray.hiddenIcons.includes(item.id))
            return false;
        if (root.trayVisibleIds.includes(item.id))
            return true;
        return item.status !== Status.Passive;
    }

    function setTrayItemVisible(id: string, visible: bool): void {
        const clean = id.trim();
        if (!clean)
            return;
        root.trayVisibleIds = root.trayVisibleIds.filter(i => i !== clean);
        root.trayHiddenIds = root.trayHiddenIds.filter(i => i !== clean);
        if (visible)
            root.trayVisibleIds = [...root.trayVisibleIds, clean];
        else
            root.trayHiddenIds = [...root.trayHiddenIds, clean];
        root.trayFilterRev++;
        root.save();
    }

    function resetTrayFilters(): void {
        root.trayVisibleIds = [];
        root.trayHiddenIds = [];
        root.trayFilterRev++;
        root.save();
    }

    function setMediaGif(path: string): void {
        GlobalConfig.paths.mediaGif = path || root.defaultMediaGif;
    }

    function addCustomMediaGif(path: string): void {
        const clean = path.trim();
        if (!clean)
            return;
        const isBuiltin = root.builtinMediaGifs.some(gif => gif.path === clean);
        if (!isBuiltin && !root.customMediaGifs.includes(clean)) {
            root.customMediaGifs = [...root.customMediaGifs, clean];
            root.mediaGifRev++;
            root.save();
        }
        GlobalConfig.paths.mediaGif = clean;
    }

    function removeCustomMediaGif(path: string): void {
        root.customMediaGifs = root.customMediaGifs.filter(gif => gif !== path);
        root.mediaGifRev++;
        root.save();
        if (GlobalConfig.paths.mediaGif === path)
            GlobalConfig.paths.mediaGif = root.defaultMediaGif;
    }

    function resetMediaGif(): void {
        GlobalConfig.paths.mediaGif = root.defaultMediaGif;
    }

    function cycleMediaGif(): void {
        const all = [...root.builtinMediaGifs.map(gif => gif.path), ...root.customMediaGifs];
        const idx = all.indexOf(GlobalConfig.paths.mediaGif);
        GlobalConfig.paths.mediaGif = all[(idx + 1) % all.length];
    }

    function setShowMediaLyrics(show: bool): void {
        root.showMediaLyrics = show;
        root.save();
    }

    function toggleMediaLyrics(): void {
        setShowMediaLyrics(!root.showMediaLyrics);
    }

    function setAsciiWallpaper(enabled: bool): void {
        root.asciiWallpaper = enabled;
        root.save();
    }

    function toggleAsciiWallpaper(): void {
        setAsciiWallpaper(!root.asciiWallpaper);
    }

    function setAsciiDensity(density: string): void {
        if (density !== "low" && density !== "medium" && density !== "high" && density !== "ultra")
            return;
        root.asciiDensity = density;
        root.save();
    }

    function setAsciiColorMode(mode: string): void {
        if (mode !== "truecolor" && mode !== "mono")
            return;
        root.asciiColorMode = mode;
        root.save();
    }

    function setWallpaperTransitionMs(ms: int): void {
        root.wallpaperTransitionMs = Math.max(400, Math.min(4400, ms));
        root.save();
    }

    function setClipboardEnabled(enabled: bool): void {
        root.clipboardEnabled = enabled;
        root.save();
    }

    function setClipboardShowInBar(show: bool): void {
        root.clipboardShowInBar = show;
        root.save();
    }

    function setClipboardSaveImages(saveImages: bool): void {
        root.clipboardSaveImages = saveImages;
        root.save();
    }

    function setClipboardShowImagePreviews(show: bool): void {
        root.clipboardShowImagePreviews = show;
        root.save();
    }

    function setClipboardMaxItems(limit: int): void {
        root.clipboardMaxItems = Math.max(10, Math.min(500, limit));
        root.save();
    }

    function setClipboardCloseOnCopy(closeOnCopy: bool): void {
        root.clipboardCloseOnCopy = closeOnCopy;
        root.save();
    }

    function resetClipboardSettings(): void {
        root.clipboardEnabled = true;
        root.clipboardShowInBar = true;
        root.clipboardSaveImages = true;
        root.clipboardShowImagePreviews = true;
        root.clipboardMaxItems = root.defaultClipboardMaxItems;
        root.clipboardCloseOnCopy = true;
        root.save();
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
            },
            trayVisibleIds: root.trayVisibleIds,
            trayHiddenIds: root.trayHiddenIds,
            customMediaGifs: root.customMediaGifs,
            showMediaLyrics: root.showMediaLyrics,
            asciiWallpaper: root.asciiWallpaper,
            asciiDensity: root.asciiDensity,
            asciiColorMode: root.asciiColorMode,
            wallpaperTransitionMs: root.wallpaperTransitionMs,
            clipboard: {
                enabled: root.clipboardEnabled,
                showInBar: root.clipboardShowInBar,
                saveImages: root.clipboardSaveImages,
                showImagePreviews: root.clipboardShowImagePreviews,
                maxItems: root.clipboardMaxItems,
                closeOnCopy: root.clipboardCloseOnCopy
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
                if (data && Array.isArray(data.trayVisibleIds))
                    root.trayVisibleIds = data.trayVisibleIds.filter(i => typeof i === "string");
                if (data && Array.isArray(data.trayHiddenIds))
                    root.trayHiddenIds = data.trayHiddenIds.filter(i => typeof i === "string");
                root.trayFilterRev++;
                if (data && Array.isArray(data.customMediaGifs))
                    root.customMediaGifs = data.customMediaGifs.filter(i => typeof i === "string");
                if (data && typeof data.showMediaLyrics === "boolean")
                    root.showMediaLyrics = data.showMediaLyrics;
                if (data && typeof data.asciiWallpaper === "boolean")
                    root.asciiWallpaper = data.asciiWallpaper;
                if (data && (data.asciiDensity === "low" || data.asciiDensity === "medium" || data.asciiDensity === "high" || data.asciiDensity === "ultra"))
                    root.asciiDensity = data.asciiDensity;
                if (data && (data.asciiColorMode === "truecolor" || data.asciiColorMode === "mono"))
                    root.asciiColorMode = data.asciiColorMode;
                if (data && typeof data.wallpaperTransitionMs === "number")
                    root.wallpaperTransitionMs = Math.max(400, Math.min(4400, data.wallpaperTransitionMs));
                const clipboard = data && data.clipboard;
                if (clipboard && typeof clipboard === "object") {
                    if (typeof clipboard.enabled === "boolean")
                        root.clipboardEnabled = clipboard.enabled;
                    if (typeof clipboard.showInBar === "boolean")
                        root.clipboardShowInBar = clipboard.showInBar;
                    if (typeof clipboard.saveImages === "boolean")
                        root.clipboardSaveImages = clipboard.saveImages;
                    if (typeof clipboard.showImagePreviews === "boolean")
                        root.clipboardShowImagePreviews = clipboard.showImagePreviews;
                    if (typeof clipboard.maxItems === "number")
                        root.clipboardMaxItems = Math.max(10, Math.min(500, clipboard.maxItems));
                    if (typeof clipboard.closeOnCopy === "boolean")
                        root.clipboardCloseOnCopy = clipboard.closeOnCopy;
                }
                root.mediaGifRev++;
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
                GlobalConfig.paths.mediaGif = root.defaultMediaGif;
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

        function onUsingLuaChanged(): void {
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

        function getTrayFilters(): string {
            return JSON.stringify({
                visible: root.trayVisibleIds,
                hidden: root.trayHiddenIds
            });
        }

        function setTrayItemVisible(id: string, visible: bool): void {
            root.setTrayItemVisible(id, visible);
        }

        function resetTrayFilters(): void {
            root.resetTrayFilters();
        }

        function getMediaGif(): string {
            return GlobalConfig.paths.mediaGif;
        }

        function setMediaGif(path: string): void {
            root.setMediaGif(path);
        }

        function cycleMediaGif(): void {
            root.cycleMediaGif();
        }

        function resetMediaGif(): void {
            root.resetMediaGif();
        }

        function getShowMediaLyrics(): bool {
            return root.showMediaLyrics;
        }

        function toggleMediaLyrics(): void {
            root.toggleMediaLyrics();
        }

        function getClipboardConfig(): string {
            return JSON.stringify({
                enabled: root.clipboardEnabled,
                showInBar: root.clipboardShowInBar,
                saveImages: root.clipboardSaveImages,
                showImagePreviews: root.clipboardShowImagePreviews,
                maxItems: root.clipboardMaxItems,
                closeOnCopy: root.clipboardCloseOnCopy
            });
        }
    }
}
