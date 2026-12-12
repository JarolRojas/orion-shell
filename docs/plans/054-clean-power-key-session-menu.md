# Plan 054 — Clean Power-Key Session Menu (Zero System Files / Zero Extra Packages)

## Goal
Make a short press of the physical laptop power button open (and a second deliberate press close) the Orion session menu, without installing extra packages or creating root files in `/etc/systemd/logind.conf.d/`.

## Files to Edit
1. `modules/ServiceLoader.qml`
2. `modules/Shortcuts.qml`
3. `hypr/hyprland.lua`

## Exact Changes

### 1. `modules/ServiceLoader.qml`
- Add `import Quickshell.Io`.
- Inside `Scope`, add a `Process` that holds a user-level `systemd-inhibit` lock on `handle-power-key` for the lifetime of Orion Shell:
  ```qml
  Process {
      id: powerKeyInhibitor

      running: true
      command: [
          "systemd-inhibit",
          "--what=handle-power-key",
          "--who=Orion Shell",
          "--why=Open Orion session menu on power key",
          "--mode=block",
          "sleep",
          "infinity"
      ]
  }
  ```

### 2. `modules/Shortcuts.qml`
- Inside `IpcHandler { target: "drawers" }`, add a `400ms` debounce timestamp (`property double lastPowerToggleMs: 0` on `root` or inside the handler) and a new IPC method:
  ```qml
  function toggleDebounced(drawer: string): void {
      const now = Date.now();
      if (now - root.lastDebouncedToggleMs < 400)
          return;
      root.lastDebouncedToggleMs = now;
      toggle(drawer);
  }
  ```
  (Declare `property double lastDebouncedToggleMs: 0` on `Scope { id: root }`.)
  This prevents duplicate ACPI/HID hardware events (`Power Button` + `Intel HID`) from opening and immediately closing the session menu on a single press, while still letting a deliberate second press close it.

### 3. `hypr/hyprland.lua`
- Right below the `Super + Escape` bind (`hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("qs -c caelestia ipc call drawers toggle session"))`), add:
  ```lua
  hl.bind("XF86PowerOff", hl.dsp.exec_cmd("qs -c caelestia ipc call drawers toggleDebounced session"), { locked = true })
  ```

## Verification
- Run `./tools/check-gates.sh` (exit 0).
- Commit only `modules/ServiceLoader.qml`, `modules/Shortcuts.qml`, and `hypr/hyprland.lua` with Conventional Commit:
  `feat(session): handle power key via user systemd-inhibit and debounced toggle`
