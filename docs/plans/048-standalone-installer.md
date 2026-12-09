# Plan 048 — Self-Contained Arch Linux Installer (`install.sh`)

## Goal
Create an executable, beginner-proof, idempotent `install.sh` at the repo root so any fresh Arch Linux + Hyprland laptop can install, update, or uninstall Orion Shell completely from this single repository without needing separate configs or upstream `caelestia-shell`. Also include `install.sh` in `tools/check-gates.sh` `bash -n` checks.

## Files to Create / Edit
1. Create `install.sh` (`chmod +x`)
2. Edit `tools/check-gates.sh` (include `install.sh` in `bash -n` check if present)

## Exact Requirements for `install.sh`
- `#!/usr/bin/env bash` with `set -euo pipefail`.
- Never run as `root` (`EUID == 0` prints clear error and exits 1).
- Resolve `REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"`.
- CLI flags:
  - `(default)`: full install (deps -> build plugin/extras -> backup & symlinks -> wallpapers -> reload if in Hyprland)
  - `--update`: `git -C "$REPO_DIR" pull --ff-only`, rebuild plugin/extras if `plugin/` or `extras/` changed (or `--rebuild`), refresh symlinks & wallpapers, reload shell + Hyprland
  - `--uninstall`: remove Orion-managed symlinks (`~/.config/quickshell/caelestia`, `~/.config/hypr/hyprland.lua`, `~/.config/hypr/orion_snap.lua`) only if they point into `$REPO_DIR`, and report latest backup dir if any
  - `--skip-deps`, `--skip-build`, `--rebuild`, `-h|--help`
- Arch dependencies:
  - Official (`pacman -S --needed --noconfirm`): `hyprland xdg-desktop-portal-hyprland git bash python python-pillow dconf ghostty cmake ninja pkgconf qt6-base qt6-declarative qt6-shadertools qt6-imageformats aubio libpipewire libqalculate lm_sensors ddcutil brightnessctl pipewire pipewire-pulse wireplumber networkmanager bluez bluez-utils power-profiles-daemon libnotify grim slurp swappy wl-clipboard cliphist inter-font ttf-cascadia-code-nerd dart-sass`
  - AUR (`yay` or `paru`, auto-detected; if missing, print clear instructions to install `yay` and exit 1): `quickshell-git caelestia-cli libcava qt6-m3shapes-git ttf-material-symbols-variable ttf-rubik-vf gpu-screen-recorder`
  - Check `pacman -Qq` so already-installed packages are skipped without prompting.
- C++ plugin & extras build (`build_plugin()`):
  - If `pacman -Qq caelestia-shell >/dev/null 2>&1` and `--rebuild` is NOT set: print info that system `caelestia-shell` plugin is already installed and skip redundant build (mention `--rebuild` to build from source).
  - Otherwise run:
    ```bash
    cmake -S "$REPO_DIR" -B "$REPO_DIR/build" -G Ninja \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_INSTALL_PREFIX=/usr \
      -DENABLE_MODULES="extras;plugin" \
      -DDISTRIBUTOR="Orion"
    cmake --build "$REPO_DIR/build"
    sudo cmake --install "$REPO_DIR/build"
    ```
- Safe backup & symlink helper (`link_file <src> <dst>`):
  - If `<dst>` already points to `<src>`, skip.
  - If `<dst>` exists (regular file, dir, or foreign symlink), move it into `~/.config/orion-backups/<YYYYMMDD-HHMMSS>/` first.
  - Create parent dir and `ln -s "$src" "$dst"`.
  - Links to create:
    - `"$REPO_DIR"` -> `"$HOME/.config/quickshell/caelestia"`
    - `"$REPO_DIR/hypr/hyprland.lua"` -> `"$HOME/.config/hypr/hyprland.lua"`
    - `"$REPO_DIR/hypr/orion_snap.lua"` -> `"$HOME/.config/hypr/orion_snap.lua"`
- Wallpapers & scripts:
  - `mkdir -p "$HOME/Pictures/Wallpapers"` and `cp -n "$REPO_DIR/assets/wallpapers/"* "$HOME/Pictures/Wallpapers/" 2>/dev/null || true`.
  - `chmod +x "$REPO_DIR/tools/"*.sh`.
- Live reload if `HYPRLAND_INSTANCE_SIGNATURE` is set: `hyprctl reload || true` and `caelestia shell -r -d || caelestia shell -d || true`.
- Print concise post-install summary with keybinds (`Super+Space`, `Super+Shift+V`, `Print`/`Super+Shift+S`, `Super+H`/`Super+Shift+H`, `Super+U`, `Super+C`, `Super+I`). Zero emojis anywhere.

## Verification
- Run `bash -n install.sh`, `./install.sh --help`, and `./tools/check-gates.sh` (exit 0).
- Commit only `install.sh` and `tools/check-gates.sh` with Conventional Commit:
  `feat(installer): add self-contained Arch Linux install.sh`
