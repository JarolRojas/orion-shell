pragma ComponentBehavior: Bound

import QtQuick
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
    property Item current
    property bool completed

    onSourceChanged: {
        if (!source)
            current = null;
        else
            current = imgComp.createObject(this, {
                path: source,
                animate: current !== null
            });
    }

    Component.onCompleted: {
        // First wallpaper shows instantly; every later change animates
        if (source && !current)
            current = imgComp.createObject(this, {
                path: source,
                animate: false
            });
        Qt.callLater(() => completed = true);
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

        Item {
            id: slide

            property string path
            readonly property int status: img.status
            property bool animate: false
            property real revealProgress: animate ? 0 : 1
            readonly property bool masking: animate && revealProgress < 1
            property bool started: false
            readonly property real seed: Math.random() * 100
            readonly property vector2d origin1: Qt.vector2d(Math.random(), Math.random())
            readonly property vector2d origin2: Qt.vector2d(Math.random(), Math.random())

            anchors.fill: parent

            function tryStart() {
                if (started || img.status !== Image.Ready)
                    return;
                started = true;
                if (animate)
                    anim.start();
                else
                    revealProgress = 1;
            }

            CachingImage {
                id: img

                anchors.fill: parent

                path: slide.path
                opacity: 1

                layer.enabled: slide.masking
                layer.effect: ShaderEffect {
                    property variant source
                    property real progress: slide.revealProgress
                    property real seed: slide.seed
                    property vector2d origin1: slide.origin1
                    property vector2d origin2: slide.origin2
                    property color accentColor: Colours.palette.m3primary

                    fragmentShader: Qt.resolvedUrl("../../assets/shaders/wallpaper_dissolve.frag.qsb")
                }

                onStatusChanged: slide.tryStart()

                Component.onCompleted: slide.tryStart()
            }

            NumberAnimation {
                id: anim

                target: slide
                property: "revealProgress"
                from: 0
                to: 1
                duration: OrionConfig.wallpaperTransitionMs
                easing.type: Easing.InOutSine
            }

            Timer {
                running: root.current !== slide && root.current?.status === Image.Ready
                interval: OrionConfig.wallpaperTransitionMs + 100
                onTriggered: slide.destroy()
            }
        }
    }
}
