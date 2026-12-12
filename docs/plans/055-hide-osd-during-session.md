# Plan 055: Hide Volume/Brightness OSD While Session Menu Is Open

## Goal
Prevent the volume/brightness OSD drawer from appearing next to the power/session menu when `screenState.session` is open.

## Files to Edit (2 files only)

1. `modules/osd/Wrapper.qml`
   - On `readonly property bool shouldBeActive` (currently line 18):
     Change:
     ```qml
     readonly property bool shouldBeActive: screenState.osd && Config.osd.enabled && !(screenState.utilities && Config.utilities.enabled)
     ```
     To:
     ```qml
     readonly property bool shouldBeActive: screenState.osd && Config.osd.enabled && !(screenState.utilities && Config.utilities.enabled) && !(screenState.session && Config.session.enabled)
     ```

2. `modules/drawers/Interactions.qml`
   - Line 139 (`if (panels.sidebar.offsetScale === 1)` branch):
     Change:
     ```qml
     const showOsd = inDrawerSidePanel(panels.osdWrapper, x, y);
     ```
     To:
     ```qml
     const showOsd = !screenState.session && inDrawerSidePanel(panels.osdWrapper, x, y);
     ```
   - Line 179 (`else` branch):
     Change:
     ```qml
     const showOsd = outOfSidebar && inDrawerSidePanel(panels.osdWrapper, x, y);
     ```
     To:
     ```qml
     const showOsd = !screenState.session && outOfSidebar && inDrawerSidePanel(panels.osdWrapper, x, y);
     ```

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `modules/osd/Wrapper.qml` and `modules/drawers/Interactions.qml`.
- Commit with: `fix(osd): hide volume and brightness osd while session menu is open`
- Do NOT edit `docs/` and do NOT run `git push`.
