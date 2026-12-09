pragma ComponentBehavior: Bound

import QtQuick
import QtMultimedia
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

    function swap(): void {
        if (!source)
            current = null;
        else
            current = Wallpapers.isVideo(source) ? videoComp.createObject(this, {
                path: source
            }) : imgComp.createObject(this, {
                path: source
            });
    }

    onSourceChanged: swap()

    Component.onCompleted: {
        if (source)
            Qt.callLater(() => {
                swap();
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
                            filterLabel: Tr.tr("Image and video files")
                            filters: [...Images.validImageExtensions, ...Wallpapers.videoExtensions]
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

            opacity: 0
            readonly property bool ready: status === Image.Ready

            onStatusChanged: {
                if (status === Image.Ready)
                    anim.start();
            }

            Anim on opacity {
                id: anim

                type: Anim.SlowEffects
                running: false
                from: 0
                to: 1
            }

            Timer {
                running: root.current !== img && root.current?.ready
                interval: anim.duration
                onTriggered: img.destroy()
            }
        }
    }

    // Looping, muted video wallpaper. Same fade-in and cleanup contract as imgComp.
    Component {
        id: videoComp

        Item {
            id: vid

            required property string path

            anchors.fill: parent

            opacity: 0
            readonly property bool ready: player.playbackState === MediaPlayer.PlayingState

            onReadyChanged: {
                if (ready)
                    vidAnim.start();
            }

            MediaPlayer {
                id: player

                source: `file://${encodeURI(vid.path)}`
                videoOutput: output
                audioOutput: AudioOutput {
                    muted: true
                }
                loops: MediaPlayer.Infinite
                autoPlay: true
            }

            VideoOutput {
                id: output

                anchors.fill: parent
                fillMode: VideoOutput.PreserveAspectCrop
            }

            Anim on opacity {
                id: vidAnim

                type: Anim.SlowEffects
                running: false
                from: 0
                to: 1
            }

            Timer {
                running: root.current !== vid && root.current?.ready
                interval: vidAnim.duration
                onTriggered: vid.destroy()
            }
        }
    }
}
