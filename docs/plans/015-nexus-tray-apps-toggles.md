# Plan 015: Interactive Per-App Tray Visibility Toggles in Nexus

## Goal
Extend `modules/nexus/pages/panels/taskbar/BarTray.qml` so users can individually toggle visibility for every running system tray application (both Active and Passive, such as Spotify, Discord, etc.) and reset custom app filters.

## Scope (1 file)
1. `modules/nexus/pages/panels/taskbar/BarTray.qml`

## Exact Changes
- Keep `pragma ComponentBehavior: Bound`, `PageBase { id: root; title: Tr.tr("Tray"); isSubPage: true }`, the existing `ColumnLayout`, and the 4 existing `ToggleRow` items unchanged.
- Add imports: `QtQuick`, `Quickshell`, `Quickshell.Services.SystemTray`, `qs.components`, `qs.services`.
- After the 4th `ToggleRow` (`Popout on hover`), add inside the same `ColumnLayout`:
  - `SectionHeader { text: Tr.tr("Applications") }`
  - `Repeater { id: trayAppsRepeater; model: ScriptModel { values: SystemTray.items.values }; delegate: ToggleRow { required property int index; required property SystemTrayItem modelData; first: index === 0; text: modelData.title || modelData.id; subtext: `${modelData.id} · ${modelData.status === Status.Passive ? Tr.tr("Passive") : Tr.tr("Active")}`; checked: OrionConfig.trayFilterRev >= 0 && OrionConfig.isTrayItemVisible(modelData); onToggled: OrionConfig.setTrayItemVisible(modelData.id, checked) } }`
  - `ConnectedRect { visible: trayAppsRepeater.count === 0; first: true; Layout.fillWidth: true; implicitHeight: emptyLabel.implicitHeight + Tokens.padding.large * 2; StyledText { id: emptyLabel; anchors.centerIn: parent; text: Tr.tr("No tray applications currently running"); color: Colours.palette.m3outline; font: Tokens.font.body.small } }`
  - `RowButton { last: true; icon: "restart_alt"; text: Tr.tr("Reset app visibility"); subtext: Tr.tr("Restore default active-only tray filtering"); disabled: !OrionConfig.hasCustomTrayFilters; onClicked: OrionConfig.resetTrayFilters() }`

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(nexus): add per-app system tray visibility toggles`.
