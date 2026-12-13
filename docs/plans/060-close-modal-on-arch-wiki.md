# Plan 060: Close Session Modal When Opening Arch Wiki

## Goal
Automatically close the session modal when the user clicks the Arch Wiki button so the browser window is immediately visible.

## File to Edit (1 file only)

1. `services/SessionModal.qml`
   - In `function openArchWiki(): void`, add `close();` right after `Quickshell.execDetached(...)`.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `services/SessionModal.qml`.
- Commit with: `fix(session): close modal when opening arch wiki`
- Do NOT edit `docs/` and do NOT run `git push`.
