# Plan 053 — Fix Super+T / Super+Return Doing Nothing (Terminal Detection)

## Status
Implemented in `1e525ab6`. Kept (not reverted).

## Goal
`SUPER + T` and `SUPER + Return` must open the default terminal (`foot`, see plan 050).

## Root Cause
`hypr/hyprland.lua` picked the terminal at config load with:
```lua
local ok = os.execute("command -v " .. term .. " >/dev/null 2>&1")
```
Inside the Hyprland 0.57 Lua runtime `os.execute` does not work: it returns
`nil, "No child processes", 10`. The check never succeeded, so `pick_terminal()` fell through to `"xterm"`,
which is not installed. The keybinds were registered correctly (`hyprctl binds` lists them) but executed a
missing command, so nothing happened.

Introduced by `1cc6e0c1` (auto-detect terminal). Before that the terminal was hardcoded to `ghostty`, which
is why the keybind worked earlier.

## Files Touched
- `hypr/hyprland.lua` (symlinked from `~/.config/hypr/hyprland.lua`).

## Exact Changes
1. Replace the `os.execute` check with `in_path(name)`, which iterates `os.getenv("PATH")` and tests
   `io.open(dir .. "/" .. name, "r")`. `io.open` works inside the Hyprland Lua runtime.
2. `pick_terminal()` keeps the same preference order: `foot`, `ghostty`, `kitty`, `alacritty`, `wezterm`,
   `konsole`, `gnome-terminal`, `xterm`.

## Verification
- `hyprctl reload` followed by `hyprctl configerrors` (no output).
- Replicated the picker inside Hyprland with `hyprctl eval`: it resolves `foot`.
- `./tools/check-gates.sh` (exit 0, includes `luac -p`).
- Not verified by a real key press (no way to inject keys from the tooling). Manual check: press
  `SUPER + T` in a Hyprland session.

## Debugging Tips (for future work on this file)
- `hyprctl eval "..."` runs Lua in the compositor. Return values are not printed; write results to a file
  with `os.execute` from the Lua side (that call works for `echo`/`touch`, but it is the `command -v`
  lookups that fail).
- `terminal` is a local in the config file and is not visible from `hyprctl eval`.
- `hyprctl dispatch exec foot` is invalid in 0.57; use `hyprctl dispatch "hl.dsp.exec_cmd('foot')"`.
