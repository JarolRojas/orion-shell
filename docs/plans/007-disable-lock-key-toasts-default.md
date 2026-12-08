# Plan 007: Disable Caps Lock & Num Lock Toasts by Default on First Run

## Goal
Ensure Orion first-run defaults in `services/OrionConfig.qml` disable `capsLockChanged` and `numLockChanged` toasts (keeping taskbar lock indicators active without popup toast clutter).

## Scope (1 file)
1. `services/OrionConfig.qml`

## Exact Changes
- In `storage.onLoadFailed` (`FileViewError.FileNotFound`), right alongside the `GlobalConfig.appearance.transparency` first-run defaults, also set:
  - `GlobalConfig.utilities.toasts.capsLockChanged = false;`
  - `GlobalConfig.utilities.toasts.numLockChanged = false;`

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(config): disable caps and num lock toasts by default`.
