# Plan 067: Wallpaper Gradient-Dissolve Transition, Nexus ASCII Toggle & Launcher Action

## Goal
1. Upgrade `modules/background/Wallpaper.qml` so every wallpaper change (from Nexus, Launcher, Random, Upload, or toggling ASCII mode) plays a smooth feathered gradient-dissolve wipe + subtle scale settle with zero idle GPU overhead.
2. Add an `ASCII wallpaper` toggle in Nexus (`modules/nexus/pages/WallpaperAndStyle.qml`).
3. Add a built-in `Toggle ASCII Wallpaper` action in the Launcher (`modules/launcher/services/Actions.qml`).

## Files to Edit (3 files)

1. `modules/background/Wallpaper.qml`
   - Add `import QtQuick.Effects`.
   - Inside `Component { id: imgComp; CachingImage { id: img ... } }`:
     - Add `property real revealProgress: root.completed ? 0 : 1`.
     - `scale: root.completed ? 1.035 : 1.0`, `opacity: root.completed ? 0 : 1`.
     - Add a hidden feathered horizontal wipe mask `Item { id: wipeMask; visible: false; width: Math.max(1, img.width); height: Math.max(1, img.height); layer.enabled: img.revealProgress < 1; Rectangle { anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.left: parent.left; width: parent.width * Math.min(1.4, img.revealProgress * 1.4); gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0.0; color: "#ffffffff" } GradientStop { position: 0.72; color: "#ffffffff" } GradientStop { position: 1.0; color: "#00ffffff" } } } }`.
     - Enable `layer.enabled: revealProgress < 1` and `layer.effect: MultiEffect { maskEnabled: true; maskSource: wipeMask; maskThresholdMin: 0.0; maskSpreadAtMin: 0.25 }`.
     - Replace `Anim on opacity` with `ParallelAnimation { id: anim; NumberAnimation { target: img; property: "opacity"; from: 0; to: 1; duration: 260; easing.type: Easing.OutCubic } NumberAnimation { target: img; property: "revealProgress"; from: 0; to: 1; duration: 720; easing.type: Easing.InOutCubic } NumberAnimation { target: img; property: "scale"; from: 1.035; to: 1.0; duration: 750; easing.type: Easing.OutCubic } }`.
     - In `onStatusChanged`: if `status === Image.Ready`, if `root.completed` start `anim`, else set `opacity = 1; revealProgress = 1; scale = 1.0`.
     - Update the cleanup `Timer` interval to `780` ms so the previous wallpaper remains underneath until the dissolve finishes.

2. `modules/nexus/pages/WallpaperAndStyle.qml`
   - Directly below `ToggleRow { first: true; text: Tr.tr("Display wallpaper") ... }`, add:
     ```qml
     ToggleRow {
         Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

         text: Tr.tr("ASCII wallpaper")
         subtext: Wallpapers.asciiGenerating ? Tr.tr("Generating detailed ASCII...") : Tr.tr("Render current wallpaper as high-detail TrueColor ASCII art")
         checked: OrionConfig.asciiWallpaper
         disabled: !Config.background.wallpaperEnabled
         onToggled: OrionConfig.setAsciiWallpaper(checked)
     }
     ```

3. `modules/launcher/services/Actions.qml`
   - In `Variants { id: variants; model: { ... } }`, append a built-in action object to the returned array:
     `{ name: "Toggle ASCII Wallpaper", description: "Switch wallpaper between normal and high-detail ASCII art", icon: "terminal", command: ["toggleAscii"], enabled: true, dangerous: false }`.
   - In `Action.onClicked`, add an `else if (command[0] === "toggleAscii")` branch that sets `list.screenState.launcher = false;` and calls `Wallpapers.toggleAscii();`.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `modules/background/Wallpaper.qml`, `modules/nexus/pages/WallpaperAndStyle.qml`, `modules/launcher/services/Actions.qml`.
- Commit with: `feat(wallpaper): add gradient dissolve transition and ascii controls in nexus and launcher`
- Do NOT edit `docs/` and do NOT run `git push`.
