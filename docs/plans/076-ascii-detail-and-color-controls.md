# Plan 076: Add ASCII Detail Level Slider & Color/Monochrome Toggle in Nexus

## Goal
Let the user adjust ASCII detail across 4 levels (`Low`, `Medium`, `High`, `Ultra`) and switch between `TrueColor` and `Monochrome` directly from Nexus (`Wallpaper & style`), persisted in `OrionConfig` and rendered live with the wallpaper transition.

## Files to Edit (3 files)

1. `tools/ascii-wallpaper.py`
   - Expand `--density` choices from `("high", "medium")` to `("low", "medium", "high", "ultra")` (default `"high"`).
   - Map densities to `(font_size, cell_w, cell_h)`:
     - `"low": (18, 11, 18)`
     - `"medium": (14, 8, 14)`
     - `"high": (10, 6, 10)`
     - `"ultra": (7, 4, 7)`
   - Replace `.getdata()` with `img.get_flattened_data()` when available (fallback `img.getdata()`) to avoid Pillow 14 deprecation warnings.

2. `services/OrionConfig.qml`
   - Update `setAsciiDensity(density: string)` to accept `"low"`, `"medium"`, `"high"`, `"ultra"`.
   - Update `FileView.onLoaded` validation for `data.asciiDensity` to accept `"low"`, `"medium"`, `"high"`, `"ultra"`.

3. `modules/nexus/pages/WallpaperAndStyle.qml`
   - Directly below the `ASCII wallpaper` `ToggleRow` (and above `Wallpaper transition`), add two controls visible when `Config.background.wallpaperEnabled && OrionConfig.asciiWallpaper`:
     1. `SliderRow`:
        ```qml
        SliderRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            visible: Config.background.wallpaperEnabled && OrionConfig.asciiWallpaper
            icon: "grain"
            label: Tr.tr("ASCII detail")
            value: Math.max(0, ["low", "medium", "high", "ultra"].indexOf(OrionConfig.asciiDensity)) / 3
            valueLabel: {
                switch (OrionConfig.asciiDensity) {
                case "low": return Tr.tr("Low");
                case "medium": return Tr.tr("Medium");
                case "ultra": return Tr.tr("Ultra");
                default: return Tr.tr("High");
                }
            }
            onMoved: v => {
                const levels = ["low", "medium", "high", "ultra"];
                const idx = Math.max(0, Math.min(3, Math.round(v * 3)));
                OrionConfig.setAsciiDensity(levels[idx]);
            }
        }
        ```
     2. `ToggleRow`:
        ```qml
        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            visible: Config.background.wallpaperEnabled && OrionConfig.asciiWallpaper
            text: Tr.tr("ASCII color")
            subtext: OrionConfig.asciiColorMode === "truecolor" ? Tr.tr("TrueColor from wallpaper") : Tr.tr("Monochrome using theme accent")
            checked: OrionConfig.asciiColorMode === "truecolor"
            onToggled: OrionConfig.setAsciiColorMode(checked ? "truecolor" : "mono")
        }
        ```

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `tools/ascii-wallpaper.py`, `services/OrionConfig.qml`, `modules/nexus/pages/WallpaperAndStyle.qml`.
- Commit with: `feat(nexus): add ascii detail slider and color mode toggle`
- Do NOT edit `docs/` and do NOT run `git push`.
