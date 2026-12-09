# Plan 029: Make Duck (`duck.gif`) the Default Dashboard Mascot

## Goal
Set `root:/assets/mascots/duck.gif` as Orion's default Dashboard/Media mascot (including reset button and first-run seeding).

## Scope (2 files)
1. `services/OrionConfig.qml`
2. `modules/nexus/pages/panels/DashboardPanel.qml`

## Exact Changes

### 1. `services/OrionConfig.qml`
- Change `readonly property string defaultMediaGif: "root:/assets/mascots/duck.gif"`.
- Put `{ name: "Duck", path: "root:/assets/mascots/duck.gif" }` first in `builtinMediaGifs`.
- In `storage.onLoadFailed` (`FileViewError.FileNotFound`), also set `GlobalConfig.paths.mediaGif = root.defaultMediaGif;`.

### 2. `modules/nexus/pages/panels/DashboardPanel.qml`
- Update `Reset mascot` `RowButton` subtext from `Tr.tr("Restore default Bongo Cat animation")` to `Tr.tr("Restore default Duck animation")`.

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(dashboard): set Duck GIF as default mascot`.
