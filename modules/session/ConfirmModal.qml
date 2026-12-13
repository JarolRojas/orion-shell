import QtQuick
import Quickshell
import Quickshell.Wayland
import Caelestia
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.components.controls
import qs.services
import qs.utils

Loader {
    active: SessionModal.open
    sourceComponent: StyledWindow {
        name: "session-confirm"
        screen: Quickshell.screens.find(s => s.name === Hypr.focusedMonitor?.name) ?? Quickshell.screens[0]
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        exclusionMode: ExclusionMode.Ignore
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        Rectangle {
            anchors.fill: parent
            color: Qt.alpha(Colours.palette.m3scrim, 0.55)

            MouseArea {
                anchors.fill: parent
                onClicked: SessionModal.close()
            }
        }

        StyledRect {
            id: card

            anchors.centerIn: parent
            width: SessionModal.hibernateBlocked ? 520 : 400
            implicitHeight: cardCol.implicitHeight + Tokens.padding.extraLarge * 2
            radius: Tokens.rounding.extraLarge
            color: Colours.tPalette.m3surfaceContainer
            border.width: 1
            border.color: Colours.palette.m3outlineVariant
            focus: true

            Keys.onEscapePressed: SessionModal.close()
            Keys.onReturnPressed: {
                if (!SessionModal.hibernateBlocked && !SessionModal.checkingHibernate)
                    SessionModal.confirm();
            }
            Keys.onEnterPressed: {
                if (!SessionModal.hibernateBlocked && !SessionModal.checkingHibernate)
                    SessionModal.confirm();
            }

            Column {
                id: cardCol

                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Tokens.padding.extraLarge
                spacing: Tokens.spacing.large

                Row {
                    width: parent.width
                    spacing: Tokens.spacing.large

                    StyledRect {
                        id: iconBadge

                        width: 48
                        height: 48
                        radius: Tokens.rounding.full
                        color: Colours.tPalette.m3surfaceContainerHigh

                        MaterialIcon {
                            anchors.centerIn: parent
                            text: SessionModal.hibernateBlocked ? "warning" : SessionModal.icon
                            color: SessionModal.hibernateBlocked ? Colours.palette.m3error : Colours.palette.m3primary
                            font: Tokens.font.icon.builders.large.build()
                        }
                    }

                    Column {
                        width: parent.width - iconBadge.width - parent.spacing
                        anchors.verticalCenter: iconBadge.verticalCenter
                        spacing: Tokens.spacing.small

                        StyledText {
                            width: parent.width
                            text: SessionModal.hibernateBlocked ? qsTr("Hibernation is not configured") : SessionModal.title
                            color: Colours.palette.m3onSurface
                            font: Tokens.font.body.builders.medium.weight(Font.Medium).build()
                            wrapMode: Text.WordWrap
                        }

                        StyledText {
                            width: parent.width
                            text: SessionModal.hibernateBlocked ? qsTr("Resume support is incomplete. Review the failed checks and follow the setup steps, or hibernate anyway.") : SessionModal.description
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.body.builders.medium.build()
                            wrapMode: Text.WordWrap
                        }
                    }
                }

                StyledRect {
                    width: parent.width
                    implicitHeight: statusCol.implicitHeight + Tokens.padding.large * 2
                    visible: SessionModal.hibernateBlocked
                    color: Colours.tPalette.m3surfaceContainerHigh
                    radius: Tokens.rounding.large

                    Column {
                        id: statusCol

                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: Tokens.padding.large
                        spacing: Tokens.spacing.small

                        StatusRow {
                            label: qsTr("Swap & kernel")
                            ok: SessionModal.canHibernate
                        }
                        StatusRow {
                            label: qsTr("Kernel resume=")
                            ok: SessionModal.hasResumeParam
                        }
                        StatusRow {
                            label: qsTr("Initramfs hook")
                            ok: SessionModal.hasResumeHook
                        }
                    }
                }

                StyledRect {
                    width: parent.width
                    implicitHeight: stepsText.implicitHeight + Tokens.padding.large * 2
                    visible: SessionModal.hibernateBlocked
                    color: Colours.tPalette.m3surfaceContainerHigh
                    radius: Tokens.rounding.large

                    StyledText {
                        id: stepsText

                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: Tokens.padding.large
                        text: SessionModal.guideSteps
                        color: Colours.palette.m3onSurface
                        font: Tokens.font.body.builders.medium.build()
                        wrapMode: Text.WordWrap
                    }
                }

                Row {
                    width: parent.width
                    visible: SessionModal.hibernateBlocked
                    spacing: Tokens.spacing.small

                    IconTextButton {
                        icon: "content_copy"
                        text: SessionModal.copied ? qsTr("Copied") : qsTr("Copy steps")
                        type: TextButton.Tonal
                        onClicked: SessionModal.copyGuide()
                    }
                    IconTextButton {
                        icon: "open_in_new"
                        text: qsTr("Arch Wiki")
                        type: TextButton.Text
                        onClicked: SessionModal.openArchWiki()
                    }
                    Item {
                        width: Tokens.spacing.small
                        height: 1
                    }
                    TextButton {
                        text: qsTr("Hibernate anyway")
                        type: TextButton.Text
                        onClicked: SessionModal.confirm()
                    }
                    TextButton {
                        text: qsTr("Close")
                        type: TextButton.Filled
                        onClicked: SessionModal.close()
                    }
                }

                Row {
                    width: parent.width
                    visible: !SessionModal.hibernateBlocked
                    spacing: Tokens.spacing.small

                    Item {
                        width: parent.width - cancelButton.implicitWidth - confirmButton.implicitWidth - parent.spacing * 2
                        height: 1
                    }
                    TextButton {
                        id: cancelButton

                        text: qsTr("Cancel")
                        type: TextButton.Tonal
                        onClicked: SessionModal.close()
                    }
                    IconTextButton {
                        id: confirmButton

                        icon: SessionModal.icon
                        text: SessionModal.confirmLabel
                        type: TextButton.Filled
                        inactiveColour: SessionModal.destructive ? Colours.palette.m3error : Colours.palette.m3primary
                        inactiveOnColour: SessionModal.destructive ? Colours.palette.m3onError : Colours.palette.m3onPrimary
                        onClicked: SessionModal.confirm()
                    }
                }
            }
        }
    }

    component StatusRow: Row {
        required property string label
        required property bool ok

        spacing: Tokens.spacing.small

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            text: ok ? "check_circle" : "cancel"
            color: ok ? Colours.palette.m3primary : Colours.palette.m3error
        }
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: label
            color: Colours.palette.m3onSurface
            font: Tokens.font.body.builders.medium.build()
        }
    }
}
