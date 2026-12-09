# Plan 026: Update Mascot Presets & Add Hide/Show Lyrics <-> Mascot GIF Toggle in Media

## Goal
1. Point `OrionConfig.builtinMediaGifs` to the 6 iconic transparent music-dancing GIFs (Bongo Cat, Shuba Duck, Kirby Jam, Toothless, Party Parrot, Kuru Kuru).
2. Add a persisted toggle in the Dashboard Media tab (`LyricsAndSelector.qml`) so hiding lyrics smoothly reveals the configured mascot GIF dancing to the beat (and showing lyrics hides the GIF).

## Scope (2 files)
1. `services/OrionConfig.qml`
2. `modules/dashboard/media/LyricsAndSelector.qml`

## Exact Changes

### 1. `services/OrionConfig.qml`
- Update `builtinMediaGifs` to:
  ```js
  [
      { name: "Bongo Cat", path: "root:/assets/bongocat.gif" },
      { name: "Shuba Duck", path: "root:/assets/mascots/shuba-duck.gif" },
      { name: "Kirby Jam", path: "root:/assets/mascots/kirby-jam.gif" },
      { name: "Toothless", path: "root:/assets/mascots/toothless.gif" },
      { name: "Party Parrot", path: "root:/assets/mascots/party-parrot.gif" },
      { name: "Kuru Kuru", path: "root:/assets/kurukuru.gif" }
  ]
  ```
- Add `property bool showMediaLyrics: true`.
- Add `function setShowMediaLyrics(show: bool): void { root.showMediaLyrics = show; root.save(); }` and `function toggleMediaLyrics(): void { setShowMediaLyrics(!root.showMediaLyrics); }`.
- Persist `showMediaLyrics` in `save()` and restore in `storage.onLoaded` (`if (data && typeof data.showMediaLyrics === "boolean") root.showMediaLyrics = data.showMediaLyrics;`).
- In `IpcHandler` (`target: "orion"`), add `getShowMediaLyrics(): bool` and `toggleMediaLyrics(): void`.

### 2. `modules/dashboard/media/LyricsAndSelector.qml`
- Add imports `Caelestia.Services` and `qs.utils`.
- Add `ServiceRef { service: Audio.beatTracker }` inside the root `Item`.
- In the header `RowLayout`:
  - Set leading `MaterialIcon` `text: OrionConfig.showMediaLyrics ? "lyrics" : "music_note"`.
  - Set `StyledText` `text: OrionConfig.showMediaLyrics ? Tr.tr("Lyrics") : Tr.tr("Mascot")`.
  - Add right before `LyricsInfo {}`:
    ```qml
    IconButton {
        isRound: true
        type: IconButton.Text
        icon: OrionConfig.showMediaLyrics ? "visibility_off" : "lyrics"
        font: Tokens.font.icon.medium
        onClicked: OrionConfig.toggleMediaLyrics()
    }
    ```
  - Set `visible: OrionConfig.showMediaLyrics` on `LyricsInfo {}`.
- Replace the direct `LyricList` child with an `Item { Layout.fillWidth: true; Layout.fillHeight: true }` containing both:
  - `LyricList { anchors.fill: parent; opacity: OrionConfig.showMediaLyrics ? 1 : 0; visible: opacity > 0; Behavior on opacity { Anim { type: Anim.DefaultEffects } } }`
  - `AnimatedImage { id: mediaMascot; anchors.fill: parent; anchors.margins: Tokens.padding.large; opacity: OrionConfig.showMediaLyrics ? 0 : 1; visible: opacity > 0; playing: (Players.active?.isPlaying ?? false) && !OrionConfig.showMediaLyrics; speed: Audio.beatTracker.bpm / Config.general.mediaGifSpeedAdjustment; source: Paths.absolutePath(Config.paths.mediaGif); asynchronous: true; fillMode: AnimatedImage.PreserveAspectFit; scale: mediaMascotArea.containsMouse ? 1.06 : 1.0; Behavior on opacity { Anim { type: Anim.DefaultEffects } } Behavior on scale { Anim {} } MouseArea { id: mediaMascotArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: OrionConfig.cycleMediaGif() } }` (include `// qmllint disable unresolved-type` on the `speed:` line just like `dash/Media.qml`).

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(media): update mascot presets and add lyrics/mascot toggle`.
