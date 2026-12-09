pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.components.filedialog
import qs.modules.nexus.common
import qs.services
import qs.utils

PageBase {
    id: root

    title: Tr.tr("Dashboard")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // General
        SectionHeader {
            first: true
            text: Tr.tr("General")
        }

        ToggleRow {
            first: true
            text: Tr.trCtx("Enabled", "toggle label")
            checked: Config.dashboard.enabled
            onToggled: GlobalConfig.dashboard.enabled = checked
        }

        ToggleRow {
            text: Tr.tr("Show on hover")
            subtext: Tr.tr("Reveal when the cursor reaches the screen edge")
            checked: Config.dashboard.showOnHover
            onToggled: GlobalConfig.dashboard.showOnHover = checked
        }

        ToggleRow {
            last: true
            text: Tr.tr("Show clock seconds")
            subtext: Tr.tr("Display seconds for the clock in the main panel")
            checked: Config.dashboard.showClockSeconds
            onToggled: GlobalConfig.dashboard.showClockSeconds = checked
        }

        // Dashboard mascot
        SectionHeader {
            text: Tr.tr("Dashboard mascot")
        }

        ConnectedRect {
            first: true
            Layout.fillWidth: true
            implicitHeight: mascotContent.implicitHeight + Tokens.padding.large * 2

            ColumnLayout {
                id: mascotContent

                anchors.fill: parent
                anchors.margins: Tokens.padding.large
                spacing: Tokens.spacing.medium

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.medium

                    StyledRect {
                        implicitWidth: 56
                        implicitHeight: 56
                        radius: Tokens.rounding.large
                        color: Colours.palette.m3surfaceContainerHigh

                        AnimatedImage {
                            anchors.fill: parent
                            anchors.margins: Tokens.padding.extraSmall
                            source: Paths.absolutePath(Config.paths.mediaGif)
                            playing: true
                            asynchronous: true
                            fillMode: AnimatedImage.PreserveAspectFit
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Tokens.spacing.extraSmall

                        StyledText {
                            Layout.fillWidth: true
                            text: Tr.tr("Active character")
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: Config.paths.mediaGif.split("/").pop()
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.body.small
                            elide: Text.ElideMiddle
                        }
                    }
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.small

                    Repeater {
                        model: OrionConfig.builtinMediaGifs

                        StyledRect {
                            id: builtinCard

                            required property var modelData
                            readonly property bool isActive: Config.paths.mediaGif === modelData.path

                            implicitWidth: 88
                            implicitHeight: 92
                            radius: Tokens.rounding.large
                            color: Colours.palette.m3surfaceContainerHigh
                            border.width: isActive ? 2 : 1
                            border.color: isActive ? Colours.palette.m3primary : Colours.palette.m3outlineVariant

                            StateLayer {
                                anchors.fill: parent
                                radius: builtinCard.radius
                                onClicked: OrionConfig.setMediaGif(builtinCard.modelData.path)
                            }

                            AnimatedImage {
                                anchors.top: parent.top
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.topMargin: Tokens.padding.small
                                width: 48
                                height: 48
                                source: Paths.absolutePath(builtinCard.modelData.path)
                                playing: true
                                asynchronous: true
                                fillMode: AnimatedImage.PreserveAspectFit
                            }

                            StyledText {
                                anchors.bottom: parent.bottom
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.margins: Tokens.padding.small
                                text: builtinCard.modelData.name
                                horizontalAlignment: Text.AlignHCenter
                                font: Tokens.font.body.small
                                elide: Text.ElideRight
                            }
                        }
                    }

                    Repeater {
                        model: OrionConfig.mediaGifRev >= 0 ? OrionConfig.customMediaGifs : []

                        StyledRect {
                            id: card

                            required property string modelData
                            readonly property bool isActive: Config.paths.mediaGif === modelData

                            implicitWidth: 88
                            implicitHeight: 92
                            radius: Tokens.rounding.large
                            color: Colours.palette.m3surfaceContainerHigh
                            border.width: isActive ? 2 : 1
                            border.color: isActive ? Colours.palette.m3primary : Colours.palette.m3outlineVariant

                            StateLayer {
                                anchors.fill: parent
                                radius: card.radius
                                onClicked: OrionConfig.setMediaGif(card.modelData)
                            }

                            AnimatedImage {
                                anchors.top: parent.top
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.topMargin: Tokens.padding.small
                                width: 48
                                height: 48
                                source: Paths.absolutePath(card.modelData)
                                playing: true
                                asynchronous: true
                                fillMode: AnimatedImage.PreserveAspectFit
                            }

                            StyledText {
                                anchors.bottom: parent.bottom
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.margins: Tokens.padding.small
                                text: card.modelData.split("/").pop()
                                horizontalAlignment: Text.AlignHCenter
                                font: Tokens.font.body.small
                                elide: Text.ElideRight
                            }

                            IconButton {
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.margins: Tokens.padding.extraSmall
                                icon: "close"
                                type: IconButton.Text
                                scale: 0.65
                                transformOrigin: Item.TopRight
                                onClicked: OrionConfig.removeCustomMediaGif(card.modelData)
                            }
                        }
                    }
                }
            }
        }

        RowButton {
            icon: "add_photo_alternate"
            text: Tr.tr("Add custom GIF")
            subtext: Tr.tr("Pick a GIF, WebP or PNG from your files")
            onClicked: mascotDialog.open()
        }

        FileDialog {
            id: mascotDialog

            title: Tr.tr("Select a mascot GIF")
            filterLabel: Tr.tr("Animated images")
            filters: ["gif", "webp", "apng", "png"]
            onAccepted: path => OrionConfig.addCustomMediaGif(path)
        }

        RowButton {
            last: true
            icon: "restart_alt"
            text: Tr.tr("Reset mascot")
            subtext: Tr.tr("Restore default Bongo Cat animation")
            disabled: Config.paths.mediaGif === OrionConfig.defaultMediaGif
            onClicked: OrionConfig.resetMediaGif()
        }

        // Tabs
        SectionHeader {
            text: Tr.tr("Tabs")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Dashboard")
            checked: Config.dashboard.showDashboard
            onToggled: GlobalConfig.dashboard.showDashboard = checked
        }

        ToggleRow {
            text: Tr.tr("Media")
            checked: Config.dashboard.showMedia
            onToggled: GlobalConfig.dashboard.showMedia = checked
        }

        ToggleRow {
            text: Tr.tr("Performance")
            checked: Config.dashboard.showPerformance
            onToggled: GlobalConfig.dashboard.showPerformance = checked
        }

        ToggleRow {
            last: true
            text: Tr.tr("Weather")
            checked: Config.dashboard.showWeather
            onToggled: GlobalConfig.dashboard.showWeather = checked
        }

        // Performance widgets
        SectionHeader {
            text: Tr.tr("Performance widgets")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Battery")
            checked: Config.dashboard.performance.showBattery
            onToggled: GlobalConfig.dashboard.performance.showBattery = checked
        }

        ToggleRow {
            text: Tr.tr("GPU")
            checked: Config.dashboard.performance.showGpu
            onToggled: GlobalConfig.dashboard.performance.showGpu = checked
        }

        ToggleRow {
            text: Tr.tr("CPU")
            checked: Config.dashboard.performance.showCpu
            onToggled: GlobalConfig.dashboard.performance.showCpu = checked
        }

        ToggleRow {
            text: Tr.tr("Memory")
            checked: Config.dashboard.performance.showMemory
            onToggled: GlobalConfig.dashboard.performance.showMemory = checked
        }

        ToggleRow {
            text: Tr.tr("Storage")
            checked: Config.dashboard.performance.showStorage
            onToggled: GlobalConfig.dashboard.performance.showStorage = checked
        }

        ToggleRow {
            last: true
            text: Tr.tr("Network")
            checked: Config.dashboard.performance.showNetwork
            onToggled: GlobalConfig.dashboard.performance.showNetwork = checked
        }

        // Behaviour
        SectionHeader {
            text: Tr.tr("Behaviour")
        }

        StepperRow {
            first: true
            last: true
            label: Tr.tr("Drag threshold")
            subtext: Tr.tr("Pixels dragged before the dashboard opens")
            value: Config.dashboard.dragThreshold
            from: 0
            to: 200
            stepSize: 5
            onMoved: v => GlobalConfig.dashboard.dragThreshold = v
        }
    }
}
