pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import Caelestia.Models
import qs.services
import qs.utils

Searcher {
    id: root

    readonly property string currentNamePath: `${Paths.state}/wallpaper/path.txt`
    readonly property list<string> smartArg: GlobalConfig.services.smartScheme ? [] : ["--no-smart"]
    readonly property string fallback: Quickshell.shellPath("assets/wallpaper.webp")

    property bool showPreview: false
    readonly property string current: showPreview ? previewPath : (OrionConfig.asciiWallpaper && asciiCachePath ? asciiCachePath : actualCurrent)
    property string asciiCachePath: ""
    property bool asciiGenerating: false
    property string previewPath
    property string actualCurrent
    property bool previewColourLock
    property bool pendingPreviewClear
    property string previewColourPath
    property bool previewColourQueued
    property bool previewSystemThemeDirty: false
    property bool restoreAfterExit: false

    function getCategoryFor(w: FileSystemEntry): string {
        let category = w.parentDir.slice(Paths.wallsdir.length + 1);
        if (category.includes("/"))
            category = category.slice(0, category.indexOf("/"));
        return category;
    }

    function setRandom(): void {
        Quickshell.execDetached(["caelestia", "wallpaper", "-r", ...smartArg]);
    }

    function setWallpaper(path: string): void {
        actualCurrent = path;
        previewSystemThemeDirty = false;
        restoreAfterExit = false;
        Quickshell.execDetached(["caelestia", "wallpaper", "-f", path, ...smartArg]);
    }

    function importWallpaper(path: string): void {
        if (!path)
            return;

        importProc.command = ["sh", "-c", "mkdir -p -- \"$2\"; base=$(basename -- \"$1\"); dest=\"$2/$base\"; if [ \"$1\" != \"$dest\" ]; then if [ -e \"$dest\" ]; then dest=\"$2/$(date +%s)-$base\"; fi; cp -- \"$1\" \"$dest\" || exit 1; fi; printf '%s\\n' \"$dest\"", "_", path, Paths.wallsdir];
        importProc.running = true;
    }

    function deleteWallpaper(path: string): void {
        if (!path)
            return;

        Quickshell.execDetached(["sh", "-c", "base=$(realpath -- \"$2\") && real=$(realpath -- \"$1\") && case \"$real\" in \"$base\"/*) rm -f -- \"$real\" ;; esac", "_", path, Paths.wallsdir]);

        if (path === root.actualCurrent) {
            const next = root.list.find(w => w.path !== path);
            root.setWallpaper(next ? next.path : root.fallback);
        }
    }

    function refreshAscii(): void {
        if (!OrionConfig.asciiWallpaper || !actualCurrent) {
            asciiGenerating = false;
            return;
        }

        if (asciiProc.running)
            asciiProc.running = false;
        asciiGenerating = true;
        asciiProc.command = [
            "python3", Quickshell.shellPath("tools/ascii-wallpaper.py"),
            "--input", actualCurrent,
            "--cache-dir", `${Paths.cache}/ascii-wallpapers`,
            "--density", OrionConfig.asciiDensity,
            "--color", OrionConfig.asciiColorMode,
            "--accent", String(Colours.palette.m3primary)
        ];
        asciiProc.running = true;
    }

    function toggleAscii(): void {
        OrionConfig.toggleAsciiWallpaper();
    }

    onActualCurrentChanged: refreshAscii()

    function preview(path: string): void {
        if (!path)
            return;

        restoreAfterExit = false;
        previewPath = path;
        showPreview = true;
        previewDebounce.restart();
    }

    function stopPreview(): void {
        previewDebounce.stop();
        previewColourQueued = false;
        showPreview = false;
        if (previewColourLock)
            pendingPreviewClear = true;
        else
            Colours.showPreview = false;

        if (!previewColourLock) {
            if (getPreviewColoursProc.running) {
                restoreAfterExit = true;
                previewSystemThemeDirty = false;
            } else if (previewSystemThemeDirty) {
                previewSystemThemeDirty = false;
                Quickshell.execDetached(["python3", Quickshell.shellPath("tools/apply-preview-theme.py"), "--restore"]);
            }
        }
    }

    onPreviewColourLockChanged: {
        if (!previewColourLock && pendingPreviewClear) {
            pendingPreviewClear = false;
            Colours.showPreview = false;
        }
    }

    list: wallpapers.entries
    key: "relativePath"
    useFuzzy: GlobalConfig.launcher.useFuzzy.wallpapers
    extraOpts: useFuzzy ? ({}) : ({
            forward: false
        })

    Connections {
        target: OrionConfig

        function onAsciiWallpaperChanged(): void {
            root.refreshAscii();
        }

        function onAsciiDensityChanged(): void {
            root.refreshAscii();
        }

        function onAsciiColorModeChanged(): void {
            root.refreshAscii();
        }

        function onLoadedChanged(): void {
            if (OrionConfig.loaded)
                root.refreshAscii();
        }
    }

    IpcHandler {
        function get(): string {
            return root.actualCurrent;
        }

        function set(path: string): void {
            root.setWallpaper(path);
        }

        function list(): string {
            return root.list.map(w => w.path).join("\n");
        }

        function toggleAscii(): void {
            root.toggleAscii();
        }

        target: "wallpaper"
    }

    FileView {
        path: root.currentNamePath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            let wall = text().trim();
            if (!wall) {
                wall = root.fallback;
                Quickshell.execDetached(["caelestia", "wallpaper", "-f", root.fallback, ...root.smartArg]);
            }
            root.actualCurrent = wall;
            root.previewColourLock = false;
        }
        onLoadFailed: {
            root.actualCurrent = root.fallback;
            root.previewColourLock = false;
            Quickshell.execDetached(["caelestia", "wallpaper", "-f", root.fallback, ...root.smartArg]);
        }
    }

    FileSystemModel {
        id: wallpapers

        recursive: true
        path: Paths.wallsdir
        filter: FileSystemModel.Images
    }

    Timer {
        id: previewDebounce

        interval: 60
        onTriggered: {
            if (!root.showPreview || !root.previewPath)
                return;

            if (getPreviewColoursProc.running) {
                root.previewColourQueued = true;
                return;
            }

            root.previewColourPath = root.previewPath;
            getPreviewColoursProc.running = true;
        }
    }

    Process {
        id: asciiProc

        stdout: StdioCollector {
            onStreamFinished: {
                const out = text.trim();
                if (out)
                    root.asciiCachePath = out;
                root.asciiGenerating = false;
            }
        }
    }

    Process {
        id: importProc

        stdout: StdioCollector {
            onStreamFinished: {
                const dest = text.trim();
                if (dest)
                    root.setWallpaper(dest);
            }
        }
    }

    Process {
        id: getPreviewColoursProc

        command: ["python3", Quickshell.shellPath("tools/apply-preview-theme.py"), "--wallpaper", root.previewColourPath, ...root.smartArg]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!root.showPreview || !text.trim())
                    return;

                try {
                    Colours.load(text, true);
                    Colours.showPreview = true;
                    root.previewSystemThemeDirty = true;
                } catch (_) {}
            }
        }
        onExited: {
            if (root.restoreAfterExit) {
                root.restoreAfterExit = false;
                Quickshell.execDetached(["python3", Quickshell.shellPath("tools/apply-preview-theme.py"), "--restore"]);
                return;
            }

            if (!root.previewColourQueued)
                return;

            root.previewColourQueued = false;
            if (root.showPreview && root.previewPath && root.previewPath !== root.previewColourPath) {
                root.previewColourPath = root.previewPath;
                getPreviewColoursProc.running = true;
            }
        }
    }
}
