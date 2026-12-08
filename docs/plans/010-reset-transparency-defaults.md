# Plan 010: Add Reset Opacity Button in Nexus Wallpaper & Style

## Goal
Add a one-click `Reset opacity` button right below the `Surface opacity` and `Card opacity` sliders in `modules/nexus/pages/WallpaperAndStyle.qml` to restore Orion's default translucency (`70%` surface / `40%` cards).

## Scope (1 file)
1. `modules/nexus/pages/WallpaperAndStyle.qml`

## Exact Changes
- Immediately after the `Card opacity` `SliderRow` (and before the `Dark theme` `ToggleRow`), add:
  ```qml
  RowButton {
      Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

      visible: Colours.transparency.enabled
      icon: "restart_alt"
      text: Tr.tr("Reset opacity")
      subtext: Tr.tr("Restore default opacity (70% surface / 40% cards)")
      disabled: Math.round(GlobalConfig.appearance.transparency.base * 100) === 70 && Math.round(GlobalConfig.appearance.transparency.layers * 100) === 40
      onClicked: {
          GlobalConfig.appearance.transparency.base = 0.7;
          GlobalConfig.appearance.transparency.layers = 0.4;
      }
  }
  ```

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(appearance): add reset opacity button in Nexus`.
