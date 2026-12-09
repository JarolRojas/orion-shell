# Plan 031: Screenshot Post-Capture Save, Clipboard & Actionable Notification Script

## Goal
Create an executable bash helper `tools/screenshot-finish.sh` that saves captured screenshots into `~/Pictures/Screenshots/`, copies them to the Wayland clipboard (`wl-copy`), optionally opens them in `swappy`, and sends a preview notification with clickable actions (`Edit`, `Open`, `Folder`).

## Scope (1 new file)
1. `tools/screenshot-finish.sh` (executable, `chmod +x`)

## Exact Changes
- Create `tools/screenshot-finish.sh` with `#!/usr/bin/env bash` and `set -euo pipefail`.
- Accept arguments: `tmp_file="${1:-}"` and `mode="${2:-save-copy}"` (`save-copy`, `edit`, `copy`).
- Exit cleanly if `tmp_file` is missing or not a readable file.
- Compute `pic_dir="${XDG_PICTURES_DIR:-$HOME/Pictures}"`, `out_dir="$pic_dir/Screenshots"`, `mkdir -p "$out_dir"`.
- Compute `stamp="$(date +%Y%m%d-%H%M%S)"` and `dest="$out_dir/screenshot-${stamp}.png"` (if file already exists, append `-$RANDOM`).
- Copy image to clipboard via `wl-copy --type image/png < "$tmp_file"` (if `wl-copy` is installed).
- If `mode == "copy"`:
  - Send notification with preview `-i "$tmp_file"` (`"Screenshot copied"` / `"Copied to clipboard"`), then remove `"$tmp_file"` after notification exits.
- Else (`save-copy` or `edit`):
  - Move `mv "$tmp_file" "$dest"`.
  - If `mode == "edit"`: launch `swappy -f "$dest" >/dev/null 2>&1 &` and exit 0.
  - If `mode == "save-copy"`:
    - Run `notify-send -a "Orion Screenshot" -i "$dest" -A "edit=Edit" -A "open=Open" -A "folder=Folder" "Screenshot saved" "$(basename "$dest") · Copied to clipboard"` and capture stdout `action` (tolerating non-zero exit if dismissed).
    - Handle `action`:
      - `"edit"` -> `swappy -f "$dest" >/dev/null 2>&1 &`
      - `"open"` -> `xdg-open "$dest" >/dev/null 2>&1 &`
      - `"folder"` -> `xdg-open "$out_dir" >/dev/null 2>&1 &`
- Ensure `chmod +x tools/screenshot-finish.sh`.

## Verification
- Run `./tools/check-gates.sh` (must exit 0, including `bash -n`).
- Commit with `feat(screenshot): add save, clipboard, and actionable notification helper`.
