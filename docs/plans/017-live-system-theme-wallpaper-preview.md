# Plan 017: Full System Theme Preview During Launcher `>wallpaper` Navigation

## Goal
When browsing wallpapers in `>wallpaper`, update not only the shell UI but also Hyprland window borders, open terminals (Ghostty / `/dev/pts/*`), and GTK/color-scheme apps live—and restore the saved theme cleanly if the user cancels with `Escape`.

## Scope (3 files)
1. `tools/apply-preview-theme.py` (new)
2. `services/Colours.qml`
3. `services/Wallpapers.qml`

## Exact Changes

### 1. `tools/apply-preview-theme.py` (new executable Python script)
- Parse CLI args: `--wallpaper <path> [--no-smart]` OR `--restore`.
- Helper `apply_live_apps(colours: dict, mode: str)`:
  - Call `apply_terms(gen_sequences(colours))` (from `caelestia.utils.theme`).
  - Write `gtk-3.0/gtk.css` and `gtk-4.0/gtk.css` using `gen_replace(colours, templates_dir / "gtk.css", hash=True)` and `atomic_write` (do NOT invoke `sudo`/`papirus-folders`).
  - Run `subprocess.run(["dconf", "write", "/org/gnome/desktop/interface/color-scheme", f"'prefer-{mode}'"], stderr=subprocess.DEVNULL, check=False)`.
- In `--wallpaper` mode:
  - Call `data = get_colours_for_wall(args.wallpaper, args.no_smart)` (from `caelestia.utils.wallpaper`).
  - Print `json.dumps(data)` to stdout and `sys.stdout.flush()` immediately so Quickshell updates its palette first.
  - Call `apply_live_apps(data["colours"], data["mode"])`.
- In `--restore` mode:
  - Call `scheme = get_scheme()` (from `caelestia.utils.scheme`).
  - Call `apply_live_apps(scheme.colours, scheme.mode)`.

### 2. `services/Colours.qml`
- Add helper `function hexRgb(c: color): string` returning 6 lowercase hex digits (`Math.round(c.r * 255).toString(16).padStart(2, "0") + ...`).
- Add `function syncHyprBorders(): void`:
  - `const active = hexRgb(palette.m3primary); const inactive = hexRgb(palette.m3outlineVariant);`
  - If `Hypr.usingLua`: `Hypr.extras.batchMessage([`eval hl.config({ general = { col = { active_border = "rgba(${active}cc)", inactive_border = "rgba(${inactive}55)" } } })`]);`
  - Else: `Hypr.extras.batchMessage([`keyword general:col.active_border rgba(${active}cc)`, `keyword general:col.inactive_border rgba(${inactive}55)`]);`
- Trigger `syncHyprBorders()` in `Component.onCompleted`, inside `Hypr.onConfigReloaded`, in `onShowPreviewChanged`, at the end of `load(...)`, and at the end of `applyCustomOverrides()`.

### 3. `services/Wallpapers.qml`
- Add `property bool previewSystemThemeDirty: false`.
- Update `getPreviewColoursProc.command` to `["python3", Quickshell.shellPath("tools/apply-preview-theme.py"), "--wallpaper", root.previewColourPath, ...root.smartArg]`.
- Inside `getPreviewColoursProc.stdout.onStreamFinished`, when preview loads cleanly, set `root.previewSystemThemeDirty = true;`.
- Inside `stopPreview()`: if `!previewColourLock && previewSystemThemeDirty`, set `previewSystemThemeDirty = false;` and run `Quickshell.execDetached(["python3", Quickshell.shellPath("tools/apply-preview-theme.py"), "--restore"]);`.
- Inside `setWallpaper(...)`: set `previewSystemThemeDirty = false;` (since `caelestia wallpaper -f` applies the real permanent theme).

## Verification
- Run `python3 -m py_compile tools/apply-preview-theme.py` and `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(launcher): preview full system theme while browsing wallpapers`.
