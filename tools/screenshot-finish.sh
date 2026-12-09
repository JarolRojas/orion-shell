#!/usr/bin/env bash
set -euo pipefail

tmp_file="${1:-}"
mode="${2:-save-copy}"

if [[ -z "$tmp_file" || ! -f "$tmp_file" || ! -r "$tmp_file" ]]; then
    exit 0
fi

pic_dir="${XDG_PICTURES_DIR:-$HOME/Pictures}"
out_dir="$pic_dir/Screenshots"
mkdir -p "$out_dir"

stamp="$(date +%Y%m%d-%H%M%S)"
dest="$out_dir/screenshot-${stamp}.png"
if [[ -e "$dest" ]]; then
    dest="$out_dir/screenshot-${stamp}-${RANDOM}.png"
fi

if command -v wl-copy >/dev/null 2>&1; then
    wl-copy --type image/png <"$tmp_file" || true
fi

if [[ "$mode" == "copy" ]]; then
    notify-send -a "Orion Screenshot" -i "$tmp_file" "Screenshot copied" "Copied to clipboard" || true
    rm -f -- "$tmp_file"
    exit 0
fi

mv -- "$tmp_file" "$dest"

if [[ "$mode" == "edit" ]]; then
    swappy -f "$dest" >/dev/null 2>&1 &
    exit 0
fi

action="$(notify-send -a "Orion Screenshot" -i "$dest" \
    -A "edit=Edit" -A "open=Open" -A "folder=Folder" \
    "Screenshot saved" "$(basename "$dest") · Copied to clipboard" || true)"

case "$action" in
    edit) swappy -f "$dest" >/dev/null 2>&1 & ;;
    open) xdg-open "$dest" >/dev/null 2>&1 & ;;
    folder) xdg-open "$out_dir" >/dev/null 2>&1 & ;;
esac
