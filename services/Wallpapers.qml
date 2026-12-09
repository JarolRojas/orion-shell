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

    // Animated wallpapers. The caelestia CLI only accepts images, so videos are applied by
    // extracting a first frame for the colour scheme and writing path.txt directly.
    readonly property var videoExtensions: ["mp4", "webm", "mkv", "mov"]
    readonly property string currentFrame: `${Paths.state}/wallpaper/video-frame.jpg`
    readonly property string currentImage: isVideo(current) ? currentFrame : current
    readonly property var videos: (videoFiles.entries ?? []).filter(w => isVideo(w.path))

    property bool showPreview: false
    readonly property string current: showPreview ? previewPath : actualCurrent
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

    function isVideo(path: string): bool {
        if (!path)
            return false;
        return videoExtensions.includes(path.slice(path.lastIndexOf(".") + 1).toLowerCase());
    }

    function setWallpaper(path: string): void {
        actualCurrent = path;
        previewSystemThemeDirty = false;
        restoreAfterExit = false;
        if (isVideo(path)) {
            // $1 video, $2 frame, $3 path.txt, $4.. smart args
            Quickshell.execDetached(["sh", "-c", 'mkdir -p -- "$(dirname -- "$2")" && ffmpeg -y -loglevel error -i "$1" -frames:v 1 "$2"; caelestia wallpaper -f "$2" "${@:4}"; printf %s "$1" > "$3"', "sh", path, currentFrame, currentNamePath, ...smartArg]);
            return;
        }
        Quickshell.execDetached(["caelestia", "wallpaper", "-f", path, ...smartArg]);
    }

    // Copies an external image into the wallpapers library, then applies the copy
    function importWallpaper(path: string): void {
        if (!path || importProc.running)
            return;

        importProc.command = ["sh", "-c", 'mkdir -p -- "$1" && f="$1/$(basename -- "$2")" && '
            + '{ [ -e "$f" ] && f="$1/$(date +%s)-$(basename -- "$2")"; true; } && cp -- "$2" "$f" && printf %s "$f"', "sh", Paths.wallsdir, path];
        importProc.running = true;
    }

    function preview(path: string): void {
        // Videos have no colour preview path: the CLI only analyses images
        if (!path || isVideo(path))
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

    FileSystemModel {
        id: videoFiles

        recursive: true
        path: Paths.wallsdir
        filter: FileSystemModel.Files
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
