# Plan 009: Add Reset Button for Window Layout Gaps in Nexus

## Goal
Allow resetting tiling window gaps back to Orion's defaults (`4 px` inner / `8 px` outer) with one click in Nexus `Wallpaper & style -> Window layout`.

## Scope (2 files)
1. `services/OrionConfig.qml`
2. `modules/nexus/pages/WallpaperAndStyle.qml`

## Exact Changes

### 1. `services/OrionConfig.qml`
- Add `readonly property int defaultGapsIn: 4` and `readonly property int defaultGapsOut: 8`.
- Initialize `property int gapsIn: defaultGapsIn` and `property int gapsOut: defaultGapsOut`.
- Add `readonly property bool hasCustomGaps: gapsIn !== defaultGapsIn || gapsOut !== defaultGapsOut`.
- Add `function resetGaps(): void { setGaps(defaultGapsIn, defaultGapsOut); }`.
- In `IpcHandler` (`target: "orion"`), expose `function resetGaps(): void { root.resetGaps(); }`.

### 2. `modules/nexus/pages/WallpaperAndStyle.qml`
- Remove `last: true` from the `Screen edge gap` `StepperRow`.
- Add a connected `RowButton` immediately after it:
  - `Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing`
  - `last: true`
  - `icon: "restart_alt"`
  - `text: Tr.tr("Reset window gaps")`
  - `subtext: Tr.tr("Restore default spacing (%1 px / %2 px)").arg(OrionConfig.defaultGapsIn).arg(OrionConfig.defaultGapsOut)`
  - `disabled: !OrionConfig.hasCustomGaps`
  - `onClicked: OrionConfig.resetGaps()`

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(layout): add reset button for window gaps in Nexus`.
