pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.modules.nexus.common
import qs.services

PageBase {
    id: root

    title: Tr.tr("Tray")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        ToggleRow {
            first: true
            text: Tr.trCtx("Background", "taskbar tray: draw a background behind the tray")
            checked: Config.bar.tray.background
            onToggled: GlobalConfig.bar.tray.background = checked
        }

        ToggleRow {
            // TRANSLATORS: tint system tray icons with the theme accent colour
            text: Tr.tr("Recolour icons")
            checked: Config.bar.tray.recolour
            onToggled: GlobalConfig.bar.tray.recolour = checked
        }

        ToggleRow {
            text: Tr.trCtx("Compact", "taskbar tray layout")
            checked: Config.bar.tray.compact
            onToggled: GlobalConfig.bar.tray.compact = checked
        }

        ToggleRow {
            last: true
            text: Tr.tr("Popout on hover")
            subtext: Tr.tr("Show the tray menu popout when hovering")
            checked: Config.bar.popouts.tray
            onToggled: GlobalConfig.bar.popouts.tray = checked
        }

        SectionHeader {
            text: Tr.tr("Applications")
        }

        Repeater {
            id: trayAppsRepeater

            model: ScriptModel {
                values: SystemTray.items.values
            }

            delegate: ToggleRow {
                required property int index
                required property SystemTrayItem modelData

                first: index === 0
                text: modelData.title || modelData.id
                subtext: `${modelData.id} · ${modelData.status === Status.Passive ? Tr.tr("Passive") : Tr.tr("Active")}`
                checked: OrionConfig.trayFilterRev >= 0 && OrionConfig.isTrayItemVisible(modelData)
                onToggled: OrionConfig.setTrayItemVisible(modelData.id, checked)
            }
        }

        ConnectedRect {
            visible: trayAppsRepeater.count === 0
            first: true
            Layout.fillWidth: true
            implicitHeight: emptyLabel.implicitHeight + Tokens.padding.large * 2

            StyledText {
                id: emptyLabel

                anchors.centerIn: parent
                text: Tr.tr("No tray applications currently running")
                color: Colours.palette.m3outline
                font: Tokens.font.body.small
            }
        }

        RowButton {
            last: true
            icon: "restart_alt"
            text: Tr.tr("Reset app visibility")
            subtext: Tr.tr("Restore default active-only tray filtering")
            disabled: !OrionConfig.hasCustomTrayFilters
            onClicked: OrionConfig.resetTrayFilters()
        }
    }
}
