# Plan 052 — Looping Video Wallpapers (REVERTED)

## Status
Implemented in `f1115e30`, reverted in `56a0b3d1` (shell crash), re-applied in `64431456`, and removed
again in `ac56b892` (revert). Kept here as history. Re-applying it requires the prerequisites below.

## Goal
Allow `mp4`, `webm`, `mkv` and `mov` files as animated wallpapers (muted, looping), selectable from Nexus
and applied as the desktop background.

## Prerequisites (must be satisfied before re-applying)
- `qt6-multimedia-ffmpeg` installed. Without it, `import QtMultimedia` fails and **quickshell crashes while
  loading QML** (observed: `QQmlThread` core dump, the whole shell disappears). Verify with
  `ls /usr/lib/qt6/qml/QtMultimedia`.
- `ffmpeg` installed (used to extract a first frame for the colour scheme).
- Hardware decoding (optional, for smooth playback): `intel-media-driver` for the Intel iGPU (VAAPI).
  Without it, AV1 4K decodes in software and quickshell uses ~400% CPU.

## Design (as implemented)
1. `services/Wallpapers.qml`
   - `videoExtensions: ["mp4", "webm", "mkv", "mov"]`, `isVideo(path)`.
   - `videoFiles`: second recursive `FileSystemModel` with `FileSystemModel.Files`; `videos` = its entries
     filtered by `isVideo`. The image model is left unchanged.
   - `currentImage`: the frame file for videos, `current` otherwise. Used by consumers that need a still
     image (lock screen, Nexus preview, colour analyser).
   - `setWallpaper(path)`: for videos it does NOT call `caelestia wallpaper -f <video>`, because the CLI only
     accepts images (`is_valid_image` in `caelestia/utils/wallpaper.py`). It runs one `sh -c` that
     (a) extracts the first frame with `ffmpeg` into `${Paths.state}/wallpaper/video-frame.jpg`,
     (b) calls `caelestia wallpaper -f <frame>` so the colour scheme comes from the frame,
     (c) writes the video path into `path.txt`, which the existing `FileView` picks up.
   - `preview()` returns early for videos (the CLI cannot analyse them).
2. `modules/background/Wallpaper.qml`
   - `swap()` picks `videoComp` or `imgComp`.
   - `videoComp`: `MediaPlayer` + `VideoOutput` (`PreserveAspectCrop`), `loops: MediaPlayer.Infinite`,
     `AudioOutput { muted: true }`, fade-in when `playbackState === PlayingState`.
   - Note: the fade animation id must differ from the image one (`vidAnim`); reusing `anim` in the same file
     is a QML duplicate-id error.
3. Nexus (`WallpaperSelect.qml`, `WallpaperAndStyle.qml`): grid includes `Wallpapers.videos`; file dialogs
   accept `Images.validImageExtensions` plus `Wallpapers.videoExtensions`.
4. `services/Colours.qml` (`ImageAnalyser`) and `modules/lock/LockSurface.qml` use `Wallpapers.currentImage`.

## Known Limitations
- Grid thumbnails for videos are blank (the image loader gets the video path).
- The launcher `>wallpaper` list does not show videos.
- `Visualiser` uses the wallpaper as the source of a `MultiEffect` blur, which re-blurs every video frame
  when the visualiser blur is enabled.
- Playback stutters without hardware decoding (see Prerequisites).

## Possible Next Steps
- Enable VAAPI by launching quickshell with
  `QT_FFMPEG_DECODING_HW_DEVICE_TYPES=vaapi` (variable confirmed in the installed Qt build). Not yet
  verified because the Intel driver was missing; re-check with `QT_FFMPEG_DEBUG=1`.
- Alternative: transcode imported videos to 1080p H.264 in a cache directory.
- Thumbnails: extract a frame per video for the grid.
