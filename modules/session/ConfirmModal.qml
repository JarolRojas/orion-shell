import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Caelestia
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.components.containers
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
            color: Qt.alpha(Colours.palette.m3scrim, 0.36)

            MouseArea {
                anchors.fill: parent
                onClicked: SessionModal.close()
            }
        }

        StyledRect {
            id: card

            anchors.centerIn: parent
            width: SessionModal.hibernateBlocked ? 480 : 360
            implicitHeight: cardCol.implicitHeight + Tokens.padding.extraLarge * 2
            radius: Tokens.rounding.extraLarge
            color: Colours.palette.m3surfaceContainer
            border.width: 1
            border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.5)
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

            ColumnLayout {
                id: cardCol

                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Tokens.padding.extraLarge
                spacing: Tokens.spacing.medium

                // Normal confirmation
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.medium
                    visible: !SessionModal.hibernateBlocked

                    StyledRect {
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: 56
                        implicitHeight: 56
                        radius: Tokens.rounding.full
                        color: SessionModal.destructive ? Qt.alpha(Colours.palette.m3error, 0.16) : Qt.alpha(Colours.palette.m3primary, 0.16)

                        MaterialIcon {
                            anchors.centerIn: parent
                            text: SessionModal.icon
                            color: SessionModal.destructive ? Colours.palette.m3error : Colours.palette.m3primary
                            fontStyle: Tokens.font.icon.large
                        }
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: SessionModal.title
                        color: Colours.palette.m3onSurface
                        horizontalAlignment: Text.AlignHCenter
                        font: Tokens.font.body.builders.large.size(16).weight(Font.DemiBold).build()
                        wrapMode: Text.WordWrap
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: SessionModal.description
                        color: Colours.palette.m3onSurfaceVariant
                        horizontalAlignment: Text.AlignHCenter
                        font: Tokens.font.body.builders.medium.build()
                        wrapMode: Text.WordWrap
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: Tokens.spacing.small
                        spacing: Tokens.spacing.small

                        TextButton {
                            text: qsTr("Cancel")
                            type: TextButton.Tonal
                            Layout.fillWidth: true
                            implicitHeight: 40
                            onClicked: SessionModal.close()
                        }

                        IconTextButton {
                            icon: SessionModal.icon
                            text: SessionModal.confirmLabel
                            type: TextButton.Filled
                            Layout.fillWidth: true
                            implicitHeight: 40
                            inactiveColour: SessionModal.destructive ? Colours.palette.m3error : Colours.palette.m3primary
                            inactiveOnColour: SessionModal.destructive ? Colours.palette.m3onError : Colours.palette.m3onPrimary
                            onClicked: SessionModal.confirm()
                        }
                    }
                }

                // Hibernate diagnostic
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.medium
                    visible: SessionModal.hibernateBlocked

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Tokens.spacing.medium

                        StyledRect {
                            Layout.alignment: Qt.AlignTop
                            implicitWidth: 44
                            implicitHeight: 44
                            radius: Tokens.rounding.full
                            color: Qt.alpha(Colours.palette.m3error, 0.16)

                            MaterialIcon {
                                anchors.centerIn: parent
                                text: "warning"
                                color: Colours.palette.m3error
                                fontStyle: Tokens.font.icon.large
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            StyledText {
                                Layout.fillWidth: true
                                text: qsTr("Hibernation is not configured")
                                color: Colours.palette.m3onSurface
                                font: Tokens.font.body.builders.large.size(15).weight(Font.DemiBold).build()
                                wrapMode: Text.WordWrap
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: qsTr("Resume support is incomplete. Review the failed checks and follow the setup steps, or hibernate anyway.")
                                color: Colours.palette.m3onSurfaceVariant
                                font: Tokens.font.body.builders.medium.build()
                                wrapMode: Text.WordWrap
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Tokens.spacing.small

                        StatusChip {
                            label: qsTr("Swap")
                            ok: SessionModal.canHibernate
                            Layout.fillWidth: true
                        }
                        StatusChip {
                            label: qsTr("Kernel resume")
                            ok: SessionModal.hasResumeParam
                            Layout.fillWidth: true
                        }
                        StatusChip {
                            label: qsTr("Initramfs hook")
                            ok: SessionModal.hasResumeHook
                            Layout.fillWidth: true
                        }
                    }

                    StyledRect {
                        Layout.fillWidth: true
                        implicitHeight: stepsCol.implicitHeight + Tokens.padding.large * 2
                        color: Colours.palette.m3surfaceContainerHigh
                        radius: Tokens.rounding.large
                        border.width: 1
                        border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.35)

                        ColumnLayout {
                            id: stepsCol

                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.margins: Tokens.padding.large
                            spacing: Tokens.spacing.small

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Tokens.spacing.small

                                StyledText {
                                    text: qsTr("Arch Linux setup")
                                    color: Colours.palette.m3onSurfaceVariant
                                    font: Tokens.font.body.builders.small.build()
                                }

                                Item {
                                    Layout.fillWidth: true
                                }

                                IconTextButton {
                                    icon: "open_in_new"
                                    text: qsTr("Wiki")
                                    type: TextButton.Text
                                    implicitHeight: 30
                                    horizontalPadding: Tokens.padding.small
                                    onClicked: SessionModal.openArchWiki()
                                }

                                IconTextButton {
                                    icon: "content_copy"
                                    text: SessionModal.copied ? qsTr("Copied") : qsTr("Copy")
                                    type: TextButton.Tonal
                                    implicitHeight: 30
                                    horizontalPadding: Tokens.padding.small
                                    onClicked: SessionModal.copyGuide()
                                }
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: SessionModal.guideSteps
                                color: Colours.palette.m3onSurface
                                font: Tokens.font.body.builders.medium.build()
                                wrapMode: Text.WordWrap
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Tokens.spacing.small

                        TextButton {
                            text: qsTr("Hibernate anyway")
                            type: TextButton.Text
                            onClicked: SessionModal.confirm()
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        TextButton {
                            text: qsTr("Close")
                            type: TextButton.Filled
                            implicitWidth: 110
                            implicitHeight: 38
                            onClicked: SessionModal.close()
                        }
                    }
                }
            }
        }
    }

    component StatusChip: StyledRect {
        id: chip
        required property string label
        required property bool ok

        implicitHeight: 32
        radius: Tokens.rounding.large
        color: ok ? Qt.alpha(Colours.palette.m3primary, 0.12) : Qt.alpha(Colours.palette.m3error, 0.12)

        Row {
            anchors.centerIn: parent
            spacing: 4

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: chip.ok ? "check_circle" : "cancel"
                color: chip.ok ? Colours.palette.m3primary : Colours.palette.m3error
                fontStyle: Tokens.font.icon.small
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: chip.label
                color: chip.ok ? Colours.palette.m3primary : Colours.palette.m3error
                font: Tokens.font.body.builders.small.weight(Font.Medium).build()
            }
        }
    }
}
