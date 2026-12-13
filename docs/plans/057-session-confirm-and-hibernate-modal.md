# Plan 057: Session Confirmation Modal & Hibernate Readiness Diagnostic

## Goal
1. Every button in `modules/session/Content.qml` (`Log out`, `Shut down`, `Hibernate`, `Reboot`) opens a centered Orion confirmation modal instead of executing immediately.
2. For `Hibernate`, run an instant unprivileged readiness check first: if hibernation resume is NOT configured (missing `CanHibernate=yes`, `/sys/power/resume == 0:0` without `resume=`, or `mkinitcpio.conf` uses `udev` without `resume` hook), show a diagnostic modal explaining what is missing and the Arch setup steps (with Copy steps, Arch Wiki, Close, and Hibernate anyway).

## Files (4 files)

1. **Create `services/SessionModal.qml`** (`pragma Singleton`, `Singleton`):
   - Imports: `QtQuick`, `Quickshell`, `Quickshell.Io`, `Caelestia.Services`.
   - Properties: `bool open`, `string actionId`, `string title`, `string description`, `string icon`, `string confirmLabel`, `bool destructive`, `list<string> command`, `bool checkingHibernate`, `bool hibernateBlocked`, `bool canHibernate`, `bool hasResumeParam`, `bool hasResumeHook`, `string swapDevice`, `string guideSteps`, `bool copied`.
   - `function requestAction(actionId: string, title: string, description: string, icon: string, confirmLabel: string, destructive: bool, command: list<string>): void`:
     Sets all fields, resets `hibernateBlocked = false`, `copied = false`, `open = true`. If `actionId === "hibernate"`, sets `checkingHibernate = true` and starts `Process { id: hibernateCheck }` running `sh -c`:
     - Line 1 `CAN=`: `busctl call org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager CanHibernate 2>/dev/null | grep -q '"yes"' && echo 1 || echo 0`
     - Line 2 `RESUME=`: `(grep -vq '^0:0$' /sys/power/resume 2>/dev/null || grep -qw 'resume=[^ ]*' /proc/cmdline 2>/dev/null) && echo 1 || echo 0`
     - Line 3 `HOOK=`: `([ ! -f /etc/mkinitcpio.conf ] || grep -E '^HOOKS=' /etc/mkinitcpio.conf | grep -qE '\b(resume|systemd)\b') && echo 1 || echo 0`
     - Line 4 `SWAP=`: `swapon --show=NAME --noheadings 2>/dev/null | grep -v zram | head -n1`
     Use `StdioCollector` on `stdout` (`onStreamFinished`) to parse the 4 lines:
     `canHibernate`, `hasResumeParam`, `hasResumeHook`, `swapDevice`.
     `hibernateBlocked = !(canHibernate && hasResumeParam && hasResumeHook)`.
     Build `guideSteps` referencing `swapDevice || "/dev/<your-swap-partition>"` with the 3 concise Arch steps (1. add `resume` hook in `/etc/mkinitcpio.conf` & `sudo mkinitcpio -P`, 2. add `resume=<swap>` to bootloader kernel params, 3. reboot). Set `checkingHibernate = false`.
   - `function confirm(): void`: calls `if (!SessionManager.exec(command)) Quickshell.execDetached(command); close();`.
   - `function close(): void`: `open = false; checkingHibernate = false; hibernateBlocked = false; copied = false;`.
   - `function copyGuide(): void`: `Quickshell.execDetached(["wl-copy", guideSteps]); copied = true;`.
   - `function openArchWiki(): void`: `Quickshell.execDetached(["xdg-open", "https://wiki.archlinux.org/title/Power_management/Suspend_and_hibernate#Hibernation"]);`.

2. **Create `modules/session/ConfirmModal.qml`**:
   - Root `Loader { active: SessionModal.open; sourceComponent: StyledWindow { ... } }`.
   - `StyledWindow`: `name: "session-confirm"`, `screen: Quickshell.screens.find(s => s.name === Hypr.focusedMonitor?.name) ?? Quickshell.screens[0]`, `WlrLayershell.layer: WlrLayer.Overlay`, `WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive`, `exclusionMode: ExclusionMode.Ignore`, `anchors { top: true; bottom: true; left: true; right: true }`.
   - Dimmed backdrop `Rectangle` (`Qt.alpha(Colours.palette.m3scrim, 0.55)`) with `MouseArea { onClicked: SessionModal.close() }`.
   - Centered `StyledRect` card (`width: SessionModal.hibernateBlocked ? 520 : 400`, `implicitHeight: cardCol.implicitHeight + Tokens.padding.extraLarge * 2`, `radius: Tokens.rounding.extraLarge`, `color: Colours.tPalette.m3surfaceContainer`, `border.width: 1`, `border.color: Colours.palette.m3outlineVariant`, `focus: true`).
   - `Keys.onEscapePressed: SessionModal.close()`, `Keys.onReturnPressed` / `Keys.onEnterPressed`: confirm only when `!SessionModal.hibernateBlocked && !SessionModal.checkingHibernate`.
   - Header: circular icon badge (`MaterialIcon`) + title + description (when `hibernateBlocked`, show warning icon `"warning"` and title `qsTr("Hibernation is not configured")`).
   - When `SessionModal.hibernateBlocked`:
     - Status checklist card (`StyledRect`, `Colours.tPalette.m3surfaceContainerHigh`, `radius: Tokens.rounding.large`) showing 3 rows with `check_circle` (primary/green) or `cancel` (error) for: Swap & kernel (`canHibernate`), Kernel `resume=` (`hasResumeParam`), Initramfs hook (`hasResumeHook`).
     - Steps card (`StyledRect`) showing `SessionModal.guideSteps` (`wrapMode: Text.WordWrap`).
     - Footer buttons: `IconTextButton` (`content_copy`, `SessionModal.copied ? qsTr("Copied") : qsTr("Copy steps")`, `TextButton.Tonal`), `IconTextButton` (`open_in_new`, `qsTr("Arch Wiki")`, `TextButton.Text`), spacer, `TextButton` (`qsTr("Hibernate anyway")`, `TextButton.Text`, `onClicked: SessionModal.confirm()`), `TextButton` (`qsTr("Close")`, `TextButton.Filled`, `onClicked: SessionModal.close()`).
   - Otherwise (normal confirmation):
     - Footer buttons (right-aligned): `TextButton` (`qsTr("Cancel")`, `TextButton.Tonal`, `onClicked: SessionModal.close()`), `IconTextButton` (`icon: SessionModal.icon`, `text: SessionModal.confirmLabel`, `type: TextButton.Filled`, if `SessionModal.destructive` set `inactiveColour: Colours.palette.m3error`, `inactiveOnColour: Colours.palette.m3onError`, `onClicked: SessionModal.confirm()`).

3. **Edit `modules/session/Content.qml`**:
   - Add `actionId`, `modalTitle`, `modalDescription`, `confirmLabel`, `destructive` properties to `SessionButton` and pass them on `logout`, `shutdown`, `hibernate`, `reboot`.
   - Change `SessionButton.exec()` to close `root.screenState.session = false` and call `SessionModal.requestAction(...)`.

4. **Edit `shell.qml`**:
   - Import `"modules/session" as Session` and instantiate `Session.ConfirmModal {}` right after `Drawers {}`.

## Verification & Commit
- Run `./tools/check-gates.sh` (must exit 0).
- Stage ONLY `services/SessionModal.qml`, `modules/session/ConfirmModal.qml`, `modules/session/Content.qml`, `shell.qml`.
- Commit with: `feat(session): add confirmation modal and hibernate readiness check`
- Do NOT edit `docs/` and do NOT run `git push`.
