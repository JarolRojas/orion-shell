pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.components.controls
import qs.services
import qs.utils

Column {
    id: root

    required property ScreenState screenState

    padding: Tokens.padding.large
    rightPadding: CUtils.clamp(padding - Config.border.thickness, 0, padding)
    spacing: Tokens.spacing.large

    SessionButton {
        id: logout

        icon: Config.session.icons.logout
        command: Config.session.commands.logout
        labelText: qsTr("Log out")
        actionId: "logout"
        modalTitle: qsTr("Log out?")
        modalDescription: qsTr("Your current session will be closed.")
        confirmLabel: qsTr("Log out")
        destructive: false

        KeyNavigation.down: shutdown

        Component.onCompleted: forceActiveFocus()

        Connections {
            function onLauncherChanged(): void {
                if (!root.screenState.launcher)
                    logout.forceActiveFocus();
            }

            target: root.screenState
        }
    }

    SessionButton {
        id: shutdown

        icon: Config.session.icons.shutdown
        command: Config.session.commands.shutdown
        labelText: qsTr("Shut down")
        actionId: "shutdown"
        modalTitle: qsTr("Shut down?")
        modalDescription: qsTr("The system will power off.")
        confirmLabel: qsTr("Shut down")
        destructive: true

        KeyNavigation.up: logout
        KeyNavigation.down: hibernate
    }

    AnimatedImage {
        width: Tokens.sizes.session.button
        height: Tokens.sizes.session.button
        sourceSize.width: width * ((QsWindow.window as QsWindow)?.devicePixelRatio ?? 1)

        playing: visible
        asynchronous: true
        speed: Config.general.sessionGifSpeed
        source: Paths.absolutePath(Config.paths.sessionGif)
        fillMode: AnimatedImage.PreserveAspectFit
    }

    SessionButton {
        id: hibernate

        icon: Config.session.icons.hibernate
        command: Config.session.commands.hibernate
        labelText: qsTr("Hibernate")
        actionId: "hibernate"
        modalTitle: qsTr("Hibernate?")
        modalDescription: qsTr("The system will save its state to swap and power off.")
        confirmLabel: qsTr("Hibernate")
        destructive: false

        KeyNavigation.up: shutdown
        KeyNavigation.down: reboot
    }

    SessionButton {
        id: reboot

        icon: Config.session.icons.reboot
        command: Config.session.commands.reboot
        labelText: qsTr("Reboot")
        actionId: "reboot"
        modalTitle: qsTr("Reboot?")
        modalDescription: qsTr("The system will restart.")
        confirmLabel: qsTr("Reboot")
        destructive: true

        KeyNavigation.up: hibernate
    }

    component SessionButton: IconButton {
        id: button

        required property list<string> command
        required property string labelText
        required property string actionId
        required property string modalTitle
        required property string modalDescription
        required property string confirmLabel
        required property bool destructive

        function exec(): void {
            root.screenState.session = false;
            SessionModal.requestAction(actionId, modalTitle, modalDescription, icon, confirmLabel, destructive, command);
        }

        implicitWidth: Tokens.sizes.session.button
        implicitHeight: Tokens.sizes.session.button

        inactiveColour: activeFocus ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainer
        inactiveOnColour: activeFocus ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
        radius: pressed ? Tokens.rounding.medium : activeFocus ? Tokens.rounding.extraLarge : Tokens.rounding.largeIncreased
        font: Tokens.font.icon.builders.large.scale(1.3).build()
        onClicked: exec()

        Keys.onEnterPressed: exec()
        Keys.onReturnPressed: exec()
        Keys.onEscapePressed: root.screenState.session = false
        Keys.onPressed: event => {
            if (!Config.session.vimKeybinds)
                return;

            if (event.modifiers & Qt.ControlModifier) {
                if ((event.key === Qt.Key_J || event.key === Qt.Key_N) && KeyNavigation.down) {
                    KeyNavigation.down.focus = true;
                    event.accepted = true;
                } else if ((event.key === Qt.Key_K || event.key === Qt.Key_P) && KeyNavigation.up) {
                    KeyNavigation.up.focus = true;
                    event.accepted = true;
                }
            } else if (event.key === Qt.Key_Tab && KeyNavigation.down) {
                KeyNavigation.down.focus = true;
                event.accepted = true;
            } else if (event.key === Qt.Key_Backtab || (event.key === Qt.Key_Tab && (event.modifiers & Qt.ShiftModifier))) {
                if (KeyNavigation.up) {
                    KeyNavigation.up.focus = true;
                    event.accepted = true;
                }
            }
        }

        StyledRect {
            id: labelPill

            readonly property real targetWidth: labelContent.implicitWidth + Tokens.padding.large * 2
            readonly property real gap: Tokens.spacing.medium

            anchors.verticalCenter: parent.verticalCenter
            x: OrionConfig.barOnRight ? button.width + gap : -width - gap
            width: button.hovered ? targetWidth : 0
            height: labelContent.implicitHeight + Tokens.padding.small * 2
            radius: Tokens.rounding.full
            color: Colours.tPalette.m3surfaceContainerHigh
            opacity: button.hovered ? 1 : 0
            visible: opacity > 0 && width > 1
            clip: true
            z: 10

            Behavior on width {
                Anim {
                    type: Anim.FastSpatial
                }
            }

            Behavior on opacity {
                Anim {
                    type: Anim.DefaultEffects
                }
            }

            StyledText {
                id: labelContent

                anchors.verticalCenter: parent.verticalCenter
                x: OrionConfig.barOnRight ? Tokens.padding.large : parent.width - width - Tokens.padding.large
                text: button.labelText
                color: Colours.palette.m3onSurface
                font: Tokens.font.body.builders.medium.weight(Font.Medium).build()
            }
        }
    }
}
