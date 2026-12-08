# Plan 011: Hidden Drawer Taskbar Exit Button & Disable Workspace-Click Entry

## Goal
Prevent entering special/hidden workspaces by clicking the active workspace pill in the taskbar, and display a clear circular exit button directly below the workspaces indicator whenever a special workspace (e.g., Orion hidden drawer `special:hidden-<ws>`) is active so the user can always exit with one click.

## Scope (4 files)
1. `services/Hypr.qml`
2. `modules/bar/components/workspaces/Workspaces.qml`
3. `modules/bar/components/workspaces/SpecialWorkspaces.qml`
4. `modules/bar/Bar.qml`

## Exact Changes

### 1. `services/Hypr.qml`
- Add `function closeSpecial(screen: ShellScreen): void`:
  - `const specialName = monitorFor(screen)?.lastIpcObject.specialWorkspace?.name ?? "";`
  - `if (specialName) toggleSpecial(trimWsName(specialName));`

### 2. `modules/bar/components/workspaces/Workspaces.qml`
- In `MouseArea.onClicked` (around lines 178–181): keep `if (Hypr.activeWsId !== ws) Hypr.focusWorkspace(ws);` and remove the `else Hypr.toggleSpecial("special");` branch so clicking the active workspace pill does not open a special workspace.

### 3. `modules/bar/components/workspaces/SpecialWorkspaces.qml`
- In `MouseArea.onClicked` `else` branch (line 230): replace `Hypr.toggleSpecial("special");` with `const activeName = root.monitor?.lastIpcObject.specialWorkspace?.name ?? ""; if (activeName) Hypr.toggleSpecial(Hypr.trimWsName(activeName));`.

### 4. `modules/bar/Bar.qml`
- In `DelegateChoice { roleValue: "workspaces" }` inside `EntryWrapper`:
  - Wrap `Workspaces` and a new exit button in a `ColumnLayout { id: wsCol; spacing: exitHiddenBtn.visible ? Tokens.spacing.small : 0; readonly property bool onSpecial: (Hypr.monitorFor(root.screen)?.lastIpcObject.specialWorkspace?.name ?? "") !== "" && !root.fullscreen }`.
  - Keep `Workspaces { Layout.alignment: Qt.AlignHCenter; objectName: "taskbarWorkspaces"; screen: root.screen; fullscreen: root.fullscreen }`.
  - Add `StyledRect { id: exitHiddenBtn; Layout.alignment: Qt.AlignHCenter; implicitWidth: Tokens.sizes.bar.innerWidth; implicitHeight: wsCol.onSpecial ? Tokens.sizes.bar.innerWidth : 0; radius: Tokens.rounding.full; color: Colours.palette.m3tertiary; opacity: wsCol.onSpecial ? 1 : 0; visible: opacity > 0; clip: true }` with `Behavior on implicitHeight { Anim {} }`, `Behavior on opacity { Anim { type: Anim.DefaultEffects } }`, `StateLayer { color: Colours.palette.m3onTertiary; onClicked: Hypr.closeSpecial(root.screen) }`, and `MaterialIcon { anchors.centerIn: parent; text: "close"; color: Colours.palette.m3onTertiary; fontStyle: Tokens.font.icon.medium }`.

## Verification
- Run `./tools/check-gates.sh` (must exit 0).
- Commit with `feat(bar): disable workspace-click special toggle and add hidden drawer exit button`.
