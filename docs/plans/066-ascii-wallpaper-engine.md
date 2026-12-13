# Plan 066: Ultra-Detailed ASCII Wallpaper Engine & OrionConfig/Wallpapers Wiring

## Goal
Build the fast, edge-aware ASCII wallpaper generator (`tools/ascii-wallpaper.py`) using Python 3 + Pillow (zero extra packages), persist ASCII wallpaper settings in `services/OrionConfig.qml`, and wire automatic cached generation into `services/Wallpapers.qml`.

## Files (3 files)

1. **Create `tools/ascii-wallpaper.py`** (executable, pure Python 3 + `PIL`/`Pillow`):
   - CLI args via `argparse`: `--input <path>`, `--output <path>`, `--width <int, default 1920>`, `--height <int, default 1080>`, `--density <high|medium, default high>`, `--color <truecolor|mono, default truecolor>`, `--accent <hex, default #89b4fa>`, `--cache-dir <dir, optional>`.
   - If `--cache-dir` is passed (and `--output` omitted), compute a deterministic filename `<sha1(abs_input|mtime|width|height|density|color|accent)>.png` inside `cache-dir`. If that PNG already exists and is non-empty, print its path to stdout and exit 0 immediately (instant cache hit!).
   - Otherwise render high-detail ASCII art:
     - Center-crop & resize source image to `(width, height)` with `Image.Resampling.LANCZOS`.
     - Cell geometry: `high` -> font size `10`, cell `(6, 10)` (~320×108 chars on 1080p); `medium` -> font size `14`, cell `(8, 14)` (~240×77 chars).
     - Font lookup: check `/usr/share/fonts/TTF/CaskaydiaCoveNerdFontMono-SemiBold.ttf`, `CaskaydiaCoveNerdFontMono-Regular.ttf`, `/usr/share/fonts/Adwaita/AdwaitaMono-Regular.ttf`, `/usr/share/fonts/TTF/DejaVuSansMono.ttf`, fallback `ImageFont.load_default()`.
     - Downsample cropped image to `(cols, rows)` (`LANCZOS`) for per-cell RGB and grayscale luminance.
     - Compute 3×3 Sobel gradient `(gx, gy)` on the `(cols, rows)` grayscale grid; where gradient magnitude exceeds threshold (`48`), choose directional edge glyph (`|`, `-`, `/`, `\`) for crisp silhouettes/contours; elsewhere map contrast-boosted luminance to ramp `" .'`^,:;Il!i><~+_-?][}{1)(|/tfjrxnuvczXYUJCLQ0OZmwqpdbkhao*#MW&8%B@$"`.
     - Pre-render each unique glyph once into a `cell_w × cell_h` `L` mask (`ImageDraw.text`) and composite onto a subtle dark canvas (12% darkened blurred/downsampled source tint blended over `#080a0f`) using `canvas.paste(fg_rgb, (x, y), mask)`.
     - Color modes: `truecolor` uses saturation-and-brightness boosted cell RGB; `mono` modulates `--accent` RGB by boosted cell luminance.
     - Save atomically (`<dest>.tmp.png` -> `os.replace`) and print `<dest>` to stdout.

2. **Edit `services/OrionConfig.qml`**:
   - Add properties:
     - `property bool asciiWallpaper: false`
     - `property string asciiDensity: "high"` (`"high"` | `"medium"`)
     - `property string asciiColorMode: "truecolor"` (`"truecolor"` | `"mono"`)
   - Persist all 3 in `save()` JSON and restore them in `FileView.onLoaded` (matching existing pattern for `clipboardEnabled` / `showMediaLyrics`).
   - Add setters: `setAsciiWallpaper(enabled: bool)`, `toggleAsciiWallpaper()`, `setAsciiDensity(density: string)`, `setAsciiColorMode(mode: string)`.

3. **Edit `services/Wallpapers.qml`**:
   - Add `property string asciiCachePath: ""` and `property bool asciiGenerating: false`.
   - Change `readonly property string current` to:
     `showPreview ? previewPath : (OrionConfig.asciiWallpaper && asciiCachePath ? asciiCachePath : actualCurrent)`
   - Add `function refreshAscii(): void`:
     - If `!OrionConfig.asciiWallpaper || !actualCurrent`, set `asciiGenerating = false`, return.
     - Run `Process { id: asciiProc }` invoking `python3` on `Quickshell.shellPath("tools/ascii-wallpaper.py")` with `--input actualCurrent`, `--cache-dir ${Paths.cache}/ascii-wallpapers`, `--density OrionConfig.asciiDensity`, `--color OrionConfig.asciiColorMode`, `--accent String(Colours.palette.m3primary)`.
     - On `StdioCollector.onStreamFinished`: `const out = text.trim(); if (out) root.asciiCachePath = out; root.asciiGenerating = false;`.
   - Trigger `refreshAscii()` whenever `actualCurrent` changes, and via `Connections { target: OrionConfig }` on `onAsciiWallpaperChanged`, `onAsciiDensityChanged`, `onAsciiColorModeChanged` (and when `OrionConfig.loaded` becomes true).
   - Add `function toggleAscii(): void { OrionConfig.toggleAsciiWallpaper(); }` inside `Wallpapers` and expose `function toggleAscii(): void { root.toggleAscii(); }` in `IpcHandler { target: "wallpaper" }`.

## Verification & Commit
- Test `python3 tools/ascii-wallpaper.py --input assets/wallpapers/orion-aurora.jpg --output /tmp/orion-ascii-test.png` (verify exit 0, valid PNG, fast runtime, then `rm -f /tmp/orion-ascii-test.png`).
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `tools/ascii-wallpaper.py`, `services/OrionConfig.qml`, `services/Wallpapers.qml`.
- Commit with: `feat(wallpaper): add edge-aware ascii wallpaper generator and cached service`
- Do NOT edit `docs/` and do NOT run `git push`.
