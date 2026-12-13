# Plan 061: Fix Badge Implicit Size in Layout & Add Icons to StatusChip

## Goal
Ensure the icon badges in `modules/session/ConfirmModal.qml` reserve their full size inside `ColumnLayout`/`RowLayout` (`implicitWidth`/`implicitHeight`) and add crisp check/cancel icons inside `StatusChip`.

## File to Edit (1 file only)

1. `modules/session/ConfirmModal.qml`
   - Normal confirmation badge (lines 76–82): change `width: 56` / `height: 56` to `implicitWidth: 56` / `implicitHeight: 56`.
   - Hibernate diagnostic badge (lines 145–150): change `width: 44` / `height: 44` to `implicitWidth: 44` / `implicitHeight: 44` (and `Layout.alignment: Qt.AlignTop`).
   - `StatusChip` (lines 289–303): replace the centered `StyledText` with a centered `Row { anchors.centerIn: parent; spacing: 4; MaterialIcon { anchors.verticalCenter: parent.verticalCenter; text: chip.ok ? "check_circle" : "cancel"; color: chip.ok ? Colours.palette.m3primary : Colours.palette.m3error; fontStyle: Tokens.font.icon.small } StyledText { anchors.verticalCenter: parent.verticalCenter; text: chip.label; color: chip.ok ? Colours.palette.m3primary : Colours.palette.m3error; font: Tokens.font.body.builders.small.weight(Font.Medium).build() } }` (add `id: chip` on `StatusChip`).

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `modules/session/ConfirmModal.qml`.
- Commit with: `fix(session): set implicit badge size in layouts and add status chip icons`
- Do NOT edit `docs/` and do NOT run `git push`.
