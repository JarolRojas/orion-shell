# Plan 079: Support Horizontal Scroll Only on Nexus SliderRow

## Goal
Allow adjusting Nexus `SliderRow` sliders with horizontal scrolling (two-finger horizontal touchpad swipe or horizontal wheel) while ignoring vertical scrolling completely so scrolling down a page never alters sliders.

## File to Edit (1 file only)

1. `modules/nexus/common/SliderRow.qml`
   - Inside `StyledSlider`, add a `WheelHandler`:
     ```qml
     WheelHandler {
         acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
         onWheel: event => {
             const dx = event.angleDelta.x;
             const dy = event.angleDelta.y;
             if (dx === 0 || Math.abs(dx) <= Math.abs(dy)) {
                 event.accepted = false;
                 return;
             }
             event.accepted = true;
             const delta = (dx / 120) * GlobalConfig.services.audioIncrement;
             root.moved(Math.max(0, Math.min(1, root.value + delta)));
         }
     }
     ```
   - Note: `event.accepted = false` when vertical dominates ensures vertical scrolling passes cleanly to the parent Nexus page scroll view, while proportional `dx / 120` makes touchpad horizontal swipes silky smooth instead of jumping abruptly.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `modules/nexus/common/SliderRow.qml`.
- Commit with: `feat(nexus): allow horizontal-only scroll adjustment on SliderRow`
- Do NOT edit `docs/` and do NOT run `git push`.
