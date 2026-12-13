# Plan 077: Organize Nexus Wallpaper & Style Page Into Clear Sections

## Goal
Reorganize `modules/nexus/pages/WallpaperAndStyle.qml` into 4 clean, scannable `SectionHeader` groups with proper `first`/`last` rounded card caps so new users can immediately find Wallpaper, ASCII Art, Appearance & Glass, and Window layout settings without visual clutter.

## File to Edit (1 file only)

1. `modules/nexus/pages/WallpaperAndStyle.qml`
   - Keep the top preview `StyledClippingRect` and `ButtonRow` (`Wallpapers` + `Colours`) untouched.
   - Replace the flat list of rows between `ButtonRow` and `SectionHeader { text: Tr.tr("Window layout") }` with 3 clean grouped sections (each using `SectionHeader` and `Layout.topMargin: -parent.spacing` on its first row, and `Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing` on subsequent rows, matching the `Window layout` section below):
     1. **`SectionHeader { text: Tr.tr("Wallpaper") }`**:
        - `ToggleRow` (`first: true`, `last: !Config.background.wallpaperEnabled`): `Display wallpaper`
        - `SliderRow` (`visible: Config.background.wallpaperEnabled`, `last: true`): `Wallpaper transition` (`0.4s` – `4.4s`)
     2. **`SectionHeader { text: Tr.tr("ASCII art"); visible: Config.background.wallpaperEnabled }`**:
        - `ToggleRow` (`visible: Config.background.wallpaperEnabled`, `first: true`, `last: !OrionConfig.asciiWallpaper`): `ASCII wallpaper`
        - `SliderRow` (`visible: Config.background.wallpaperEnabled && OrionConfig.asciiWallpaper`): `ASCII detail` (`Low` / `Medium` / `High` / `Ultra`)
        - `ToggleRow` (`visible: Config.background.wallpaperEnabled && OrionConfig.asciiWallpaper`, `last: true`): `ASCII color` (`TrueColor` vs `Monochrome`)
     3. **`SectionHeader { text: Tr.tr("Appearance & glass") }`**:
        - `ToggleRow` (`first: true`): `Dark theme`
        - `ToggleRow` (`last: !Colours.transparency.enabled`): `Transparency`
        - `SliderRow` (`visible: Colours.transparency.enabled`): `Surface opacity`
        - `SliderRow` (`visible: Colours.transparency.enabled`): `Card opacity`
        - `RowButton` (`visible: Colours.transparency.enabled`, `last: true`): `Reset opacity`
   - Keep `SectionHeader { text: Tr.tr("Window layout") }` and its 3 rows untouched.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `modules/nexus/pages/WallpaperAndStyle.qml`.
- Commit with: `style(nexus): organize wallpaper and style settings into clear sections`
- Do NOT edit `docs/` and do NOT run `git push`.
