import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.services

Scope {
    Process {
        id: powerKeyInhibitor

        running: true
        command: [
            "systemd-inhibit",
            "--what=handle-power-key",
            "--who=Orion Shell",
            "--why=Open Orion session menu on power key",
            "--mode=block",
            "sleep",
            "infinity"
        ]
    }

    Component.onCompleted: {
        // Force certain singletons to load on shell init instead of lazily

        IdleInhibitor;
        GameMode;
        Notifs;
        Players;
        Brightness;
        Clipboard;
        Weather.reload();

        if (GlobalConfig.utilities.vpn.enabled)
            VPN;
    }
}
