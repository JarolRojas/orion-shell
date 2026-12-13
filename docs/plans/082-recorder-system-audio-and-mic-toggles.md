# Plan 082: Add Independent System Audio & Microphone Toggles to Screen Recorder

## Goal
Allow users to independently toggle **System audio** (`default_output`) and **Microphone** (`default_input`) on or off when recording fullscreen or a region from `Super + U` (`Record.qml`), mixing both cleanly into a single audio track (`-a "default_output|default_input"`) when both are enabled.

## Files (3 files)

1. **Create `tools/orion-record.sh`** (executable `#!/usr/bin/env bash`, `set -euo pipefail`):
   - State paths: `STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/caelestia/record"`, `REC_PATH="$STATE_DIR/recording.mp4"`, `NOTIF_FILE="$STATE_DIR/notifid.txt"`, `OUT_DIR="${XDG_VIDEOS_DIR:-$HOME/Videos}/Recordings"`.
   - CLI modes:
     - `--pause`: `pkill -USR2 -f gpu-screen-recorder || true`
     - `--stop`:
       - `pkill -INT -f gpu-screen-recorder || true`
       - Wait up to 8s (`for _ in $(seq 1 80)`) while `pidof gpu-screen-recorder >/dev/null 2>&1` (`sleep 0.1`).
       - If `[[ -s "$REC_PATH" ]]`: `mkdir -p "$OUT_DIR"`, move to `$OUT_DIR/recording_$(date +%Y%m%d_%H-%M-%S).mp4`, send `notify-send -a "Orion Recorder" "Recording saved" "$dest"`.
       - Remove `$REC_PATH` if empty/invalid.
     - `--start [--region] [--system-audio] [--mic]`:
       - If `pidof gpu-screen-recorder >/dev/null 2>&1`, exit 0.
       - Parse flags: `REGION=0`, `SYS_AUDIO=0`, `MIC=0`.
       - Query focused monitor name and rounded refresh rate via `hyprctl monitors -j | python3 -c ...` (fallback `eDP-1` / `60`).
       - Build `gsr_args=()` array:
         - If `REGION == 1`: capture region via `slurp -f "%wx%h+%x+%y"` (if empty/cancelled, exit 0), append `(-w region -region "$reg" -f "$fps")`.
         - Else: append `(-w "$mon" -f "$fps")`.
         - Audio:
           - If `SYS_AUDIO == 1 && MIC == 1`: append `(-a "default_output|default_input")`.
           - Else if `SYS_AUDIO == 1`: append `(-a default_output)`.
           - Else if `MIC == 1`: append `(-a default_input)`.
       - `mkdir -p "$STATE_DIR"`, `rm -f "$REC_PATH"`.
       - Launch detached with `/dev/null` stdio: `nohup gpu-screen-recorder "${gsr_args[@]}" -o "$REC_PATH" </dev/null >/dev/null 2>&1 &`.
       - `gsr_pid=$!`, `sleep 0.8`. If `kill -0 "$gsr_pid" 2>/dev/null`: `notify-send -a "Orion Recorder" "Recording started" "Recording screen..."`; else `notify-send -a "Orion Recorder" "Recording failed" "Could not start gpu-screen-recorder"`.

2. **Edit `services/Recorder.qml`**:
   - Add inside `PersistentProperties { id: props }`:
     - `property bool recordSystemAudio: true`
     - `property bool recordMic: false`
   - Expose aliases on `root`:
     - `property alias recordSystemAudio: props.recordSystemAudio`
     - `property alias recordMic: props.recordMic`
   - Update `start(extraArgs = [])`: accept either `list<string>` (e.g. `["--region"]` or `["-r"]`) or empty; build args for `Quickshell.shellPath("tools/orion-record.sh")`: `["--start"]`, plus `"--region"` if `extraArgs` contains `"-r"` or `"--region"`, plus `"--system-audio"` if `props.recordSystemAudio`, plus `"--mic"` if `props.recordMic`.
   - Use `Quickshell.shellPath("tools/orion-record.sh")` for start (`commandProc.exec(["bash", script, ...args])`), pause (`Quickshell.execDetached(["bash", script, "--pause"])`), and stop (`Quickshell.execDetached(["bash", script, "--stop"])`).

3. **Edit `modules/utilities/cards/Record.qml`**:
   - Simplify `SplitButton.menuItems` to 2 clean modes:
     - `Record fullscreen` (`Fullscreen`, `onClicked: Recorder.start()`)
     - `Record region` (`Region`, `onClicked: Recorder.start(["--region"])`)
   - Directly below `btnLayout` (and above `Loader { id: listOrControls }`), add a compact `RowLayout` visible when `!Recorder.running`:
     - `IconTextButton` (`Layout.fillWidth: true`, `isToggle: true`, `type: IconTextButton.Tonal`, `checked: Recorder.recordSystemAudio`, `icon: Recorder.recordSystemAudio ? "volume_up" : "volume_off"`, `text: Tr.tr("System audio")`, `onClicked: Recorder.recordSystemAudio = !Recorder.recordSystemAudio`)
     - `IconTextButton` (`Layout.fillWidth: true`, `isToggle: true`, `type: IconTextButton.Tonal`, `checked: Recorder.recordMic`, `icon: Recorder.recordMic ? "mic" : "mic_off"`, `text: Tr.tr("Microphone")`, `onClicked: Recorder.recordMic = !Recorder.recordMic`)

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0, including `bash -n` on `tools/orion-record.sh`).
- Stage ONLY `tools/orion-record.sh`, `services/Recorder.qml`, `modules/utilities/cards/Record.qml`.
- Commit with: `feat(recorder): add independent system audio and microphone toggles`
- Do NOT edit `docs/` and do NOT run `git push`.
