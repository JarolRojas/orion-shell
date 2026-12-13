pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.filedialog
import qs.components.images
import qs.services
import qs.utils

Item {
    id: root

    property string source: Wallpapers.current
    property CachingImage current
    property bool completed

    onSourceChanged: {
        if (!source)
            current = null;
        else
            current = imgComp.createObject(this, {
                path: source
            });
    }

    Component.onCompleted: {
        if (source)
            Qt.callLater(() => {
                current = imgComp.createObject(this, {
                    path: source
                });
                completed = true;
            });
    }

    Loader {
        asynchronous: true
        anchors.fill: parent

        active: root.completed && !root.source

        sourceComponent: StyledRect {
            color: Colours.palette.m3surfaceContainer

            Row {
                anchors.centerIn: parent
                spacing: Tokens.spacing.largeIncreased

                MaterialIcon {
                    text: "sentiment_stressed"
                    color: Colours.palette.m3onSurfaceVariant
                    fontStyle: Tokens.font.icon.builders.extraLarge.scale(5).build()
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Tokens.spacing.small

                    StyledText {
                        text: Tr.tr("Wallpaper missing?")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.builders.large.size(28 * 2).weight(Font.Bold).build()
                    }

                    StyledRect {
                        implicitWidth: selectWallText.implicitWidth + Tokens.padding.extraLargeIncreased
                        implicitHeight: selectWallText.implicitHeight + Tokens.padding.small

                        radius: Tokens.rounding.full
                        color: Colours.palette.m3primary

                        FileDialog {
                            id: dialog

                            title: Tr.tr("Select a wallpaper")
                            filterLabel: Tr.tr("Image files")
                            filters: Images.validImageExtensions
                            onAccepted: path => Wallpapers.setWallpaper(path)
                        }

                        StateLayer {
                            radius: parent.radius
                            color: Colours.palette.m3onPrimary
                            onClicked: dialog.open()
                        }

                        StyledText {
                            id: selectWallText

                            anchors.centerIn: parent

                            text: Tr.tr("Set it now!")
                            color: Colours.palette.m3onPrimary
                            font: Tokens.font.body.large
                        }
                    }
                }
            }
        }
    }

    Component {
        id: imgComp

        CachingImage {
            id: img

            anchors.fill: parent

            property real revealProgress: root.completed ? 0 : 1

            scale: root.completed ? 1.035 : 1.0
            opacity: root.completed ? 0 : 1

            layer.enabled: revealProgress < 1
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: wipeMask
                maskThresholdMin: 0.0
                maskSpreadAtMin: 0.25
            }

            onStatusChanged: {
                if (status !== Image.Ready)
                    return;

                if (root.completed) {
                    anim.start();
                } else {
                    opacity = 1;
                    revealProgress = 1;
                    scale = 1.0;
                }
            }

            ParallelAnimation {
                id: anim

                NumberAnimation {
                    target: img
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: 260
                    easing.type: Easing.OutCubic
                }

                NumberAnimation {
                    target: img
                    property: "revealProgress"
                    from: 0
                    to: 1
                    duration: 720
                    easing.type: Easing.InOutCubic
                }

                NumberAnimation {
                    target: img
                    property: "scale"
                    from: 1.035
                    to: 1.0
                    duration: 750
                    easing.type: Easing.OutCubic
                }
            }

            Item {
                id: wipeMask

                visible: false
                width: Math.max(1, img.width)
                height: Math.max(1, img.height)

                layer.enabled: img.revealProgress < 1

                Rectangle {
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    width: parent.width * Math.min(1.4, img.revealProgress * 1.4)

                    gradient: Gradient {
                        orientation: Gradient.Horizontal

                        GradientStop {
                            position: 0.0
                            color: "#ffffffff"
                        }

                        GradientStop {
                            position: 0.72
                            color: "#ffffffff"
                        }

                        GradientStop {
                            position: 1.0
                            color: "#00ffffff"
                        }
                    }
                }
            }

            Timer {
                running: root.current !== img && root.current?.status === Image.Ready
                interval: 780
                onTriggered: img.destroy()
            }
        }
    }
}
