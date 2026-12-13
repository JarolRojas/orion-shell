# Plan 058: Fix Missing Import and Layout in Session ConfirmModal

## Goal
Fix `modules/session/ConfirmModal.qml` so Quickshell loads cleanly with zero errors/warnings and the modal footer buttons align neatly.

## File to Edit (1 file only)

1. `modules/session/ConfirmModal.qml`
   - Add `import QtQuick.Layouts` and `import qs.components.containers` to imports.
   - Header `Row`: replace `anchors.verticalCenter: iconBadge.verticalCenter` on the text `Column` with `anchors.verticalCenter: parent.verticalCenter` (avoids Qt Quick sibling-anchor warning inside `Row`).
   - Header `MaterialIcon` (line 84): change `font: Tokens.font.icon.builders.large.build()` to `fontStyle: Tokens.font.icon.large`.
   - Hibernate footer (lines 163–194): replace `Row` with `RowLayout`, keeping `width: parent.width`, `visible: SessionModal.hibernateBlocked`, `spacing: Tokens.spacing.small`, and replace the spacer `Item` with `Item { Layout.fillWidth: true }`.
   - Normal confirmation footer (lines 196–222): replace `Row` with `RowLayout`, keeping `width: parent.width`, `visible: !SessionModal.hibernateBlocked`, `spacing: Tokens.spacing.small`, and replace the spacer `Item` with `Item { Layout.fillWidth: true }`.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `modules/session/ConfirmModal.qml`.
- Commit with: `fix(session): import containers and fix confirm modal layout`
- Do NOT edit `docs/` and do NOT run `git push`.
