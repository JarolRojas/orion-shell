# Plan 081: Fix Screen Recorder Dying After 3 Seconds Due to SIGPIPE

## Root Cause
`services/Recorder.qml` invokes `commandProc.exec(["caelestia", "record", ...])` directly through `Quickshell.Io.Process`. `caelestia record` spawns `gpu-screen-recorder` (`start_new_session=True`) without redirecting `stdout`/`stderr`, so `gpu-screen-recorder` inherits `commandProc`'s pipe. When `caelestia record` exits after 1 second, `Quickshell.Io.Process` closes the pipe; ~2–3 seconds later `gpu-screen-recorder` writes its periodic `gsr info: update fps:` status line to the closed pipe and is immediately killed by `SIGPIPE`.

Additionally, when stopping, `caelestia record` blocks on `notify --action=...` waiting for the user to click or dismiss the notification; running stop detached with `/dev/null` redirection avoids leaving `commandProc` stuck busy.

## File to Edit (1 file only)

1. `services/Recorder.qml`
   - In `checkProc.onExited`:
     - Start branch (`!running && root.needsStart`):
       Change:
       ```qml
       commandProc.exec(["caelestia", "record", ...root.startArgs]);
       ```
       To:
       ```qml
       commandProc.exec(["sh", "-c", "exec caelestia record \"$@\" </dev/null >/dev/null 2>&1", "_", ...root.startArgs]);
       ```
     - Pause branch (`running && root.needsPause`):
       Change:
       ```qml
       commandProc.exec(["caelestia", "record", "-p"]);
       ```
       To:
       ```qml
       Quickshell.execDetached(["sh", "-c", "exec caelestia record -p </dev/null >/dev/null 2>&1"]);
       ```
     - Stop branch (`running && root.needsStop`):
       Change:
       ```qml
       commandProc.exec(["caelestia", "record"]);
       ```
       To:
       ```qml
       Quickshell.execDetached(["sh", "-c", "exec caelestia record </dev/null >/dev/null 2>&1"]);
       ```

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `services/Recorder.qml`.
- Commit with: `fix(recorder): redirect stdio to /dev/null so gpu-screen-recorder never dies from SIGPIPE`
- Do NOT edit `docs/` and do NOT run `git push`.
