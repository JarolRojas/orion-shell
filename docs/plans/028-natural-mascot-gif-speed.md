# Plan 028: Play Dashboard & Media Mascot GIFs at Natural Native Speed

## Root Cause
`modules/dashboard/dash/Media.qml` and `modules/dashboard/media/LyricsAndSelector.qml` set `speed: Audio.beatTracker.bpm / Config.general.mediaGifSpeedAdjustment` (where `mediaGifSpeedAdjustment` defaults to `300`, slowing typical 120 BPM songs down to `0.4x` speed), whereas Nexus `DashboardPanel.qml` plays `AnimatedImage` at natural `1.0x` speed.

## Scope (2 files)
1. `modules/dashboard/dash/Media.qml`
2. `modules/dashboard/media/LyricsAndSelector.qml`

## Exact Changes
- In `modules/dashboard/dash/Media.qml`: remove `speed: Audio.beatTracker.bpm / Config.general.mediaGifSpeedAdjustment // qmllint disable unresolved-type` from `AnimatedImage { id: bongocat }` (so it plays at native `1.0x` speed, matching Nexus settings).
- In `modules/dashboard/media/LyricsAndSelector.qml`: remove `speed: Audio.beatTracker.bpm / Config.general.mediaGifSpeedAdjustment // qmllint disable unresolved-type` from `AnimatedImage { id: mediaMascot }` (and remove the now-unused `ServiceRef { service: Audio.beatTracker }` + `import Caelestia.Services` if unused).

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `fix(dashboard): play mascot GIFs at native speed matching settings preview`.
