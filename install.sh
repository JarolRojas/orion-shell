#!/usr/bin/env bash
set -euo pipefail

# Orion Shell self-contained Arch Linux installer.
# Installs dependencies, builds the C++ plugin/extras, links configs, and reloads.

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOGIND_DROPIN_SRC="$REPO_DIR/assets/logind.conf.d/10-orion-power-key.conf"
LOGIND_DROPIN_DST="/etc/systemd/logind.conf.d/10-orion-power-key.conf"

info() { printf '[install] %s\n' "$*"; }
warn() { printf '[warn] %s\n' "$*" >&2; }
error() { printf '[error] %s\n' "$*" >&2; }

usage() {
    cat <<EOF
Orion Shell installer

Usage: ./install.sh [options]

Options:
  (default)      Full install: dependencies, plugin build, symlinks, wallpapers, reload
  --update       Pull latest changes, rebuild if plugin/extras changed, refresh links
  --uninstall    Remove Orion-managed symlinks and report the latest backup directory
  --skip-deps    Do not install Arch/AUR dependencies
  --skip-build   Do not build the C++ plugin and extras
  --rebuild      Force a source build even if the system caelestia-shell is installed
  -h, --help     Show this help
EOF
}

MODE="install"
SKIP_DEPS=0
SKIP_BUILD=0
REBUILD=0
PLUGIN_CHANGED=0

for arg in "$@"; do
    case "$arg" in
        --update) MODE="update" ;;
        --uninstall) MODE="uninstall" ;;
        --skip-deps) SKIP_DEPS=1 ;;
        --skip-build) SKIP_BUILD=1 ;;
        --rebuild) REBUILD=1 ;;
        -h|--help) usage; exit 0 ;;
        *)
            error "Unknown option: $arg"
            usage >&2
            exit 1
            ;;
    esac
done

if (( EUID == 0 )); then
    error "Do not run this installer as root. Run it as your normal user; sudo is used only where needed."
    exit 1
fi

run_as_root() {
    if ! command -v sudo >/dev/null 2>&1; then
        error "sudo is required but was not found. Install sudo and re-run."
        exit 1
    fi
    info "Running with sudo: $*"
    sudo "$@"
}

package_installed() {
    pacman -Qq "$1" >/dev/null 2>&1
}

install_official_packages() {
    local missing=()
    local pkg
    for pkg in "$@"; do
        package_installed "$pkg" || missing+=("$pkg")
    done
    if (( ${#missing[@]} == 0 )); then
        info "Official dependencies already installed."
        return 0
    fi
    info "Installing official packages: ${missing[*]}"
    run_as_root pacman -S --needed --noconfirm "${missing[@]}"
}

install_aur_packages() {
    local missing=()
    local pkg
    for pkg in "$@"; do
        package_installed "$pkg" || missing+=("$pkg")
    done
    if (( ${#missing[@]} == 0 )); then
        info "AUR dependencies already installed."
        return 0
    fi

    local helper=""
    if command -v yay >/dev/null 2>&1; then
        helper="yay"
    elif command -v paru >/dev/null 2>&1; then
        helper="paru"
    else
        error "No AUR helper found. Install yay first, then re-run this installer:"
        printf '  sudo pacman -S --needed --noconfirm base-devel git\n' >&2
        printf '  git clone https://aur.archlinux.org/yay.git /tmp/yay\n' >&2
        printf '  (cd /tmp/yay && makepkg -si)\n' >&2
        exit 1
    fi

    info "Installing AUR packages with $helper: ${missing[*]}"
    "$helper" -S --needed --noconfirm "${missing[@]}"
}

install_deps() {
    info "Checking Arch dependencies."
    install_official_packages \
        hyprland xdg-desktop-portal-hyprland git bash python python-pillow dconf \
        cmake ninja pkgconf qt6-base qt6-declarative qt6-shadertools \
        qt6-imageformats aubio libpipewire libqalculate lm_sensors ddcutil \
        brightnessctl pipewire pipewire-pulse wireplumber networkmanager bluez \
        bluez-utils power-profiles-daemon libnotify grim slurp swappy \
        wl-clipboard cliphist foot inter-font ttf-cascadia-code-nerd dart-sass
    install_aur_packages \
        quickshell-git caelestia-cli libcava qt6-m3shapes-git \
        ttf-material-symbols-variable ttf-rubik-vf gpu-screen-recorder
}

build_plugin() {
    if (( REBUILD == 0 )) && package_installed caelestia-shell; then
        info "System caelestia-shell plugin is already installed; skipping source build."
        info "Use --rebuild to build the plugin and extras from this repository."
        return 0
    fi

    info "Building C++ plugin and extras."
    cmake -S "$REPO_DIR" -B "$REPO_DIR/build" -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DENABLE_MODULES="extras;plugin" \
        -DDISTRIBUTOR="Orion"
    cmake --build "$REPO_DIR/build"
    run_as_root cmake --install "$REPO_DIR/build"
}

BACKUP_DIR=""

ensure_backup_dir() {
    if [[ -z "$BACKUP_DIR" ]]; then
        BACKUP_DIR="$HOME/.config/orion-backups/$(date +%Y%m%d-%H%M%S)"
        mkdir -p "$BACKUP_DIR"
    fi
}

link_file() {
    local src="$1"
    local dst="$2"

    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        info "Already linked: $dst"
        return 0
    fi

    if [[ -e "$dst" || -L "$dst" ]]; then
        ensure_backup_dir
        local name
        name="$(basename "$dst")"
        local target="$BACKUP_DIR/$name"
        if [[ -e "$target" || -L "$target" ]]; then
            target="$BACKUP_DIR/$name-$(date +%s%N)"
        fi
        mv -- "$dst" "$target"
        warn "Backed up $dst to $target"
    fi

    mkdir -p "$(dirname "$dst")"
    ln -s -- "$src" "$dst"
    info "Linked $dst -> $src"
}

link_all() {
    link_file "$REPO_DIR" "$HOME/.config/quickshell/caelestia"
    link_file "$REPO_DIR/hypr/hyprland.lua" "$HOME/.config/hypr/hyprland.lua"
    link_file "$REPO_DIR/hypr/orion_snap.lua" "$HOME/.config/hypr/orion_snap.lua"
}

install_wallpapers() {
    info "Installing wallpapers and refreshing script permissions."
    mkdir -p "$HOME/Pictures/Wallpapers"
    cp -n "$REPO_DIR/assets/wallpapers/"* "$HOME/Pictures/Wallpapers/" 2>/dev/null || true
    chmod +x "$REPO_DIR/tools/"*.sh 2>/dev/null || true
}

reload_logind() {
    if command -v systemctl >/dev/null 2>&1 && systemctl is-active --quiet systemd-logind; then
        run_as_root systemctl kill -s HUP systemd-logind
        info "Reloaded systemd-logind."
    else
        warn "systemd-logind is not active; the power key drop-in will apply after reboot."
    fi
}

install_logind_config() {
    if [[ ! -f "$LOGIND_DROPIN_SRC" ]]; then
        warn "Missing $LOGIND_DROPIN_SRC; skipping power key configuration."
        return 0
    fi

    if [[ -f "$LOGIND_DROPIN_DST" ]] && cmp -s "$LOGIND_DROPIN_SRC" "$LOGIND_DROPIN_DST"; then
        info "Power key logind drop-in already installed."
        return 0
    fi

    info "Installing power key logind drop-in: $LOGIND_DROPIN_DST"
    run_as_root install -Dm644 "$LOGIND_DROPIN_SRC" "$LOGIND_DROPIN_DST"
    reload_logind
}

remove_logind_config() {
    if [[ ! -f "$LOGIND_DROPIN_DST" ]]; then
        info "Power key logind drop-in is not installed."
        return 0
    fi

    info "Removing power key logind drop-in: $LOGIND_DROPIN_DST"
    run_as_root rm -f "$LOGIND_DROPIN_DST"
    reload_logind
}

reload_shell() {
    if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
        info "Reloading Hyprland and Orion shell."
        hyprctl reload || true
        if command -v caelestia >/dev/null 2>&1; then
            caelestia shell -r -d || caelestia shell -d || true
        else
            warn "caelestia CLI not found; start the shell with 'caelestia shell -d'."
        fi
    else
        info "Hyprland is not running; skipping live reload."
    fi
}

latest_backup_dir() {
    if [[ -d "$HOME/.config/orion-backups" ]]; then
        find "$HOME/.config/orion-backups" -mindepth 1 -maxdepth 1 -type d 2>/dev/null \
            | sort | tail -n 1
    fi
}

remove_managed_link() {
    local dst="$1"
    if [[ ! -L "$dst" ]]; then
        info "Not an Orion-managed symlink: $dst"
        return 0
    fi

    local resolved
    resolved="$(readlink -f -- "$dst" 2>/dev/null || true)"
    case "$resolved" in
        "$REPO_DIR"|"$REPO_DIR"/*)
            rm -f -- "$dst"
            info "Removed $dst"
            ;;
        *)
            warn "Skipping $dst because it does not point into $REPO_DIR"
            ;;
    esac
}

print_summary() {
    cat <<EOF

Orion Shell setup complete.

Key bindings:
  Super+Space
  Super+Shift+V
  Print / Super+Shift+S
  Super+H / Super+Shift+H
  Super+U
  Super+C
  Super+I
  Power key (short press: session menu)

See hypr/hyprland.lua in the repository for the full binding list.
EOF
}

pull_updates() {
    if ! git -C "$REPO_DIR" rev-parse --git-dir >/dev/null 2>&1; then
        warn "Not a git repository; skipping update pull. Use --rebuild to rebuild."
        return 0
    fi

    local before after
    before="$(git -C "$REPO_DIR" rev-parse HEAD 2>/dev/null || true)"
    info "Pulling latest changes."
    if ! git -C "$REPO_DIR" pull --ff-only; then
        warn "git pull failed; continuing with the current checkout."
    fi
    after="$(git -C "$REPO_DIR" rev-parse HEAD 2>/dev/null || true)"

    if [[ -n "$before" && -n "$after" && "$before" != "$after" ]]; then
        if git -C "$REPO_DIR" diff --name-only "$before" "$after" -- plugin extras 2>/dev/null | grep -q .; then
            PLUGIN_CHANGED=1
            info "Detected plugin/extras changes."
        fi
    fi
}

do_install() {
    if (( SKIP_DEPS == 0 )); then
        install_deps
    else
        info "Skipping dependency installation."
    fi

    if (( SKIP_BUILD == 0 )); then
        build_plugin
    else
        info "Skipping plugin build."
    fi

    link_all
    install_wallpapers
    install_logind_config
    reload_shell
    print_summary
}

do_update() {
    pull_updates

    if (( SKIP_DEPS == 0 )); then
        install_deps
    else
        info "Skipping dependency installation."
    fi

    if (( SKIP_BUILD == 0 )); then
        if (( REBUILD == 1 || PLUGIN_CHANGED == 1 )); then
            build_plugin
        else
            info "No plugin/extras changes detected; skipping build (use --rebuild to force)."
        fi
    else
        info "Skipping plugin build."
    fi

    link_all
    install_wallpapers
    install_logind_config
    reload_shell
    print_summary
}

do_uninstall() {
    remove_managed_link "$HOME/.config/quickshell/caelestia"
    remove_managed_link "$HOME/.config/hypr/hyprland.lua"
    remove_managed_link "$HOME/.config/hypr/orion_snap.lua"
    remove_logind_config

    local backup
    backup="$(latest_backup_dir)"
    if [[ -n "$backup" ]]; then
        info "Latest backup directory: $backup"
    else
        info "No Orion backups were found."
    fi
}

case "$MODE" in
    install) do_install ;;
    update) do_update ;;
    uninstall) do_uninstall ;;
esac
