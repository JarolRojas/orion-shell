pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services

StyledRect {
    id: root

    required property ScreenState screenState
    readonly property real nonAnimHeight: layout.implicitHeight + layout.anchors.margins * 2

    implicitHeight: nonAnimHeight

    radius: Tokens.rounding.large
    color: Colours.tPalette.m3surfaceContainer

    function launch(cmd: string): void {
        root.screenState.utilities = false;
        root.screenState.sidebar = false;
        Quickshell.execDetached(["sh", "-c", "sleep 0.28 && exec caelestia shell picker \"$1\"", "_", cmd]);
    }

    RowLayout {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.medium

        StyledRect {
            implicitWidth: implicitHeight
            implicitHeight: {
                const h = icon.implicitHeight + Tokens.padding.small * 2;
                return h - (h % 2);
            }

            radius: Tokens.rounding.full
            color: Colours.palette.m3secondaryContainer

            MaterialIcon {
                id: icon

                anchors.centerIn: parent
                text: "photo_camera"
                color: Colours.palette.m3onSecondaryContainer
                fontStyle: Tokens.font.icon.large
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            StyledText {
                Layout.fillWidth: true
                text: Tr.tr("Screenshot")
                font: Tokens.font.body.medium
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                text: Tr.tr("Region, window or screen")
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }
        }

        SplitButton {
            active: menuItems[0]

            menuItems: [
                MenuItem {
                    icon: "crop_free"
                    text: Tr.tr("Capture region")
                    activeText: Tr.trCtx("Region", "screenshot mode")
                    onClicked: root.launch("openFreeze")
                },
                MenuItem {
                    icon: "web_asset"
                    text: Tr.tr("Capture window")
                    activeText: Tr.trCtx("Window", "screenshot mode")
                    onClicked: root.launch("openWindow")
                },
                MenuItem {
                    icon: "fullscreen"
                    text: Tr.tr("Capture fullscreen")
                    activeText: Tr.trCtx("Screen", "screenshot mode")
                    onClicked: root.launch("openFullscreen")
                },
                MenuItem {
                    icon: "motion_photos_on"
                    text: Tr.tr("Capture live region")
                    activeText: Tr.trCtx("Live", "screenshot mode")
                    onClicked: root.launch("open")
                }
            ]
        }
    }
}
