pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Services

Singleton {
    id: root

    property bool open: false
    property string actionId: ""
    property string title: ""
    property string description: ""
    property string icon: ""
    property string confirmLabel: ""
    property bool destructive: false
    property list<string> command: []
    property bool checkingHibernate: false
    property bool hibernateBlocked: false
    property bool canHibernate: false
    property bool hasResumeParam: false
    property bool hasResumeHook: false
    property string swapDevice: ""
    property string guideSteps: ""
    property bool copied: false

    function requestAction(actionId: string, title: string, description: string, icon: string, confirmLabel: string, destructive: bool, command: list<string>): void {
        root.actionId = actionId;
        root.title = title;
        root.description = description;
        root.icon = icon;
        root.confirmLabel = confirmLabel;
        root.destructive = destructive;
        root.command = command;
        root.hibernateBlocked = false;
        root.copied = false;
        root.open = true;

        if (actionId === "hibernate") {
            root.checkingHibernate = true;
            hibernateCheck.running = true;
        }
    }

    function confirm(): void {
        if (!SessionManager.exec(command))
            Quickshell.execDetached(command);
        close();
    }

    function close(): void {
        open = false;
        checkingHibernate = false;
        hibernateBlocked = false;
        copied = false;
    }

    function copyGuide(): void {
        Quickshell.execDetached(["wl-copy", guideSteps]);
        copied = true;
    }

    function openArchWiki(): void {
        Quickshell.execDetached(["xdg-open", "https://wiki.archlinux.org/title/Power_management/Suspend_and_hibernate#Hibernation"]);
        close();
    }

    Process {
        id: hibernateCheck

        command: ["sh", "-c", `
CAN=$(busctl call org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager CanHibernate 2>/dev/null | grep -q '"yes"' && echo 1 || echo 0)
RESUME=$( (grep -vq '^0:0$' /sys/power/resume 2>/dev/null || grep -qw 'resume=[^ ]*' /proc/cmdline 2>/dev/null) && echo 1 || echo 0)
HOOK=$( ([ ! -f /etc/mkinitcpio.conf ] || grep -E '^HOOKS=' /etc/mkinitcpio.conf | grep -qE '\\b(resume|systemd)\\b') && echo 1 || echo 0)
SWAP=$(swapon --show=NAME --noheadings 2>/dev/null | grep -v zram | head -n1)
printf 'CAN=%s\\nRESUME=%s\\nHOOK=%s\\nSWAP=%s\\n' "$CAN" "$RESUME" "$HOOK" "$SWAP"
`]

        stdout: StdioCollector {
            id: hibernateOutput

            onStreamFinished: {
                const values = ({});
                for (const line of hibernateOutput.text.split("\n")) {
                    const separator = line.indexOf("=");
                    if (separator > 0)
                        values[line.slice(0, separator)] = line.slice(separator + 1).trim();
                }

                root.canHibernate = values.CAN === "1";
                root.hasResumeParam = values.RESUME === "1";
                root.hasResumeHook = values.HOOK === "1";
                root.swapDevice = values.SWAP ?? "";
                root.hibernateBlocked = !(root.canHibernate && root.hasResumeParam && root.hasResumeHook);

                const swap = root.swapDevice || "/dev/<your-swap-partition>";
                root.guideSteps = qsTr("1. Add the resume hook to HOOKS in /etc/mkinitcpio.conf, then run: sudo mkinitcpio -P\n2. Add resume=%1 to your bootloader kernel parameters.\n3. Reboot, then try hibernation again.").arg(swap);
                root.checkingHibernate = false;
            }
        }
    }
}
