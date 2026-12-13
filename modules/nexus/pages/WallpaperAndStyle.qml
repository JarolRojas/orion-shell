pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Components
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.components.images
import qs.services
import qs.modules.nexus.common

PageBase {
    id: root

    title: Tr.tr("Wallpaper & style")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.large

        StyledClippingRect {
            id: wallWrapper

            Layout.alignment: Qt.AlignHCenter
            implicitWidth: {
                const screen = root.nState.screen;
                return implicitHeight / screen.height * screen.width;
            }
            implicitHeight: {
                const screen = root.nState.screen;
                const cWidth = root.cappedWidth;
                return Math.min(Math.round(cWidth * 0.4), cWidth / screen.width * screen.height);
            }

            color: Colours.tPalette.m3surfaceContainer
            radius: Tokens.rounding.large

            Loader {
                anchors.centerIn: parent
                opacity: Config.background.wallpaperEnabled ? 0 : 1
                active: opacity > 0

                sourceComponent: ColumnLayout {
                    spacing: Tokens.spacing.extraSmall

                    MaterialIcon {
                        Layout.alignment: Qt.AlignHCenter
                        text: "hide_image"
                        color: Colours.palette.m3onSurfaceVariant
                        fontStyle: Tokens.font.icon.extraLarge
                    }

                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: Tr.tr("Wallpaper disabled")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.large
                    }
                }

                Behavior on opacity {
                    Anim {
                        type: Anim.SlowEffects
                    }
                }
            }

            Item {
                anchors.fill: parent
                opacity: Config.background.wallpaperEnabled ? 1 : 0

                Behavior on opacity {
                    Anim {
                        type: Anim.SlowEffects
                    }
                }

                Loader {
                    id: wallIndicatorLoader

                    anchors.centerIn: parent

                    opacity: 0
                    active: opacity > 0

                    sourceComponent: StyledRect {
                        implicitWidth: wallLoadingIndicator.implicitSize + Tokens.padding.largeIncreased * 2
                        implicitHeight: wallLoadingIndicator.implicitSize + Tokens.padding.largeIncreased * 2

                        color: Colours.palette.m3primaryContainer
                        radius: Tokens.rounding.full

                        LoadingIndicator {
                            id: wallLoadingIndicator

                            anchors.centerIn: parent
                            containsIcon: true
                            implicitSize: Math.min(wallWrapper.implicitWidth, wallWrapper.implicitHeight) * 0.4
                        }
                    }

                    Behavior on opacity {
                        Anim {
                            type: Anim.DefaultEffects
                        }
                    }
                }

                Timer {
                    id: wallLoadDebounceTimer

                    interval: 100
                    onTriggered: {
                        if (wallImg.status !== Image.Ready)
                            wallIndicatorLoader.opacity = 1;
                    }
                }

                FadeImage {
                    id: wallImg

                    anchors.fill: parent
                    source: Wallpapers.current
                    preventInit: wallIndicatorLoader.opacity > 0
                    fadeOutAnim: Anim.DefaultEffects
                    fadeInAnim: Anim.SlowEffects

                    onSourceChanged: wallLoadDebounceTimer.restart()

                    onStatusChanged: {
                        if (status === Image.Ready) {
                            wallLoadDebounceTimer.stop();
                            wallIndicatorLoader.opacity = 0;
                        }
                    }
                }
            }
        }

        ButtonRow {
            Layout.alignment: Qt.AlignHCenter
            spacing: Tokens.spacing.small

            IconTextButton {
                icon: "wallpaper"
                text: Tr.tr("Wallpapers")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                type: IconTextButton.Tonal
                horizontalPadding: Tokens.padding.extraLarge
                verticalPadding: Tokens.padding.medium
                disabled: !Config.background.wallpaperEnabled
                onClicked: root.nState.openSubPage(1) // Wallpaper page
            }

            IconTextButton {
                icon: "palette"
                text: Tr.tr("Colours")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                type: IconTextButton.Tonal
                horizontalPadding: Tokens.padding.extraLarge
                verticalPadding: Tokens.padding.medium
                onClicked: root.nState.openSubPage(3) // Colours page
            }
        }

        SectionHeader {
            text: Tr.tr("Wallpaper")
        }

        ToggleRow {
            Layout.topMargin: -parent.spacing

            first: true
            last: !Config.background.wallpaperEnabled
            text: Tr.tr("Display wallpaper")
            checked: Config.background.wallpaperEnabled
            onToggled: GlobalConfig.background.wallpaperEnabled = checked
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            visible: Config.background.wallpaperEnabled
            last: true
            icon: "animation"
            label: Tr.tr("Wallpaper transition")
            value: (OrionConfig.wallpaperTransitionMs - 400) / 4000
            valueLabel: `${(OrionConfig.wallpaperTransitionMs / 1000).toFixed(1)}s`
            onMoved: v => OrionConfig.setWallpaperTransitionMs(Math.round((400 + Math.max(0, Math.min(1, v)) * 4000) / 100) * 100)
        }

        SectionHeader {
            text: Tr.tr("ASCII art")
            visible: Config.background.wallpaperEnabled
        }

        ToggleRow {
            Layout.topMargin: -parent.spacing

            visible: Config.background.wallpaperEnabled
            first: true
            last: !OrionConfig.asciiWallpaper
            text: Tr.tr("ASCII wallpaper")
            subtext: Wallpapers.asciiGenerating ? Tr.tr("Generating detailed ASCII...") : Tr.tr("Render current wallpaper as high-detail TrueColor ASCII art")
            checked: OrionConfig.asciiWallpaper
            disabled: !Config.background.wallpaperEnabled
            onToggled: OrionConfig.setAsciiWallpaper(checked)
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            visible: Config.background.wallpaperEnabled && OrionConfig.asciiWallpaper
            icon: "grain"
            label: Tr.tr("ASCII detail")
            value: Math.max(0, ["low", "medium", "high", "ultra"].indexOf(OrionConfig.asciiDensity)) / 3
            valueLabel: {
                switch (OrionConfig.asciiDensity) {
                case "low":
                    return Tr.tr("Low");
                case "medium":
                    return Tr.tr("Medium");
                case "ultra":
                    return Tr.tr("Ultra");
                default:
                    return Tr.tr("High");
                }
            }
            onMoved: v => {
                const levels = ["low", "medium", "high", "ultra"];
                const idx = Math.max(0, Math.min(3, Math.round(v * 3)));
                OrionConfig.setAsciiDensity(levels[idx]);
            }
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            visible: Config.background.wallpaperEnabled && OrionConfig.asciiWallpaper
            last: true
            text: Tr.tr("ASCII color")
            subtext: OrionConfig.asciiColorMode === "truecolor" ? Tr.tr("TrueColor from wallpaper") : Tr.tr("Monochrome using theme accent")
            checked: OrionConfig.asciiColorMode === "truecolor"
            onToggled: OrionConfig.setAsciiColorMode(checked ? "truecolor" : "mono")
        }

        SectionHeader {
            text: Tr.tr("Appearance & glass")
        }

        ToggleRow {
            Layout.topMargin: -parent.spacing

            first: true
            text: Tr.tr("Dark theme")
            checked: !Colours.light
            onToggled: Colours.setMode(checked ? "dark" : "light")
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            last: !Colours.transparency.enabled
            text: Tr.tr("Transparency")
            // TRANSLATORS: %1/%2 = opacity values from 0 to 1 for the base surface and layered surfaces
            subtext: Tr.tr("Base %1, layers %2").arg(Colours.transparency.base).arg(Colours.transparency.layers)
            checked: Colours.transparency.enabled
            onToggled: GlobalConfig.appearance.transparency.enabled = checked
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            visible: Colours.transparency.enabled
            icon: "opacity"
            label: Tr.tr("Surface opacity")
            value: GlobalConfig.appearance.transparency.base
            valueLabel: `${Math.round(GlobalConfig.appearance.transparency.base * 100)}%`
            onMoved: v => GlobalConfig.appearance.transparency.base = Math.round(Math.max(0, Math.min(1, v)) * 100) / 100
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            visible: Colours.transparency.enabled
            icon: "layers"
            label: Tr.tr("Card opacity")
            value: GlobalConfig.appearance.transparency.layers
            valueLabel: `${Math.round(GlobalConfig.appearance.transparency.layers * 100)}%`
            onMoved: v => GlobalConfig.appearance.transparency.layers = Math.round(Math.max(0, Math.min(1, v)) * 100) / 100
        }

        RowButton {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            visible: Colours.transparency.enabled
            last: true
            icon: "restart_alt"
            text: Tr.tr("Reset opacity")
            subtext: Tr.tr("Restore default opacity (70% surface / 40% cards)")
            disabled: Math.round(GlobalConfig.appearance.transparency.base * 100) === 70 && Math.round(GlobalConfig.appearance.transparency.layers * 100) === 40
            onClicked: {
                GlobalConfig.appearance.transparency.base = 0.7;
                GlobalConfig.appearance.transparency.layers = 0.4;
            }
        }

        SectionHeader {
            text: Tr.tr("Window layout")
        }

        StepperRow {
            Layout.topMargin: -parent.spacing

            first: true
            label: Tr.tr("Window gap")
            subtext: Tr.tr("Spacing between tiled windows in pixels")
            from: 0
            to: 32
            stepSize: 1
            value: OrionConfig.gapsIn
            onMoved: v => OrionConfig.setGaps(Math.round(v), OrionConfig.gapsOut)
        }

        StepperRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            label: Tr.tr("Screen edge gap")
            subtext: Tr.tr("Margin between tiled windows and screen edges")
            from: 0
            to: 48
            stepSize: 1
            value: OrionConfig.gapsOut
            onMoved: v => OrionConfig.setGaps(OrionConfig.gapsIn, Math.round(v))
        }

        RowButton {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing

            last: true
            icon: "restart_alt"
            text: Tr.tr("Reset window gaps")
            subtext: Tr.tr("Restore default spacing (%1 px / %2 px)").arg(OrionConfig.defaultGapsIn).arg(OrionConfig.defaultGapsOut)
            disabled: !OrionConfig.hasCustomGaps
            onClicked: OrionConfig.resetGaps()
        }
    }
}
