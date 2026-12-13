# Plan 078: Disable Mouse Wheel Capture on Nexus SliderRow

## Goal
Prevent mouse wheel / touchpad scrolling from accidentally modifying sliders in Nexus (`SliderRow.qml`) so scrolling down any settings page passes smoothly to the page scroll view.

## File to Edit (1 file only)

1. `modules/nexus/common/SliderRow.qml`
   - Remove the `CustomMouseArea` wrapper and its `onWheel` handler around `StyledSlider` (lines 63–86).
   - Place `StyledSlider` directly inside the `ColumnLayout` with:
     - `Layout.fillWidth: true`
     - `implicitHeight: Tokens.padding.medium * 2`
     - `radius: Tokens.rounding.small`
     - `value: root.value`
     - `enabled: root.enabled`
     - `onInteraction: v => root.moved(v)`

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `modules/nexus/common/SliderRow.qml`.
- Commit with: `fix(nexus): disable wheel adjustment on SliderRow so page scrolling never alters settings`
- Do NOT edit `docs/` and do NOT run `git push`.
