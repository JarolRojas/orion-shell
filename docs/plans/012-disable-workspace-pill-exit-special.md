# Plan 012: Exit Hidden Drawer Only via Keyboard or Taskbar Exit Button

## Goal
Ensure clicking or scrolling on the workspace pill while inside a special workspace/hidden drawer does NOT close it; exiting happens strictly via keyboard (`Super+Shift+H`) or the dedicated circular exit button below the workspaces pill.

## Scope (2 files)
1. `modules/bar/components/workspaces/SpecialWorkspaces.qml`
2. `modules/bar/Bar.qml`

## Exact Changes

### 1. `modules/bar/components/workspaces/SpecialWorkspaces.qml`
- In `MouseArea.onClicked` (around lines 220–233): remove the `Hypr.toggleSpecial(...)` calls so clicking on the workspace pill never exits or toggles the active special workspace (leave only drag scrolling or simply remove `onClicked` entirely).

### 2. `modules/bar/Bar.qml`
- In `handleWheel` (around lines 80–87): when `specialWs?.length > 0`, simply `return;` instead of calling `toggle_special`, so wheel scrolling on the workspaces pill also does not exit the hidden drawer.

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `fix(bar): prevent exiting hidden drawer via workspace pill`.
