# Plan 023: Fix Dashboard Lyrics Getting Stuck on "Loading lyrics..." After Play/Pause

## Root Cause
In `modules/dashboard/media/LyricList.qml`, `Lyrics.setTrack(p.trackArtist, p.trackTitle, p.trackAlbum, p.length)` is called directly on every reactive binding evaluation. When Spotify/MPRIS pauses/resumes, `p.length` micro-jitter or transient empty metadata re-triggers `Lyrics.setTrack(...)`, which in the C++ `Caelestia.Services.Lyrics` singleton calls `doLoad()` -> `setLoading(true)` + `clearLines()` -> `setSelectedCandidate(restored)` -> early-returns when `m_selected == restored`, leaving `Lyrics.loading = true` and `Lyrics.hasLyrics = false` permanently until switching tracks.

## Scope (1 file)
1. `modules/dashboard/media/LyricList.qml`

## Exact Changes
- Add `property string lastTrackKey: ""`.
- Replace `readonly property var _` (lines 19–25) with a guarded sync that:
  - If `!p`: if `lastTrackKey !== ""` set `lastTrackKey = ""` and call `Lyrics.clearTrack()`, then `return`.
  - Compute `const artist = (p.trackArtist ?? "").trim(); const title = (p.trackTitle ?? "").trim(); const album = (p.trackAlbum ?? "").trim();`.
  - Ignore transient empty metadata (`if (!artist && !title) return;`).
  - Build `const key = `${artist}\0${title}\0${album}`;`.
  - If `key === lastTrackKey`, `return` (never re-trigger `Lyrics.setTrack` on play/pause or `p.length` jitter!).
  - If `Lyrics.trackArtist === artist && Lyrics.trackTitle === title && (Lyrics.hasLyrics || Lyrics.loading)` (already loaded in C++ singleton when dashboard reopens), set `lastTrackKey = key;` and `return`.
  - Otherwise set `lastTrackKey = key;` and call `Lyrics.setTrack(artist, title, album, Math.round(p.length || 0));`.
- Inside `Connections { target: Lyrics }` (lines 156–162), also add `function onLoadingChanged() { root.flag = !root.flag; }`.

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `fix(media): prevent lyrics reload deadlock on play/pause jitter`.
