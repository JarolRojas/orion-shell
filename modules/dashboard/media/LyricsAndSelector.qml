import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.utils

Item {
    id: root

    required property ScreenState screenState

    ColumnLayout {
        id: layout

        anchors.fill: parent
        anchors.leftMargin: Tokens.padding.medium
        spacing: Tokens.spacing.medium

        RowLayout {
            Layout.bottomMargin: -Tokens.spacing.medium
            spacing: Tokens.spacing.medium
            z: 1

            MaterialIcon {
                Layout.topMargin: Math.round(fontInfo.pointSize * 0.12)
                text: OrionConfig.showMediaLyrics ? "lyrics" : "music_note"
                fontStyle: Tokens.font.icon.medium
            }

            StyledText {
                Layout.fillWidth: true
                text: OrionConfig.showMediaLyrics ? Tr.tr("Lyrics") : Tr.tr("Mascot")
                font: Tokens.font.title.medium
            }

            IconButton {
                isRound: true
                type: IconButton.Text
                icon: OrionConfig.showMediaLyrics ? "visibility_off" : "lyrics"
                font: Tokens.font.icon.medium
                onClicked: OrionConfig.toggleMediaLyrics()
            }

            LyricsInfo {
                visible: OrionConfig.showMediaLyrics
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            LyricList {
                anchors.fill: parent
                opacity: OrionConfig.showMediaLyrics ? 1 : 0
                visible: opacity > 0

                Behavior on opacity {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }
            }

            AnimatedImage {
                id: mediaMascot

                anchors.fill: parent
                anchors.margins: Tokens.padding.large
                opacity: OrionConfig.showMediaLyrics ? 0 : 1
                visible: opacity > 0
                playing: (Players.active?.isPlaying ?? false) && !OrionConfig.showMediaLyrics
                source: Paths.absolutePath(Config.paths.mediaGif)
                asynchronous: true
                fillMode: AnimatedImage.PreserveAspectFit
                scale: mediaMascotArea.containsMouse ? 1.06 : 1.0

                Behavior on opacity {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }

                Behavior on scale {
                    Anim {}
                }

                MouseArea {
                    id: mediaMascotArea

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: OrionConfig.cycleMediaGif()
                }
            }
        }

        SplitButton {
            Layout.alignment: Qt.AlignHCenter

            type: SplitButton.Tonal
            disabled: !Players.list.length
            active: menuItems.find(m => m.modelData === Players.active) ?? menuItems[0] ?? null
            menu.onItemSelected: item => Players.manualActive = (item as PlayerItem).modelData

            menuItems: playerList.instances
            fallbackIcon: "music_off"
            fallbackText: Tr.trCtx("No players", "no media players active")

            minLeftWidth: layout.width - expandBtn.implicitWidth - spacing
            label.Layout.maximumWidth: minLeftWidth - iconLabel.implicitWidth - textRow.spacing - textRow.anchors.horizontalCenterOffset / 2 - horizontalPadding * 2
            label.elide: Text.ElideRight

            stateLayer.disabled: !Players.active
            stateLayer.onClicked: {
                const p = Players.active;
                if (!p)
                    return;
                const focused = Hypr.focusPlayer(p.desktopEntry ?? "", p.identity ?? "", Players.getIdentity(p));
                if (!focused && p.canRaise)
                    p.raise();
                root.screenState.dashboard = false;
            }
            menuOnTop: true

            Variants {
                id: playerList

                model: Players.list

                PlayerItem {}
            }
        }
    }

    component PlayerItem: MenuItem {
        required property MprisPlayer modelData

        readonly property string resolvedIcon: {
            const entry = DesktopEntries.heuristicLookup(modelData.desktopEntry || "") ?? DesktopEntries.heuristicLookup(modelData.identity || "") ?? DesktopEntries.heuristicLookup(Players.getIdentity(modelData) || "");
            return entry?.icon ? Quickshell.iconPath(entry.icon, true) : "";
        }

        imageIcon: resolvedIcon
        icon: resolvedIcon ? "" : "music_note"
        activeIcon: resolvedIcon ? "" : "music_note"
        trailingIcon: modelData === Players.active ? "check" : ""
        text: Players.getIdentity(modelData)
    }
}
