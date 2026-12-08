pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common

PageBase {
    id: root

    readonly property list<MenuItem> schemeItems: [
        MenuItem {
            value: "dynamic"
            text: Tr.tr("Dynamic (Wallpaper)")
            icon: "palette"
        },
        MenuItem {
            value: "catppuccin"
            text: Tr.tr("Catppuccin")
            icon: "palette"
        },
        MenuItem {
            value: "dracula"
            text: Tr.tr("Dracula")
            icon: "palette"
        },
        MenuItem {
            value: "nord"
            text: Tr.tr("Nord")
            icon: "palette"
        },
        MenuItem {
            value: "tokyonight"
            text: Tr.tr("Tokyo Night")
            icon: "palette"
        },
        MenuItem {
            value: "rosepine"
            text: Tr.tr("Rose Pine")
            icon: "palette"
        },
        MenuItem {
            value: "gruvbox"
            text: Tr.tr("Gruvbox")
            icon: "palette"
        },
        MenuItem {
            value: "everforest"
            text: Tr.tr("Everforest")
            icon: "palette"
        },
        MenuItem {
            value: "onedark"
            text: Tr.tr("One Dark")
            icon: "palette"
        },
        MenuItem {
            value: "caelestia"
            text: Tr.tr("Caelestia")
            icon: "palette"
        },
        MenuItem {
            value: "solarized"
            text: Tr.tr("Solarized")
            icon: "palette"
        }
    ]

    title: Tr.tr("Colours")
    isSubPage: true

    component ColourRoleRow: ConnectedRect {
        id: rowRoot

        required property string role
        required property string title
        required property string subtext
        required property color activeColor
        required property string customHex
        required property list<string> swatches

        Layout.fillWidth: true
        implicitHeight: content.implicitHeight + Tokens.padding.medium * 2

        ColumnLayout {
            id: content

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            anchors.leftMargin: Tokens.padding.largeIncreased
            anchors.rightMargin: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.small

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.medium

                StyledRect {
                    implicitWidth: 28
                    implicitHeight: 28
                    radius: Tokens.rounding.full
                    color: rowRoot.activeColor
                    border.width: 1
                    border.color: Colours.palette.m3outlineVariant
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    StyledText {
                        Layout.fillWidth: true
                        text: rowRoot.title
                        font: Tokens.font.body.small
                        elide: Text.ElideRight
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: rowRoot.subtext
                        color: Colours.palette.m3outline
                        font: Tokens.font.label.small
                        elide: Text.ElideRight
                    }
                }

                StyledTextField {
                    Layout.preferredWidth: 108
                    type: StyledTextField.Filled
                    verticalPadding: Tokens.padding.small
                    horizontalPadding: Tokens.padding.medium
                    maximumLength: 7
                    text: rowRoot.customHex !== "" ? rowRoot.customHex : rowRoot.activeColor.toString()
                    validate: /^#?[0-9a-fA-F]{6}$/
                    onEditingFinished: {
                        if (text.trim() === "")
                            OrionConfig.setCustomColour(rowRoot.role, "");
                        else if (valid)
                            OrionConfig.setCustomColour(rowRoot.role, text);
                    }
                }

                IconButton {
                    icon: "restart_alt"
                    type: IconButton.Text
                    visible: rowRoot.customHex !== ""
                    onClicked: OrionConfig.setCustomColour(rowRoot.role, "")
                }
            }

            Flow {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                Repeater {
                    model: rowRoot.swatches

                    StyledRect {
                        id: swatch

                        required property string modelData

                        readonly property bool isSelected: rowRoot.customHex !== "" && rowRoot.customHex.toLowerCase() === modelData.toLowerCase()

                        implicitWidth: 26
                        implicitHeight: 26
                        radius: Tokens.rounding.full
                        color: modelData
                        border.width: isSelected ? 2 : 1
                        border.color: isSelected ? Colours.palette.m3onSurface : Colours.palette.m3outlineVariant

                        StateLayer {
                            onClicked: OrionConfig.setCustomColour(rowRoot.role, swatch.modelData)
                        }
                    }
                }
            }
        }
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Scheme")
        }

        SelectRow {
            first: true
            label: Tr.tr("Colour scheme")
            subtext: Tr.tr("Base palette applied across the shell")
            menuItems: root.schemeItems
            active: root.schemeItems.find(i => i.value === Colours.scheme) ?? root.schemeItems[0]
            onSelected: item => Colours.setScheme(item.value)
        }

        ToggleRow {
            last: true
            text: Tr.tr("Dark theme")
            subtext: Tr.tr("Switch between dark and light base modes")
            checked: !Colours.light
            onToggled: Colours.setMode(checked ? "dark" : "light")
        }

        SectionHeader {
            text: Tr.tr("System colours")
        }

        ConnectedRect {
            first: true
            Layout.fillWidth: true
            implicitHeight: previewRow.implicitHeight + Tokens.padding.medium * 2

            RowLayout {
                id: previewRow

                anchors.fill: parent
                anchors.margins: Tokens.padding.medium
                spacing: Tokens.spacing.small

                Repeater {
                    model: [
                        {
                            label: Tr.tr("Primary"),
                            colour: Colours.palette.m3primary
                        },
                        {
                            label: Tr.tr("Secondary"),
                            colour: Colours.palette.m3secondary
                        },
                        {
                            label: Tr.tr("Tertiary"),
                            colour: Colours.palette.m3tertiary
                        },
                        {
                            label: Tr.tr("Surface"),
                            colour: Colours.palette.m3surface
                        },
                        {
                            label: Tr.tr("Text"),
                            colour: Colours.palette.m3onSurface
                        }
                    ]

                    StyledRect {
                        required property var modelData

                        Layout.fillWidth: true
                        implicitHeight: previewLabel.implicitHeight + Tokens.padding.small * 2
                        radius: Tokens.rounding.full
                        color: modelData.colour

                        StyledText {
                            id: previewLabel

                            anchors.centerIn: parent
                            text: modelData.label
                            color: Colours.on(modelData.colour)
                            font: Tokens.font.label.small
                        }
                    }
                }
            }
        }

        ColourRoleRow {
            role: "primary"
            title: Tr.tr("Primary accent")
            subtext: Tr.tr("Main accent colour, active buttons & highlights")
            activeColor: Colours.palette.m3primary
            customHex: OrionConfig.customPrimary
            swatches: ["#c2c1ff", "#7aa2f7", "#38bdf8", "#34d399", "#fbbf24", "#fb7185", "#c084fc", "#f43f5e", "#f4f4f5"]
        }

        ColourRoleRow {
            role: "secondary"
            title: Tr.tr("Secondary accent")
            subtext: Tr.tr("Secondary controls, pills & sliders")
            activeColor: Colours.palette.m3secondary
            customHex: OrionConfig.customSecondary
            swatches: ["#c6c4e0", "#94a3b8", "#a5b4fc", "#5eead4", "#86efac", "#fdba74", "#fda4af", "#d8b4fe"]
        }

        ColourRoleRow {
            role: "tertiary"
            title: Tr.tr("Tertiary accent")
            subtext: Tr.tr("Complementary accents & badges")
            activeColor: Colours.palette.m3tertiary
            customHex: OrionConfig.customTertiary
            swatches: ["#f5b2e0", "#fcd34d", "#6ee7b7", "#fb923c", "#a78bfa", "#60a5fa", "#f87171", "#a3e635"]
        }

        ColourRoleRow {
            role: "surface"
            title: Tr.tr("Surface & background")
            subtext: Tr.tr("Base tint for bar, drawers, launcher & cards")
            activeColor: Colours.palette.m3surface
            customHex: OrionConfig.customSurface
            swatches: ["#131317", "#18181b", "#0f172a", "#111a16", "#1c1917", "#191114", "#09090b", "#f4f5f7"]
        }

        ColourRoleRow {
            last: true
            role: "onSurface"
            title: Tr.tr("Text & icons")
            subtext: Tr.tr("Foreground labels, clock & glyphs")
            activeColor: Colours.palette.m3onSurface
            customHex: OrionConfig.customOnSurface
            swatches: ["#ffffff", "#f1f5f9", "#e5e1e7", "#f5efe6", "#ecfdf5", "#18181b"]
        }

        SectionHeader {
            text: Tr.tr("Reset")
        }

        RowButton {
            first: true
            last: true
            icon: "restart_alt"
            text: Tr.tr("Reset custom colours")
            subtext: Tr.tr("Restore all colours from the active scheme")
            disabled: !OrionConfig.hasCustomColours
            onClicked: OrionConfig.resetCustomColours()
        }
    }
}
