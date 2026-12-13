pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services

Item {
    id: root

    property alias source: img.source
    property alias text: label.text
    property alias radius: imgWrapper.radius
    property alias imgHeight: imgWrapper.implicitHeight
    property bool fillLabel: true
    property bool deletable: false
    property bool confirmingDelete: false

    signal clicked
    signal deleteRequested()

    Layout.fillWidth: true
    implicitHeight: layout.implicitHeight

    ColumnLayout {
        id: layout

        anchors.fill: parent
        spacing: Tokens.spacing.small

        StyledClippingRect {
            id: imgWrapper

            Layout.fillWidth: true
            implicitHeight: width
            radius: Tokens.rounding.largeIncreased
            color: Colours.tPalette.m3surfaceContainer

            Loader {
                anchors.centerIn: parent

                opacity: img.status === Image.Ready ? 0 : 1
                active: opacity > 0

                sourceComponent: StyledRect {
                    implicitWidth: loadingIndicator.implicitSize + Tokens.padding.large * 2
                    implicitHeight: loadingIndicator.implicitSize + Tokens.padding.large * 2

                    color: Colours.palette.m3primaryContainer
                    radius: Tokens.rounding.full

                    LoadingIndicator {
                        id: loadingIndicator

                        anchors.centerIn: parent
                        containsIcon: true
                        implicitSize: Math.min(imgWrapper.width, imgWrapper.height) * 0.3
                    }
                }

                Behavior on opacity {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }
            }

            Image {
                id: img

                anchors.fill: parent
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
                sourceSize: {
                    const dpr = (QsWindow.window as QsWindow)?.devicePixelRatio ?? 1;
                    return Qt.size(width * dpr, height * dpr);
                }
                retainWhileLoading: true
                opacity: status === Image.Ready ? 1 : 0

                Behavior on opacity {
                    Anim {
                        type: Anim.SlowEffects
                    }
                }
            }
        }

        StyledText {
            id: label

            Layout.bottomMargin: Tokens.padding.small
            Layout.fillWidth: true
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.label.builders.small.weight(Font.Medium).build()
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
        }
    }

    StateLayer {
        id: itemStateLayer

        anchors.bottomMargin: root.fillLabel ? 0 : layout.implicitHeight - imgWrapper.implicitHeight
        onClicked: root.clicked()
    }

    IconButton {
        id: deleteBtn

        z: 2
        anchors.top: imgWrapper.top
        anchors.right: imgWrapper.right
        anchors.margins: Tokens.padding.small
        implicitWidth: 32
        implicitHeight: 32
        radius: Tokens.rounding.full
        icon: root.confirmingDelete ? "delete_forever" : "delete"
        inactiveColour: root.confirmingDelete ? Colours.palette.m3error : Qt.alpha(Colours.palette.m3surface, 0.82)
        inactiveOnColour: root.confirmingDelete ? Colours.palette.m3onError : Colours.palette.m3onSurface
        opacity: root.deletable && (itemStateLayer.containsMouse || deleteBtn.hovered || root.confirmingDelete) ? 1 : 0
        visible: opacity > 0
        onClicked: {
            if (root.confirmingDelete) {
                confirmResetTimer.stop();
                root.confirmingDelete = false;
                root.deleteRequested();
            } else {
                root.confirmingDelete = true;
                confirmResetTimer.restart();
            }
        }
        onHoveredChanged: {
            if (!hovered && !itemStateLayer.containsMouse)
                root.confirmingDelete = false;
        }

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }
    }

    Timer {
        id: confirmResetTimer

        interval: 3000
        onTriggered: root.confirmingDelete = false
    }

    Connections {
        target: itemStateLayer

        function onContainsMouseChanged(): void {
            if (!itemStateLayer.containsMouse && !deleteBtn.hovered)
                root.confirmingDelete = false;
        }
    }
}
