# Plan 045 — Fix Super+Shift+V Auto-Close Outside Taskbar & Widen Clipboard Popout

## Goal
1. Fix the bug where opening Clipboard via `Super + Shift + V` (`shortcutOpen === true`) immediately closed whenever the cursor was not over the taskbar, caused by `Interactions.qml` line 261 clearing `popouts.hasCurrent = false` on mouse movement outside `inBarArea`/`popoutsWrapper`.
2. Make `ClipboardPopout.qml` wider (`540px`) with larger `112x70` image thumbnails for comfortable reading.

## Files to Edit
1. `modules/drawers/Interactions.qml`
2. `modules/bar/popouts/ClipboardPopout.qml`

## Exact Changes

### 1. `modules/drawers/Interactions.qml`
Around line 261 inside `onPositionChanged`:
Change:
```qml
        } else if ((!popouts.currentName.startsWith("traymenu") || ((popouts.current as StackView)?.depth ?? 0) <= 1) && !inBarSidePanel(panels.popoutsWrapper, x, y)) {
            popouts.hasCurrent = false;
            bar.closeTray();
        }
```
to:
```qml
        } else if (!(popouts.currentName === "clipboard" && popouts.shortcutOpen) && (!popouts.currentName.startsWith("traymenu") || ((popouts.current as StackView)?.depth ?? 0) <= 1) && !inBarSidePanel(panels.popoutsWrapper, x, y)) {
            popouts.hasCurrent = false;
            bar.closeTray();
        }
```

### 2. `modules/bar/popouts/ClipboardPopout.qml`
- Line 54: change `implicitWidth: 420` -> `implicitWidth: 540`.
- Lines 195–199 and 214–215 (image thumbnail `Loader`, `StyledClippingRect`, and fallback `StyledRect`): change `84` -> `112` and `56` -> `70`.

## Verification
- Run `./tools/check-gates.sh` (exit 0).
- Commit only `modules/drawers/Interactions.qml` and `modules/bar/popouts/ClipboardPopout.qml` with Conventional Commit:
  `fix(clipboard): keep shortcut popout open outside taskbar and widen layout`
