# Plan 050 — foot as the Default Terminal in install.sh

## Goal
Make `foot` the default terminal: always installed by `install.sh` (official repo package `foot`), no longer a conditional "install a terminal only if none present" fallback. Other terminals remain usable (Hyprland auto-detect prefers foot, then ghostty, kitty, ...).

## File to Edit
- `install.sh`

## Exact Changes
1. Remove the `ensure_terminal()` function and its call at the end of `install_deps`.
2. Add `foot` to the `install_official_packages` list in `install_deps` (e.g. next to `wl-clipboard cliphist`).
3. Update the `usage()` description line if it mentions terminals (leave unchanged otherwise).

## Verification
- `bash -n install.sh`, `./install.sh --help`, `./tools/check-gates.sh` (exit 0).
- Commit only `install.sh`: `feat(installer): install foot as the default terminal`
