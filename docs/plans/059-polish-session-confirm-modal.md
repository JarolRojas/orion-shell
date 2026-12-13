# Plan 059: Polish Session ConfirmModal Design, Remove Fullscreen Blur & Fix Button Overflow

## Goal
1. Disable heavy fullscreen Hyprland blur on `caelestia-session-confirm` so the desktop stays crisp behind a light scrim.
2. Redesign `modules/session/ConfirmModal.qml` to a clean, minimalist macOS/Orion style with zero button overflow:
   - Normal confirmation (`Log out`, `Shut down`, `Reboot`, ready `Hibernate`): centered vertical card (`width: 360`), centered soft-tinted icon badge (`56x56`), bold title, muted subtitle, and two equal-width full-row buttons (`Cancel` + action button).
   - Hibernate diagnostic (`hibernateBlocked`): sleek `480px` card with compact inline status chips (3 pills in a row), a clean steps panel with an inline `Copy` button + `Arch Wiki` button in its header bar, and a clean 2-button bottom footer (`Hibernate anyway` + `Close`) that never overflows.

## Files to Edit (2 files only)

1. `hypr/hyprland.lua`
   - Right after `caelestia-area-picker-noblur`, add:
     ```lua
     hl.layer_rule({
         name = "caelestia-session-confirm-noblur",
         match = { namespace = "^caelestia-session-confirm$" },
         blur = false,
     })
     ```

2. `modules/session/ConfirmModal.qml`
   - Backdrop scrim: reduce opacity from `0.55` to `0.36` (`Qt.alpha(Colours.palette.m3scrim, 0.36)`).
   - Card `StyledRect`:
     - `width: SessionModal.hibernateBlocked ? 480 : 360`
     - `radius: Tokens.rounding.extraLarge`
     - `color: Colours.palette.m3surfaceContainer` (crisp opaque/solid card since fullscreen blur is off, or `Qt.alpha(Colours.palette.m3surfaceContainer, 0.96)`)
     - `border.width: 1`, `border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.5)`
   - **Normal confirmation layout** (`visible: !SessionModal.hibernateBlocked`):
     - Centered `ColumnLayout` (`spacing: Tokens.spacing.medium`):
       - Centered `56x56` circular icon badge (`color: SessionModal.destructive ? Qt.alpha(Colours.palette.m3error, 0.16) : Qt.alpha(Colours.palette.m3primary, 0.16)`, `MaterialIcon` `fontStyle: Tokens.font.icon.large` in `m3error` or `m3primary`).
       - Centered bold title (`Tokens.font.body.builders.large.size(16).weight(Font.DemiBold).build()`).
       - Centered muted description (`horizontalAlignment: Text.AlignHCenter`, `wrapMode: Text.WordWrap`, `color: Colours.palette.m3onSurfaceVariant`).
       - Bottom `RowLayout` (`Layout.fillWidth: true`, `Layout.topMargin: Tokens.spacing.small`, `spacing: Tokens.spacing.small`):
         - `TextButton` (`qsTr("Cancel")`, `TextButton.Tonal`, `Layout.fillWidth: true`, `implicitHeight: 40`, `onClicked: SessionModal.close()`)
         - `IconTextButton` (`icon: SessionModal.icon`, `text: SessionModal.confirmLabel`, `type: TextButton.Filled`, `Layout.fillWidth: true`, `implicitHeight: 40`, `inactiveColour: SessionModal.destructive ? Colours.palette.m3error : Colours.palette.m3primary`, `inactiveOnColour: SessionModal.destructive ? Colours.palette.m3onError : Colours.palette.m3onPrimary`, `onClicked: SessionModal.confirm()`)
   - **Hibernate diagnostic layout** (`visible: SessionModal.hibernateBlocked`):
     - Header `RowLayout` (`spacing: Tokens.spacing.medium`): `44x44` circular badge (`Qt.alpha(Colours.palette.m3error, 0.16)` with `"warning"` in `m3error`) + `ColumnLayout` (`Layout.fillWidth: true`, `spacing: 2`) with bold title (`size(15).weight(Font.DemiBold)`) and concise muted subtitle.
     - Compact 3-chip status `RowLayout` (`Layout.fillWidth: true`, `spacing: Tokens.spacing.small`): 3 `StatusChip` pills (`Layout.fillWidth: true`, `radius: Tokens.rounding.large`, tinted subtly with `m3primary` at `0.12` when ok or `m3error` at `0.12` when failed) for `"Swap"`, `"Kernel resume"`, `"Initramfs hook"`.
     - Steps box (`StyledRect`, `Layout.fillWidth: true`, `color: Colours.palette.m3surfaceContainerHigh`, `radius: Tokens.rounding.large`, `border.width: 1`, `border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.35)`):
       - Top mini-bar `RowLayout` inside steps box: label `qsTr("Arch Linux setup")` (muted small text) + `Item { Layout.fillWidth: true }` + compact `IconTextButton` (`open_in_new`, `qsTr("Wiki")`, `TextButton.Text`) + compact `IconTextButton` (`content_copy`, `SessionModal.copied ? qsTr("Copied") : qsTr("Copy")`, `TextButton.Tonal`).
       - `StyledText` below with `SessionModal.guideSteps` (`wrapMode: Text.WordWrap`, `color: Colours.palette.m3onSurface`).
     - Clean 2-button footer `RowLayout` (`Layout.fillWidth: true`, `spacing: Tokens.spacing.small`):
       - `TextButton` (`qsTr("Hibernate anyway")`, `TextButton.Text`, `onClicked: SessionModal.confirm()`)
       - `Item { Layout.fillWidth: true }`
       - `TextButton` (`qsTr("Close")`, `TextButton.Filled`, `implicitWidth: 110`, `implicitHeight: 38`, `onClicked: SessionModal.close()`)

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `hypr/hyprland.lua` and `modules/session/ConfirmModal.qml`.
- Commit with: `style(session): refine confirm modal design, remove fullscreen blur, and fix button overflow`
- Do NOT edit `docs/` and do NOT run `git push`.
