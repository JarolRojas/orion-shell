# Plan 038 — Clipboard Helper Script & Persisted Clipboard Settings in OrionConfig

## Goal
1. Create an executable `tools/clipboard-helper.sh` wrapping `cliphist` + `wl-copy` with fast JSON listing and cached image thumbnails.
2. Add persisted clipboard preferences (`clipboardEnabled`, `clipboardShowInBar`, `clipboardSaveImages`, `clipboardShowImagePreviews`, `clipboardMaxItems`, `clipboardCloseOnCopy`) to `services/OrionConfig.qml`.

## Files to Create / Edit
1. Create `tools/clipboard-helper.sh` (`chmod +x`)
2. Edit `services/OrionConfig.qml`

## Exact Implementation

### 1. `tools/clipboard-helper.sh`
- `#!/usr/bin/env bash` with `set -euo pipefail`.
- `THUMB_DIR="/tmp/orion-clip-thumbs"`
- Subcommands (`cmd="${1:-}"`):
  - `store`: `max_items="${2:-50}"`; run `cliphist -max-items "$max_items" store` reading stdin, then print `stored` to stdout.
  - `list`: `limit="${2:-50}"`, `thumbs="${3:-1}"`; use `python3 - "$limit" "$thumbs" "$THUMB_DIR"` to:
    - Run `subprocess.run(["cliphist", "list"], capture_output=True, text=True, check=False)`.
    - Iterate up to `int(limit)` non-empty lines, splitting on first `\t` into `(cid, preview)`.
    - Detect image entries via regex `^\[\[ binary data ([^\]]+) \]\]$` on `preview`.
    - For image entries when `thumbs == "1"`: ensure `THUMB_DIR` exists; target `os.path.join(thumb_dir, f"{cid}.png")`; if file does not exist or size == 0, run `cliphist decode <cid>` and write bytes to that file (ignore errors gracefully).
    - Output JSON array of objects: `{"id": cid, "preview": preview, "isImage": is_image, "meta": meta, "thumb": thumb_path}`.
  - `copy`: `id="${2:-}"`; if non-empty, run `cliphist decode "$id" | wl-copy`.
  - `delete`: `id="${2:-}"`; if non-empty, run `printf '%s\t\n' "$id" | cliphist delete` and `rm -f -- "$THUMB_DIR/${id}.png"`.
  - `wipe`: run `cliphist wipe` and `rm -rf -- "$THUMB_DIR"`.
- Ensure `chmod +x tools/clipboard-helper.sh`.

### 2. `services/OrionConfig.qml`
- Add default/live properties:
  - `readonly property int defaultClipboardMaxItems: 50`
  - `property bool clipboardEnabled: true`
  - `property bool clipboardShowInBar: true`
  - `property bool clipboardSaveImages: true`
  - `property bool clipboardShowImagePreviews: true`
  - `property int clipboardMaxItems: defaultClipboardMaxItems`
  - `property bool clipboardCloseOnCopy: true`
- Add setters (each updates property and calls `root.save()`):
  - `setClipboardEnabled(enabled: bool): void`
  - `setClipboardShowInBar(show: bool): void`
  - `setClipboardSaveImages(saveImages: bool): void`
  - `setClipboardShowImagePreviews(show: bool): void`
  - `setClipboardMaxItems(limit: int): void` (clamped to `10..500`)
  - `setClipboardCloseOnCopy(closeOnCopy: bool): void`
  - `resetClipboardSettings(): void` (restores all 6 defaults and calls `root.save()`)
- Persist a `clipboard` object inside `save()` and parse it cleanly inside `storage.onLoaded`.
- Add `getClipboardConfig(): string` in `IpcHandler { target: "orion" }`.

## Verification
- Run `bash -n tools/clipboard-helper.sh` and `./tools/check-gates.sh` (exit 0).
- Commit only `tools/clipboard-helper.sh` and `services/OrionConfig.qml` with Conventional Commit:
  `feat(clipboard): add cliphist helper and persisted clipboard settings`
