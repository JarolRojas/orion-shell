# Plan 030: Focus & Raise Active Media Player Window When Clicking Player Button

## Goal
Make the left half of the Media player `SplitButton` (showing the active app icon & name) clickable so it focuses that app's Hyprland window, brings it on top of other floating windows if floating, and closes the dashboard—while keeping the right chevron dropdown strictly for switching players.

## Scope (3 files)
1. `services/Hypr.qml`
2. `modules/dashboard/Media.qml`
3. `modules/dashboard/media/LyricsAndSelector.qml`

## Exact Changes

### 1. `services/Hypr.qml`
- Add `function focusWindow(address: string, bringToTop: bool): void`:
  - If `!address` return.
  - `dispatch(usingLua ? `hl.dsp.focus({ window = "address:${address}" })` : `focuswindow address:${address}`);`
  - If `bringToTop`: `dispatch(usingLua ? "hl.dsp.window.bring_to_top()" : "bringactivetotop");`
- Add `function focusPlayer(desktopEntry: string, identity: string, displayName: string): bool`:
  - Collect unique non-empty lowercase strings from `[desktopEntry, identity, displayName]` (stripping trailing `.desktop`).
  - If none, return `false`.
  - Search `toplevels.values` with valid `lastIpcObject?.address`:
    - First pass: exact match of `(ipc.class ?? "").toLowerCase()` or `(ipc.initialClass ?? "").toLowerCase()` against any key.
    - Second pass: substring match (`cls && (cls.includes(k) || k.includes(cls))` or `initCls && (initCls.includes(k) || k.includes(initCls))`).
  - If matched: call `focusWindow(ipc.address, Boolean(ipc.floating))` and return `true`; else return `false`.

### 2. `modules/dashboard/Media.qml`
- Pass `screenState: root.screenState` to `LyricsAndSelector { ... }`.

### 3. `modules/dashboard/media/LyricsAndSelector.qml`
- Add `id: root` and `required property ScreenState screenState` on the root `Item`.
- On `SplitButton`:
  - Remove `stateLayer.disabled: true` (replace with `stateLayer.disabled: !Players.active`).
  - Add `stateLayer.onClicked:` handler:
    ```qml
    stateLayer.onClicked: {
        const p = Players.active;
        if (!p)
            return;
        const focused = Hypr.focusPlayer(p.desktopEntry ?? "", p.identity ?? "", Players.getIdentity(p));
        if (!focused && p.canRaise)
            p.raise();
        root.screenState.dashboard = false;
    }
    ```

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(media): focus and raise active player window on SplitButton click`.
