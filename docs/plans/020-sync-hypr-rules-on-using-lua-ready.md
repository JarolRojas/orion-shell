# Plan 020: Re-Apply Saved Hyprland Gaps, Blur, and Borders When `Hypr.usingLua` Becomes Ready

## Root Cause
On cold boot, `OrionConfig.onCompleted` / `onLoaded` and `Colours.onCompleted` fire while `Hypr.usingLua` is still `false` (before Quickshell finishes querying Hyprland IPC), so initial `eval hl.config(...)` / `hl.layer_rule(...)` calls fall back to non-Lua `keyword` syntax and saved gaps (`3 / 6`), blur rules, and border colours do not take effect until a manual reload.

## Scope (2 files)
1. `services/OrionConfig.qml`
2. `services/Colours.qml`

## Exact Changes

### 1. `services/OrionConfig.qml`
- Inside `Connections { target: Hypr }` (around line 198), add:
  ```qml
  function onUsingLuaChanged(): void {
      root.applyHyprGaps();
  }
  ```

### 2. `services/Colours.qml`
- Inside `Connections { target: Hypr }` (around line 234), add:
  ```qml
  function onUsingLuaChanged(): void {
      root.reloadHyprRules();
      root.syncHyprBorders();
  }
  ```

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `fix(hypr): re-apply saved gaps, blur, and borders when Hypr.usingLua initializes`.
