# Plan 024: Show Real App Icons in Dashboard Media Player Selector

## Goal
Display each media player's real desktop application icon (Spotify, Firefox, Chromium, VLC, etc.) both on the active `SplitButton` and inside its dropdown menu below the lyrics panel, falling back cleanly to `"music_note"` when no app icon exists.

## Scope (4 files)
1. `components/controls/MenuItem.qml`
2. `components/controls/SplitButton.qml`
3. `components/controls/Menu.qml`
4. `modules/dashboard/media/LyricsAndSelector.qml`

## Exact Changes

### 1. `components/controls/MenuItem.qml`
- Add `property string imageIcon` (defaults to `""`).

### 2. `components/controls/SplitButton.qml`
- Add `import Quickshell.Widgets`.
- Inside `RowLayout { id: textRow }`:
  - Add `visible: !root.active?.imageIcon` on `MaterialIcon { id: iconLabel }`.
  - Immediately beside it, add:
    ```qml
    IconImage {
        Layout.alignment: Qt.AlignVCenter
        visible: Boolean(root.active?.imageIcon)
        asynchronous: true
        source: root.active?.imageIcon ?? ""
        implicitSize: iconLabel.implicitHeight
    }
    ```

### 3. `components/controls/Menu.qml`
- Add `import Quickshell.Widgets`.
- Inside `RowLayout { id: menuOptionRow }`:
  - Give the leading `MaterialIcon` `id: menuItemIcon` and `visible: !item.modelData?.imageIcon`.
  - Immediately beside it, add:
    ```qml
    IconImage {
        Layout.alignment: Qt.AlignVCenter
        visible: Boolean(item.modelData?.imageIcon)
        asynchronous: true
        source: item.modelData?.imageIcon ?? ""
        implicitSize: menuItemIcon.implicitHeight
    }
    ```

### 4. `modules/dashboard/media/LyricsAndSelector.qml`
- Update `component PlayerItem: MenuItem`:
  - Resolve the desktop app icon safely:
    ```qml
    readonly property string resolvedIcon: {
        const entry = DesktopEntries.heuristicLookup(modelData.desktopEntry || "") ?? DesktopEntries.heuristicLookup(modelData.identity || "") ?? DesktopEntries.heuristicLookup(Players.getIdentity(modelData) || "");
        return entry?.icon ? Quickshell.iconPath(entry.icon, true) : "";
    }
    ```
  - Set `imageIcon: resolvedIcon`, `icon: resolvedIcon ? "" : "music_note"`, `activeIcon: resolvedIcon ? "" : "music_note"`, `trailingIcon: modelData === Players.active ? "check" : ""`, `text: Players.getIdentity(modelData)`.

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(media): display real application icons in dashboard player selector`.
