#!/usr/bin/env bash
set -euo pipefail

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/caelestia/record"
REC_PATH="$STATE_DIR/recording.mp4"
NOTIF_FILE="$STATE_DIR/notifid.txt"
OUT_DIR="${XDG_VIDEOS_DIR:-$HOME/Videos}/Recordings"

pause_recording() {
    pkill -USR2 -f gpu-screen-recorder || true
}

stop_recording() {
    pkill -INT -f gpu-screen-recorder || true

    for _ in $(seq 1 80); do
        pidof gpu-screen-recorder >/dev/null 2>&1 || break
        sleep 0.1
    done

    if [[ -s "$REC_PATH" ]]; then
        mkdir -p "$OUT_DIR"
        local dest="$OUT_DIR/recording_$(date +%Y%m%d_%H-%M-%S).mp4"
        mv -f "$REC_PATH" "$dest"
        notify-send -a "Orion Recorder" "Recording saved" "$dest" || true
    else
        rm -f "$REC_PATH"
    fi
}

start_recording() {
    local want_region=0
    local want_system_audio=0
    local want_mic=0

    while (($# > 0)); do
        case "$1" in
        --region) want_region=1 ;;
        --system-audio) want_system_audio=1 ;;
        --mic) want_mic=1 ;;
        esac
        shift
    done

    if pidof gpu-screen-recorder >/dev/null 2>&1; then
        exit 0
    fi

    local -a monitor_info=()
    mapfile -t monitor_info < <(
        hyprctl monitors -j 2>/dev/null | python3 -c '
import json
import sys

try:
    monitors = json.load(sys.stdin)
except Exception:
    sys.exit(1)

if not monitors:
    sys.exit(1)

monitor = next((m for m in monitors if m.get("focused")), monitors[0])
print(monitor.get("name") or "")
print(round(float(monitor.get("refreshRate") or 60)))
' 2>/dev/null || true
    )

    local monitor="${monitor_info[0]:-eDP-1}"
    local fps="${monitor_info[1]:-60}"

    local -a gsr_args=()
    if ((want_region)); then
        local region
        region="$(slurp -f '%wx%h+%x+%y' 2>/dev/null || true)"
        [[ -n "$region" ]] || exit 0
        gsr_args+=(-w region -region "$region" -f "$fps")
    else
        gsr_args+=(-w "$monitor" -f "$fps")
    fi

    if ((want_system_audio && want_mic)); then
        gsr_args+=(-a "default_output|default_input")
    elif ((want_system_audio)); then
        gsr_args+=(-a default_output)
    elif ((want_mic)); then
        gsr_args+=(-a default_input)
    fi

    mkdir -p "$STATE_DIR"
    rm -f "$REC_PATH"

    nohup gpu-screen-recorder "${gsr_args[@]}" -o "$REC_PATH" </dev/null >/dev/null 2>&1 &
    local gsr_pid=$!
    sleep 0.8

    if kill -0 "$gsr_pid" 2>/dev/null; then
        notify-send -a "Orion Recorder" "Recording started" "Recording screen..." || true
    else
        notify-send -a "Orion Recorder" "Recording failed" "Could not start gpu-screen-recorder" || true
    fi
}

case "${1:-}" in
--pause) pause_recording ;;
--stop) stop_recording ;;
--start)
    shift
    start_recording "$@"
    ;;
*)
    printf 'Usage: %s --start [--region] [--system-audio] [--mic] | --pause | --stop\n' "$0" >&2
    exit 1
    ;;
esac
