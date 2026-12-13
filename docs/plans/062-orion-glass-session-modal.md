# Plan 062: Match Orion Glass Transparency & Blur on Session ConfirmModal

## Goal
Make `modules/session/ConfirmModal.qml` match the exact Orion Shell translucent glass aesthetic (`Colours.tPalette.m3surface` + Hyprland Kawase blur ONLY on the modal card, NOT blurring the fullscreen desktop).

## How Hyprland Blur Works Here
`hypr/hyprland.lua` has `caelestia-blur` (`match = { namespace = "^caelestia-.*$" }, blur = true, ignore_alpha = 0.15`).
- If the fullscreen scrim has `alpha <= 0.12` (below `0.15`), Hyprland does NOT blur the desktop behind the scrim.
- Meanwhile, the modal card uses `Colours.tPalette.m3surface` (whose alpha is controlled by Orion's global transparency setting and is > 0.15), so Hyprland applies the exact same frosted glass blur to the card as the bar, launcher, dashboard, and popouts.

## Files to Edit (2 files only)

1. `hypr/hyprland.lua`
   - Remove the `caelestia-session-confirm-noblur` `hl.layer_rule` block so `caelestia-session-confirm` uses `caelestia-blur` (`blur = true, ignore_alpha = 0.15`).

2. `modules/session/ConfirmModal.qml`
   - Fullscreen backdrop scrim `Rectangle`: change `Qt.alpha(Colours.palette.m3scrim, 0.36)` to `Qt.alpha(Colours.palette.m3scrim, 0.12)` (below `ignore_alpha = 0.15` so the desktop stays crisp with zero fullscreen blur).
   - Modal card `StyledRect`:
     - `color: Colours.tPalette.m3surface` (exact same translucent surface token as `ContentWindow.qml` and all Orion drawers/popouts).
     - `border.width: 1`
     - `border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.25)`
   - Steps box inside Hibernate diagnostic:
     - `color: Colours.tPalette.m3surfaceContainer` (matches Orion's translucent inner layer palette instead of opaque `m3surfaceContainerHigh`).
     - `border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.2)`
   - Keep the existing clean layouts (centered `360px` normal confirmation with equal-width buttons; `480px` Hibernate diagnostic with 3 `StatusChip` pills with icons, inline `Wiki`/`Copy`, and 2-button footer with zero overflow).

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `hypr/hyprland.lua` and `modules/session/ConfirmModal.qml`.
- Commit with: `style(session): match orion glass transparency and card-only blur on confirm modal`
- Do NOT edit `docs/` and do NOT run `git push`.
