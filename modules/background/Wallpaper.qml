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

            anchors.fill: parent

            function tryStart() {
                if (started || img.status !== Image.Ready)
                    return;
                started = true;
                if (animate) {
                    dissolveMask.requestPaint();
                    anim.start();
                } else {
                    img.opacity = 1;
                    revealProgress = 1;
                }
            }

            onRevealProgressChanged: {
                if (masking)
                    dissolveMask.requestPaint();
            }

            Canvas {
                id: dissolveMask

                readonly property int cols: 80
                readonly property int rows: 45
                property var thresholds: []

                // Documented MultiEffect mask source: invisible, layer-enabled item
                visible: false
                layer.enabled: slide.masking
                layer.smooth: false
                smooth: false
                width: cols
                height: rows

                Component.onCompleted: {
                    const arr = [];
                    const seed = Math.random() * 1000;
                    // Multi-seed radial wave plus per-cell jitter
                    const seeds = [];
                    const n = 2 + Math.floor(Math.random() * 2);
                    for (let i = 0; i < n; i++)
                        seeds.push([Math.random(), Math.random()]);
                    for (let y = 0; y < rows; y++) {
                        for (let x = 0; x < cols; x++) {
                            let d = 9;
                            for (const sd of seeds)
                                d = Math.min(d, Math.hypot((x / cols - sd[0]) * 1.78, y / rows - sd[1]));
                            const s = Math.sin(x * 127.1 + y * 311.7 + seed) * 43758.5453;
                            const noise = s - Math.floor(s);
                            arr.push(Math.min(0.9, d / 1.9) * 0.66 + noise * 0.3);
                        }
                    }
                    thresholds = arr;
                    requestPaint();
                }

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    const p = slide.revealProgress;
                    const arr = thresholds;
                    if (p <= 0 || !arr || arr.length !== cols * rows)
                        return;
                    if (p >= 1) {
                        ctx.fillStyle = "#ffffff";
                        ctx.fillRect(0, 0, cols, rows);
                        return;
                    }
                    // Solid cells behind the front, then a glitching translucent front
                    ctx.fillStyle = "#ffffff";
                    for (let i = 0; i < arr.length; i++) {
                        if (p >= arr[i] + 0.1)
                            ctx.fillRect(i % cols, Math.floor(i / cols), 1, 1);
                    }
                    ctx.fillStyle = "rgba(255,255,255,0.5)";
                    for (let i = 0; i < arr.length; i++) {
                        const t = arr[i];
                        if (p >= t && p < t + 0.1 && Math.random() > 0.3)
                            ctx.fillRect(i % cols, Math.floor(i / cols), 1, 1);
                    }
                }
            }

            CachingImage {
                id: img

                anchors.fill: parent

                path: slide.path
                opacity: slide.animate ? 0 : 1

                layer.enabled: slide.masking
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: dissolveMask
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
