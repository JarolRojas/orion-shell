pragma ComponentBehavior: Bound

import "popouts" as BarPopouts
import "components"
import "components/workspaces"
import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import qs.components
import qs.services

ColumnLayout {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState
    required property BarPopouts.Wrapper popouts
    required property bool fullscreen
    readonly property int vPadding: Tokens.padding.large

    function closeTray(): void {
        if (!Config.bar.tray.compact)
            return;

        for (let i = 0; i < repeater.count; i++) {
            const tray = (repeater.itemAt(i) as EntryWrapper)?.item as Tray;
            if (tray)
                tray.expanded = false;
        }
    }

    function checkPopout(y: real): void {
        popouts.shortcutOpen = false;

        const ch = childAt(width / 2, y) as EntryWrapper;

        if (ch?.entryId !== "tray")
            closeTray();

        if (!ch) {
            popouts.hasCurrent = false;
            return;
        }

        const id = ch.entryId;
        const top = ch.y;

        if (id === "statusIcons" && Config.bar.popouts.statusIcons) {
            const clipBtn = (ch.item as ColumnLayout).clipboardBtn;
            const statusItem = (ch.item as ColumnLayout).statusIcons;
            const clipY = mapToItem(clipBtn, width / 2, y).y;
            if (clipBtn.visible && clipY >= 0 && clipY <= clipBtn.implicitHeight) {
                popouts.currentName = "clipboard";
                popouts.shortcutOpen = false;
                popouts.currentCenter = Qt.binding(() => clipBtn.mapToItem(root, 0, clipBtn.implicitHeight / 2).y);
                popouts.hasCurrent = true;
            } else {
                const items = statusItem.items;
                const icon = items.childAt(items.width / 2, mapToItem(items, 0, y).y);
                if (icon) {
                    popouts.currentName = icon.name;
                    popouts.currentCenter = Qt.binding(() => icon.mapToItem(root, 0, icon.implicitHeight / 2).y);
                    popouts.hasCurrent = true;
                }
            }
        } else if (id === "tray" && Config.bar.popouts.tray) {
            const tray = ch.item as Tray;
            if (!Config.bar.tray.compact || (tray.expanded && !tray.expandIcon.contains(mapToItem(tray.expandIcon, tray.implicitWidth / 2, y)))) {
                const index = Math.floor(((y - top - tray.padding * 2 + tray.spacing) / tray.layout.implicitHeight) * tray.items.count);
                const trayItem = tray.items.itemAt(index);
                if (trayItem) {
                    popouts.currentName = `traymenu${index}`;
                    popouts.currentCenter = Qt.binding(() => trayItem.mapToItem(root, 0, trayItem.implicitHeight / 2).y);
                    popouts.hasCurrent = true;
                } else {
                    popouts.hasCurrent = false;
                }
            } else {
                popouts.hasCurrent = false;
                tray.expanded = true;
            }
        } else if (id === "activeWindow" && Config.bar.popouts.activeWindow && Config.bar.activeWindow.showOnHover) {
            popouts.currentName = id.toLowerCase();
            popouts.currentCenter = (ch.item as Item).mapToItem(root, 0, (ch.item as Item).implicitHeight / 2).y ?? 0;
            popouts.hasCurrent = true;
        } else if (id === "clock") {
            popouts.currentName = "clock";
            popouts.currentCenter = Qt.binding(() => (ch.item as Item).mapToItem(root, 0, (ch.item as Item).implicitHeight / 2).y);
            popouts.hasCurrent = true;
        }
    }

    function handleWheel(y: real, angleDelta: point): void {
        const ch = childAt(width / 2, y) as EntryWrapper;
        if (ch?.entryId === "workspaces" && Config.bar.scrollActions.workspaces) {
            // Workspace scroll
            const mon = Hypr.monitorFor(screen);
            const specialWs = mon?.lastIpcObject.specialWorkspace.name;
            if (specialWs?.length > 0)
                return;
            if (angleDelta.y < 0 || mon.activeWorkspace?.id > 1)
                Hypr.dispatch(Hypr.usingLua ? `hl.dsp.focus({ workspace = "r${angleDelta.y > 0 ? "-" : "+"}1" })` : `workspace r${angleDelta.y > 0 ? "-" : "+"}1`);
        } else if (y < screen.height / 2 && Config.bar.scrollActions.volume) {
            // Volume scroll on top half
            if (angleDelta.y > 0)
                Audio.incrementVolume();
            else if (angleDelta.y < 0)
                Audio.decrementVolume();
        } else if (Config.bar.scrollActions.brightness) {
            // Brightness scroll on bottom half
            const monitor = Brightness.getMonitorForScreen(screen);
            if (angleDelta.y > 0)
                monitor.setBrightness(monitor.brightness + GlobalConfig.services.brightnessIncrement);
            else if (angleDelta.y < 0)
                monitor.setBrightness(monitor.brightness - GlobalConfig.services.brightnessIncrement);
        }
    }

    spacing: Tokens.spacing.medium

    Repeater {
        id: repeater

        model: ScriptModel {
            values: root.Config.bar.entries.values.filter(e => e.enabled)
        }

        DelegateChooser {
            role: "id"

            DelegateChoice {
                roleValue: "spacer"
                delegate: EntryWrapper {
                    Layout.fillHeight: true
                }
            }
            DelegateChoice {
                roleValue: "logo"
                delegate: EntryWrapper {
                    OsIcon {
                        objectName: "taskbarLogo"
                    }
                }
            }
            DelegateChoice {
                roleValue: "workspaces"
                delegate: EntryWrapper {
                    ColumnLayout {
                        id: wsCol

                        spacing: exitHiddenBtn.visible ? Tokens.spacing.small : 0

                        readonly property bool onSpecial: (Hypr.monitorFor(root.screen)?.lastIpcObject.specialWorkspace?.name ?? "") !== "" && !root.fullscreen

                        Workspaces {
                            Layout.alignment: Qt.AlignHCenter
                            objectName: "taskbarWorkspaces"
                            screen: root.screen
                            fullscreen: root.fullscreen
                        }

                        StyledRect {
                            id: exitHiddenBtn

                            Layout.alignment: Qt.AlignHCenter
                            implicitWidth: Tokens.sizes.bar.innerWidth
                            implicitHeight: wsCol.onSpecial ? Tokens.sizes.bar.innerWidth : 0
                            radius: Tokens.rounding.full
                            color: Colours.palette.m3tertiary
                            opacity: wsCol.onSpecial ? 1 : 0
                            visible: opacity > 0
                            clip: true

                            Behavior on implicitHeight {
                                Anim {}
                            }

                            Behavior on opacity {
                                Anim {
                                    type: Anim.DefaultEffects
                                }
                            }

                            StateLayer {
                                color: Colours.palette.m3onTertiary
                                onClicked: Hypr.closeSpecial(root.screen)
                            }

                            MaterialIcon {
                                anchors.centerIn: parent
                                text: "logout"
                                color: Colours.palette.m3onTertiary
                                fontStyle: Tokens.font.icon.medium
                            }
                        }
                    }
                }
            }
            DelegateChoice {
                roleValue: "activeWindow"
                delegate: EntryWrapper {
                    ActiveWindow {
                        objectName: "taskbarActiveWindow"
                        bar: root
                        monitor: Brightness.getMonitorForScreen(root.screen)
                    }
                }
            }
            DelegateChoice {
                roleValue: "tray"
                delegate: EntryWrapper {
                    Tray {
                        objectName: "taskbarTray"
                    }
                }
            }
            DelegateChoice {
                roleValue: "clock"
                delegate: EntryWrapper {
                    Clock {
                        objectName: "taskbarClock"
                    }
                }
            }
            DelegateChoice {
                roleValue: "statusIcons"
                delegate: EntryWrapper {
                    ColumnLayout {
                        id: statusCol

                        property alias clipboardBtn: clipboardBtn
                        property alias statusIcons: statusIcons

                        spacing: clipboardBtn.visible ? Tokens.spacing.medium : 0

                        Binding {
                            when: clipboardBtn.visible
                            target: root.popouts
                            property: "clipboardCenter"
                            value: {
                                // Reference layout geometry so QML re-evaluates when bar layout updates
                                void statusCol.y;
                                void clipboardBtn.y;
                                void root.height;
                                return clipboardBtn.mapToItem(root, 0, clipboardBtn.implicitHeight / 2).y;
                            }
                        }

                        StyledRect {
                            id: clipboardBtn

                            Layout.alignment: Qt.AlignHCenter
                            visible: OrionConfig.clipboardEnabled && OrionConfig.clipboardShowInBar
                            implicitWidth: Tokens.sizes.bar.innerWidth
                            implicitHeight: visible ? Tokens.sizes.bar.innerWidth : 0
                            radius: Tokens.rounding.full
                            color: Colours.tPalette.m3surfaceContainer

                            MaterialIcon {
                                anchors.centerIn: parent
                                text: "content_paste"
                                color: Colours.palette.m3secondary
                                fontStyle: Tokens.font.icon.medium
                                fill: 1
                            }
                        }

                        StatusIcons {
                            id: statusIcons

                            Layout.alignment: Qt.AlignHCenter
                            objectName: "taskbarStatusIcons"
                        }
                    }
                }
            }
            DelegateChoice {
                roleValue: "power"
                delegate: EntryWrapper {
                    Power {
                        objectName: "taskbarPowerButton"
                        screenState: root.screenState
                    }
                }
            }
        }
    }

    component EntryWrapper: Item {
        required property var modelData
        required property int index
        default property Item item
        readonly property string entryId: modelData.id

        Layout.topMargin: index === 0 ? root.vPadding : 0
        Layout.bottomMargin: index === repeater.count - 1 ? root.vPadding : 0
        Layout.alignment: Qt.AlignHCenter

        implicitWidth: item?.implicitWidth ?? 0
        implicitHeight: item?.implicitHeight ?? 0

        children: item
    }
}
