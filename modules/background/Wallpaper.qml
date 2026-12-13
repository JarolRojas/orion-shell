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
    property Item current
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

        Item {
            id: slide

            property string path
            readonly property int status: img.status
            property real revealProgress: root.completed ? 0 : 1
            property bool started: false

            anchors.fill: parent

            function tryStart() {
                if (started || img.status !== Image.Ready)
                    return;
                started = true;
                if (root.completed) {
                    dissolveMask.requestPaint();
                    anim.start();
                } else {
                    img.opacity = 1;
                    slide.revealProgress = 1;
                }
            }

            onRevealProgressChanged: {
                if (revealProgress < 1)
                    dissolveMask.requestPaint();
            }

            Canvas {
                id: dissolveMask

                visible: true
                smooth: false
                width: 64
                height: 36

                property var thresholds: []

                Component.onCompleted: {
                    const arr = [];
                    const seed = Math.random() * 1000;
                    for (let y = 0; y < 36; y++) {
                        for (let x = 0; x < 64; x++) {
                            const dx = (x / 64 - 0.5) * 1.45;
                            const dy = (y / 36 - 0.5);
                            const dist = Math.min(1, Math.hypot(dx, dy) / 0.88);
                            const s = Math.sin(x * 127.1 + y * 311.7 + seed) * 43758.5453;
                            const noise = s - Math.floor(s);
                            arr.push(dist * 0.58 + noise * 0.34);
                        }
                    }
                    thresholds = arr;
                }

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    const p = slide.revealProgress;
                    if (p <= 0)
                        return;
                    if (p >= 1) {
                        ctx.fillStyle = "#ffffff";
                        ctx.fillRect(0, 0, width, height);
                        return;
                    }
                    const arr = thresholds;
                    if (!arr || arr.length !== 64 * 36)
                        return;
                    let idx = 0;
                    for (let y = 0; y < 36; y++) {
                        for (let x = 0; x < 64; x++) {
                            const t = arr[idx++];
                            if (p >= t + 0.08) {
                                ctx.fillStyle = "#ffffff";
                                ctx.fillRect(x, y, 1, 1);
                            } else if (p >= t) {
                                ctx.fillStyle = "rgba(255,255,255,0.45)";
                                ctx.fillRect(x, y, 1, 1);
                            }
                        }
                    }
                }
            }

            ShaderEffectSource {
                id: maskSrc

                visible: false
                sourceItem: dissolveMask
                hideSource: true
                live: true
                smooth: false
            }

            CachingImage {
                id: img

                anchors.fill: parent

                path: slide.path
                opacity: root.completed ? 0 : 1

                layer.enabled: slide.revealProgress < 1
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: maskSrc
                    maskThresholdMin: 0.0
                    maskSpreadAtMin: 0.05
                }

                onStatusChanged: slide.tryStart()

                Component.onCompleted: slide.tryStart()
            }

            ParallelAnimation {
                id: anim

                NumberAnimation {
                    target: img
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: 80
                    easing.type: Easing.OutQuad
                }

                NumberAnimation {
                    target: slide
                    property: "revealProgress"
                    from: 0
                    to: 1
                    duration: 920
                    easing.type: Easing.InOutCubic
                }
            }

            Timer {
                running: root.current !== slide && root.current?.status === Image.Ready
                interval: 960
                onTriggered: slide.destroy()
            }
        }
    }
}
