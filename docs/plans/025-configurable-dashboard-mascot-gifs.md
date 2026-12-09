# Plan 025: Configurable Dashboard Mascot GIFs (Presets + Custom Uploads + Quick Cycle)

## Goal
Make the Dashboard's Bongo Cat mascot (`Config.paths.mediaGif`) configurable from Nexus `Panels -> Dashboard` with 6 built-in animated GIF presets, support for adding/removing custom user GIFs via `FileDialog`, a reset button, and quick click-to-cycle directly on the Dashboard mascot.

## Scope (3 files)
1. `services/OrionConfig.qml`
2. `modules/dashboard/dash/Media.qml`
3. `modules/nexus/pages/panels/DashboardPanel.qml`

## Exact Changes

### 1. `services/OrionConfig.qml`
- Add `readonly property string defaultMediaGif: "root:/assets/bongocat.gif"`.
- Add `readonly property var builtinMediaGifs: [{ name: "Bongo Cat", path: "root:/assets/bongocat.gif" }, { name: "Kuru Kuru", path: "root:/assets/kurukuru.gif" }, { name: "Orion Bot", path: "root:/assets/mascots/orion-bot.gif" }, { name: "Neon Ghost", path: "root:/assets/mascots/orion-ghost.gif" }, { name: "Bouncy Slime", path: "root:/assets/mascots/orion-slime.gif" }, { name: "Vinyl Spin", path: "root:/assets/mascots/orion-vinyl.gif" }]`.
- Add `property var customMediaGifs: []` and `property int mediaGifRev: 0`.
- Add functions:
  - `setMediaGif(path: string): void` -> `GlobalConfig.paths.mediaGif = path || root.defaultMediaGif;`
  - `addCustomMediaGif(path: string): void` -> trim; if empty return; if not in `builtinMediaGifs` and not in `customMediaGifs`, append (`root.customMediaGifs = [...root.customMediaGifs, clean]`), `root.mediaGifRev++`, `root.save()`; then `GlobalConfig.paths.mediaGif = clean;`.
  - `removeCustomMediaGif(path: string): void` -> filter out `path`, `root.mediaGifRev++`, `root.save()`; if `GlobalConfig.paths.mediaGif === path`, reset `GlobalConfig.paths.mediaGif = root.defaultMediaGif;`.
  - `resetMediaGif(): void` -> `GlobalConfig.paths.mediaGif = root.defaultMediaGif;`.
  - `cycleMediaGif(): void` -> combine builtin paths + `customMediaGifs`, find current `GlobalConfig.paths.mediaGif` index, advance `(idx + 1) % all.length`, set `GlobalConfig.paths.mediaGif = all[next]`.
- Persist `customMediaGifs` in `save()` and load in `storage.onLoaded` (filtering string items, incrementing `root.mediaGifRev++`).
- In `IpcHandler` (`target: "orion"`), expose `getMediaGif(): string`, `setMediaGif(path: string): void`, `cycleMediaGif(): void`, `resetMediaGif(): void`.

### 2. `modules/dashboard/dash/Media.qml`
- On `AnimatedImage { id: bongocat }`:
  - Add `scale: mascotArea.containsMouse ? 1.06 : 1.0` with `Behavior on scale { Anim {} }`.
  - Add child `MouseArea { id: mascotArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: OrionConfig.cycleMediaGif() }`.

### 3. `modules/nexus/pages/panels/DashboardPanel.qml`
- Add imports: `Quickshell`, `qs.components`, `qs.components.controls`, `qs.components.filedialog`, `qs.services`, `qs.utils`.
- Right after the `General` section (before `Tabs`), add a **`Dashboard mascot`** section (`SectionHeader { text: Tr.tr("Dashboard mascot") }`):
  - `ConnectedRect { first: true; Layout.fillWidth: true; implicitHeight: mascotContent.implicitHeight + Tokens.padding.large * 2 }`:
    - `ColumnLayout { id: mascotContent; anchors.fill: parent; anchors.margins: Tokens.padding.large; spacing: Tokens.spacing.medium }`
    - Active preview `RowLayout`: `StyledRect` (56x56, `radius: Tokens.rounding.large`, `m3surfaceContainerHigh`) hosting live `AnimatedImage` (`anchors.fill: parent; anchors.margins: Tokens.padding.extraSmall; source: Paths.absolutePath(Config.paths.mediaGif); playing: true; asynchronous: true; fillMode: AnimatedImage.PreserveAspectFit`), plus title (`Tr.tr("Active character")`) and shortened path/name subtitle.
    - Responsive `Flow` (`Layout.fillWidth: true; spacing: Tokens.spacing.small`) with:
      1. `Repeater { model: OrionConfig.builtinMediaGifs }` rendering clickable `88x92` `StyledRect` cards (`radius: Tokens.rounding.large`, `m3surfaceContainerHigh`, `border.width: isActive ? 2 : 1`, `border.color: isActive ? Colours.palette.m3primary : Colours.palette.m3outlineVariant`, `StateLayer { onClicked: OrionConfig.setMediaGif(card.modelData.path) }`, live 48x48 `AnimatedImage` + elided `StyledText` name).
      2. `Repeater { model: OrionConfig.mediaGifRev >= 0 ? OrionConfig.customMediaGifs : [] }` rendering custom user GIF cards (`88x92`, same styling, filename extracted via `path.split("/").pop()`, plus small top-right `IconButton { icon: "close"; type: IconButton.Text; onClicked: OrionConfig.removeCustomMediaGif(card.modelData) }`).
  - `RowButton { icon: "add_photo_alternate"; text: Tr.tr("Add custom GIF"); subtext: Tr.tr("Pick a GIF, WebP or PNG from your files"); onClicked: mascotDialog.open() }` with `FileDialog { id: mascotDialog; title: Tr.tr("Select a mascot GIF"); filterLabel: Tr.tr("Animated images"); filters: ["gif", "webp", "apng", "png"]; onAccepted: path => OrionConfig.addCustomMediaGif(path) }`.
  - `RowButton { last: true; icon: "restart_alt"; text: Tr.tr("Reset mascot"); subtext: Tr.tr("Restore default Bongo Cat animation"); disabled: Config.paths.mediaGif === OrionConfig.defaultMediaGif; onClicked: OrionConfig.resetMediaGif() }`.

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(dashboard): make mascot GIF configurable with presets and custom files`.
