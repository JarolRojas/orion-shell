pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services

Item {
    id: root

    required property PopoutState popouts

    property string query: ""
    property string filterMode: "all"
    property string copiedId: ""
    readonly property var filteredItems: {
        const normalizedQuery = query.trim().toLowerCase();
        return (Clipboard.revision >= 0 ? Clipboard.items : []).filter(item => {
            const isImg = Boolean(item.isImage);
            if (filterMode === "image" && !isImg)
                return false;
            if (filterMode === "text" && isImg)
                return false;
            if (!normalizedQuery)
                return true;
            return `${String(item.preview ?? "")} ${String(item.meta ?? "")}`.toLowerCase().includes(normalizedQuery);
        });
    }

    function copyItem(item: var): void {
        if (!item)
            return;

        Clipboard.copyItem(item.id);
        copiedId = item.id;
        copiedTimer.restart();
        if (OrionConfig.clipboardCloseOnCopy) {
            popouts.hasCurrent = false;
            popouts.shortcutOpen = false;
        }
    }

    Component.onCompleted: {
        Clipboard.refresh();
        if (popouts.shortcutOpen)
            Qt.callLater(() => searchField.forceActiveFocus());
    }

    implicitWidth: 460
    implicitHeight: layout.implicitHeight

    Connections {
        function onShortcutOpenChanged(): void {
            if (root.popouts.shortcutOpen && root.popouts.currentName === "clipboard")
                Qt.callLater(() => searchField.forceActiveFocus());
        }

        target: root.popouts
    }

    Timer {
        id: copiedTimer

        interval: 1200
        onTriggered: root.copiedId = ""
    }

    ColumnLayout {
        id: layout

        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Tokens.spacing.small

        RowLayout {
            Layout.fillWidth: true

            MaterialIcon {
                text: "content_paste"
                color: Colours.palette.m3primary
                fontStyle: Tokens.font.icon.medium
                fill: 1
            }

            StyledText {
                text: Tr.tr("Clipboard")
                font: Tokens.font.title.small
                Layout.fillWidth: true
            }

            StyledRect {
                implicitWidth: countText.implicitWidth + Tokens.padding.medium * 2
                implicitHeight: countText.implicitHeight + Tokens.padding.small * 2
                radius: Tokens.rounding.full
                color: Colours.palette.m3secondaryContainer

                StyledText {
                    id: countText

                    anchors.centerIn: parent
                    text: String(Clipboard.items.length)
                    color: Colours.palette.m3onSecondaryContainer
                    font: Tokens.font.label.small
                }
            }

            IconButton {
                icon: "delete_sweep"
                type: IconButton.Text
                disabled: Clipboard.items.length === 0
                onClicked: Clipboard.wipe()
            }
        }

        StyledTextField {
            id: searchField

            Layout.fillWidth: true
            leadingIcon: "search"
            placeholderText: Tr.tr("Search clipboard...")
            verticalPadding: Tokens.padding.small
            horizontalPadding: Tokens.padding.medium
            radius: Tokens.rounding.full
            onTextChanged: root.query = text

            Keys.onEscapePressed: event => {
                root.popouts.hasCurrent = false;
                root.popouts.shortcutOpen = false;
                event.accepted = true;
            }
            Keys.onReturnPressed: event => {
                if (root.filteredItems.length > 0)
                    root.copyItem(root.filteredItems[0]);
                event.accepted = true;
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            FilterChip {
                label: Tr.tr("All")
                mode: "all"
            }

            FilterChip {
                label: Tr.tr("Text")
                mode: "text"
            }

            FilterChip {
                label: Tr.tr("Images")
                mode: "image"
            }
        }

        ListView {
            id: listView

            Layout.fillWidth: true
            Layout.preferredHeight: root.filteredItems.length === 0 ? 110 : Math.min(300, Math.max(96, contentHeight))
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            spacing: Tokens.spacing.extraSmall
            model: root.filteredItems
            ScrollBar.vertical: StyledScrollBar {
                flickable: listView
            }

            delegate: StyledRect {
                id: delegate

                required property var modelData

                width: listView.width
                implicitHeight: delegateRow.implicitHeight + Tokens.padding.medium * 2
                radius: Tokens.rounding.medium
                color: Colours.tPalette.m3surfaceContainerHigh

                StateLayer {
                    onClicked: root.copyItem(delegate.modelData)
                }

                RowLayout {
                    id: delegateRow

                    anchors.fill: parent
                    anchors.margins: Tokens.padding.medium
                    spacing: Tokens.spacing.small

                    Loader {
                        id: imagePreview

                        active: Boolean(delegate.modelData.isImage) && OrionConfig.clipboardShowImagePreviews && Boolean(delegate.modelData.thumb)
                        visible: active
                        Layout.preferredWidth: 96
                        Layout.preferredHeight: 60
                        sourceComponent: StyledClippingRect {
                            implicitWidth: 96
                            implicitHeight: 60
                            radius: Tokens.rounding.small

                            Image {
                                anchors.fill: parent
                                source: "file://" + delegate.modelData.thumb
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: false
                            }
                        }
                    }

                    StyledRect {
                        visible: Boolean(delegate.modelData.isImage) && !imagePreview.active
                        implicitWidth: 96
                        implicitHeight: 60
                        radius: Tokens.rounding.small
                        color: Colours.palette.m3secondaryContainer

                        MaterialIcon {
                            anchors.centerIn: parent
                            text: "image"
                            color: Colours.palette.m3onSecondaryContainer
                            fontStyle: Tokens.font.icon.medium
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 0

                        StyledText {
                            visible: Boolean(delegate.modelData.isImage)
                            text: Tr.tr("Image")
                            Layout.fillWidth: true
                        }

                        StyledText {
                            visible: Boolean(delegate.modelData.isImage)
                            text: String(delegate.modelData.meta ?? "")
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.label.small
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        StyledText {
                            visible: !delegate.modelData.isImage
                            text: String(delegate.modelData.preview ?? "")
                            wrapMode: Text.WrapAnywhere
                            font: Tokens.font.body.small
                            elide: Text.ElideRight
                            maximumLineCount: 2
                            Layout.fillWidth: true
                        }
                    }

                    MaterialIcon {
                        visible: root.copiedId === delegate.modelData.id
                        text: "check"
                        color: Colours.palette.m3primary
                        fontStyle: Tokens.font.icon.medium
                    }

                    IconButton {
                        icon: "close"
                        type: IconButton.Text
                        onClicked: Clipboard.deleteItem(delegate.modelData.id)
                    }
                }
            }

            ColumnLayout {
                visible: root.filteredItems.length === 0
                anchors.centerIn: parent
                spacing: Tokens.spacing.small

                MaterialIcon {
                    Layout.alignment: Qt.AlignHCenter
                    text: "content_paste_off"
                    color: Colours.palette.m3onSurfaceVariant
                    fontStyle: Tokens.font.icon.medium
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: !OrionConfig.clipboardEnabled ? Tr.tr("Clipboard history is paused") : Clipboard.items.length > 0 ? Tr.tr("No matching items") : Tr.tr("Clipboard history is empty")
                    color: Colours.palette.m3onSurfaceVariant
                }
            }
        }
    }

    component FilterChip: StyledRect {
        id: chip

        required property string label
        required property string mode
        readonly property bool selected: root.filterMode === mode

        implicitWidth: chipText.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: chipText.implicitHeight + Tokens.padding.small * 2
        radius: Tokens.rounding.full
        color: selected ? Colours.palette.m3primary : Colours.tPalette.m3surfaceContainerHigh

        StyledText {
            id: chipText

            anchors.centerIn: parent
            text: chip.label
            color: chip.selected ? Colours.palette.m3onPrimary : Colours.palette.m3onSurfaceVariant
            font: Tokens.font.label.small
        }

        StateLayer {
            onClicked: root.filterMode = chip.mode
        }
    }
}
