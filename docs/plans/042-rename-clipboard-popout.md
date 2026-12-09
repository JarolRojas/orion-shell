# Plan 042 — Rename Clipboard Popout to ClipboardPopout to Avoid Singleton Name Collision

## Goal
Resolve QML error `Composite Singleton Type Clipboard is not creatable` caused by `modules/bar/popouts/Clipboard.qml` sharing the same name as `services/Clipboard.qml` (`pragma Singleton`), matching the `AudioPopout.qml` convention.

## Files to Rename / Edit
1. Rename `modules/bar/popouts/Clipboard.qml` -> `modules/bar/popouts/ClipboardPopout.qml` (`git mv`)
2. Edit `modules/bar/popouts/Content.qml`: change `sourceComponent: Clipboard {` to `sourceComponent: ClipboardPopout {`

## Verification
- Run `./tools/check-gates.sh` (exit 0).
- Commit only the rename + `modules/bar/popouts/Content.qml` with Conventional Commit:
  `fix(clipboard): rename popout to ClipboardPopout to avoid singleton collision`
