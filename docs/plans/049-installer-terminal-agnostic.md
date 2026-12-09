# Plan 049 — Installer: Install a Terminal Only If None Is Present

## Goal
`install.sh` currently always requires the `ghostty` package (in the official list inside `install_deps`). Hyprland now auto-detects any installed terminal (ghostty, kitty, foot, alacritty, wezterm, konsole, gnome-terminal, xterm), so the installer must not force-reinstall ghostty if the user chose another terminal.

## File to Edit
- `install.sh`

## Exact Changes
1. Remove `ghostty` from the `install_official_packages` list in `install_deps`.
2. Add function `ensure_terminal()` before `install_deps`:
   - Loop over `ghostty kitty foot alacritty wezterm konsole gnome-terminal xterm`; if `command -v "$t"` succeeds for any, `info "Terminal found: $t"` and return 0.
   - Otherwise `info "No terminal emulator found; installing ghostty."` and call `install_official_packages ghostty`.
3. Call `ensure_terminal` at the end of `install_deps`.

## Verification
- `bash -n install.sh`, `./install.sh --help`, `./tools/check-gates.sh` (exit 0).
- Commit only `install.sh`: `fix(installer): install a terminal only when none is present`
