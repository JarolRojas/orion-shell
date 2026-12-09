pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Caelestia
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.components.effects
import qs.services

MouseArea {
    id: root

    required property LazyLoader loader
    required property ShellScreen screen

    property bool onClient
    property string captureMode: loader.initialMode
    property bool hasSelection: false
    property string dragMode: ""
    property real startX
    property real startY
    property real origRsx
    property real origRsy
    property real origSw
    property real origSh
    property string pendingAction: "save-copy"
    property bool hidingForCapture: false
    property bool refreezing: false
    readonly property bool validSelection: sw >= 8 && sh >= 8

    property real realBorderWidth: onClient ? (Hypr.options["general:border_size"] ?? 1) : 2
    property real realRounding: onClient ? (Hypr.options["decoration:rounding"] ?? 0) : 0

    property real rsx: 0
    property real rsy: 0
    property real sw: 0
    property real sh: 0

    property list<var> clients: {
        const mon = Hypr.monitorFor(screen);
        if (!mon)
            return [];

        const special = mon.lastIpcObject?.specialWorkspace;
        const wsId = special?.name ? special.id : mon.activeWorkspace?.id;
        if (wsId === undefined)
            return [];

        return Hypr.toplevelsForWs(wsId).sort((a, b) => {
            // Pinned first, then fullscreen, then floating, then any other
            const ac = a?.lastIpcObject;
            const bc = b?.lastIpcObject;
            if (!ac || !bc)
                return !ac - !bc; // Missing IPC last
            return (bc.pinned - ac.pinned) || ((bc.fullscreen !== 0) - (ac.fullscreen !== 0)) || (bc.floating - ac.floating);
        });
    }

    function applyMode(newMode: string): void {
        captureMode = newMode;
        dragMode = "";

        if (newMode === "fullscreen") {
            onClient = false;
            hasSelection = true;
            rsx = 0;
            rsy = 0;
            sw = screen.width;
            sh = screen.height;
        } else if (newMode === "window") {
            hasSelection = false;
            checkClientRects(mouseX, mouseY);
        } else {
            onClient = false;
            hasSelection = false;
            rsx = 0;
            rsy = 0;
            sw = 0;
            sh = 0;
        }

        updateCursor(mouseX, mouseY);
    }

    function checkClientRects(x: real, y: real): void {
        if (captureMode !== "window" || hasSelection)
            return;

        onClient = false;
        for (const client of clients) {
            if (!client)
                continue;

            const ipc = client.lastIpcObject;
            if (!ipc?.at || !ipc?.size)
                continue;

            let {
                at: [cx, cy],
                size: [cw, ch]
            } = ipc;
            cx -= screen.x;
            cy -= screen.y;
            if (cx <= x && cy <= y && cx + cw >= x && cy + ch >= y) {
                const left = Math.max(0, cx);
                const top = Math.max(0, cy);
                const right = Math.min(screen.width, cx + cw);
                const bottom = Math.min(screen.height, cy + ch);
                onClient = true;
                rsx = left;
                rsy = top;
                sw = Math.max(0, right - left);
                sh = Math.max(0, bottom - top);
                return;
            }
        }
        sw = 0;
        sh = 0;
    }

    function hitTest(x: real, y: real): string {
        const tolerance = 10;
        const left = Math.abs(x - rsx) <= tolerance;
        const right = Math.abs(x - (rsx + sw)) <= tolerance;
        const top = Math.abs(y - rsy) <= tolerance;
        const bottom = Math.abs(y - (rsy + sh)) <= tolerance;
        const withinX = x >= rsx - tolerance && x <= rsx + sw + tolerance;
        const withinY = y >= rsy - tolerance && y <= rsy + sh + tolerance;

        if (left && top)
            return "nw";
        if (right && top)
            return "ne";
        if (right && bottom)
            return "se";
        if (left && bottom)
            return "sw";
        if (top && withinX)
            return "n";
        if (bottom && withinX)
            return "s";
        if (left && withinY)
            return "w";
        if (right && withinY)
            return "e";
        if (x >= rsx && x <= rsx + sw && y >= rsy && y <= rsy + sh)
            return "move";
        return "create";
    }

    function updateCursor(x: real, y: real): void {
        if (captureMode === "window" && !hasSelection) {
            cursorShape = onClient ? Qt.PointingHandCursor : Qt.CrossCursor;
            return;
        }
        if (!hasSelection || captureMode === "fullscreen") {
            cursorShape = Qt.CrossCursor;
            return;
        }

        switch (hitTest(x, y)) {
        case "nw":
        case "se":
            cursorShape = Qt.SizeFDiagCursor;
            break;
        case "ne":
        case "sw":
            cursorShape = Qt.SizeBDiagCursor;
            break;
        case "n":
        case "s":
            cursorShape = Qt.SizeVerCursor;
            break;
        case "w":
        case "e":
            cursorShape = Qt.SizeHorCursor;
            break;
        case "move":
            cursorShape = Qt.SizeAllCursor;
            break;
        default:
            cursorShape = Qt.CrossCursor;
        }
    }

    function triggerCapture(actionMode: string): void {
        if (closeAnim.running || !validSelection)
            return;

        pendingAction = actionMode;
        if (loader.freeze) {
            save();
        } else {
            hidingForCapture = true;
            screencopy.visible = false;
            screencopy.active = true;
        }
    }

    function toggleFreeze(): void {
        if (loader.freeze) {
            refreezeTimer.stop();
            refreezing = false;
            hidingForCapture = false;
            loader.freeze = false;
        } else {
            refreezing = true;
            hidingForCapture = true;
            refreezeTimer.restart();
        }
    }

    function save(): void {
        const tmpfile = Qt.resolvedUrl(`/tmp/caelestia-picker-${Quickshell.processId}-${Date.now()}.png`);
        CUtils.saveItem(screencopy, tmpfile, Qt.rect(Math.ceil(rsx), Math.ceil(rsy), Math.floor(sw), Math.floor(sh)), path => {
            Quickshell.execDetached([Quickshell.shellPath("tools/screenshot-finish.sh"), path, root.pendingAction]);
            closeAnim.start();
        });
    }

    onClientsChanged: {
        if (captureMode === "window" && !hasSelection)
            checkClientRects(mouseX, mouseY);
    }

    anchors.fill: parent
    opacity: 0
    hoverEnabled: true
    cursorShape: Qt.CrossCursor

    Component.onCompleted: {
        Hypr.extras.refreshOptions();

        // Break binding if frozen
        if (loader.freeze)
            clients = clients;

        opacity = 1;
        applyMode(loader.initialMode);
    }

    onPressed: event => {
        if (closeAnim.running || captureMode === "fullscreen")
            return;

        const x = Math.max(0, Math.min(screen.width, event.x));
        const y = Math.max(0, Math.min(screen.height, event.y));
        startX = x;
        startY = y;

        if (captureMode === "window" && !hasSelection) {
            checkClientRects(x, y);
            if (onClient && validSelection)
                hasSelection = true;
            return;
        }

        dragMode = hasSelection ? hitTest(x, y) : "create";
        origRsx = rsx;
        origRsy = rsy;
        origSw = sw;
        origSh = sh;

        if (dragMode === "create") {
            onClient = false;
            hasSelection = false;
            rsx = x;
            rsy = y;
            sw = 0;
            sh = 0;
        }
    }

    onReleased: {
        if (closeAnim.running)
            return;

        if (dragMode === "create") {
            hasSelection = sw >= 16 && sh >= 16;
            if (!hasSelection) {
                sw = 0;
                sh = 0;
            }
        }
        dragMode = "";
        updateCursor(mouseX, mouseY);
    }

    onDoubleClicked: event => {
        if (hasSelection && event.x >= rsx && event.x <= rsx + sw && event.y >= rsy && event.y <= rsy + sh)
            triggerCapture(loader.clipboardOnly ? "copy" : "save-copy");
    }

    onPositionChanged: event => {
        if (closeAnim.running)
            return;

        const x = Math.max(0, Math.min(screen.width, event.x));
        const y = Math.max(0, Math.min(screen.height, event.y));

        if (pressed && dragMode !== "") {
            if (dragMode === "create") {
                rsx = Math.min(startX, x);
                rsy = Math.min(startY, y);
                sw = Math.abs(x - startX);
                sh = Math.abs(y - startY);
            } else if (dragMode === "move") {
                rsx = Math.max(0, Math.min(screen.width - origSw, origRsx + x - startX));
                rsy = Math.max(0, Math.min(screen.height - origSh, origRsy + y - startY));
            } else {
                const minSize = 16;
                let left = origRsx;
                let top = origRsy;
                let right = origRsx + origSw;
                let bottom = origRsy + origSh;

                if (dragMode.includes("w"))
                    left = Math.max(0, Math.min(right - minSize, x));
                if (dragMode.includes("e"))
                    right = Math.max(left + minSize, Math.min(screen.width, x));
                if (dragMode.includes("n"))
                    top = Math.max(0, Math.min(bottom - minSize, y));
                if (dragMode.includes("s"))
                    bottom = Math.max(top + minSize, Math.min(screen.height, y));

                rsx = left;
                rsy = top;
                sw = right - left;
                sh = bottom - top;
            }
        } else if (!pressed) {
            if (captureMode === "window" && !hasSelection)
                checkClientRects(x, y);
            updateCursor(x, y);
        }
    }

    focus: true
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            closeAnim.start();
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            triggerCapture(loader.clipboardOnly ? "copy" : "save-copy");
        } else if (event.key === Qt.Key_E) {
            triggerCapture("edit");
        } else if (event.key === Qt.Key_F) {
            toggleFreeze();
        } else {
            return;
        }
        event.accepted = true;
    }

    SequentialAnimation {
        id: closeAnim

        PropertyAction {
            target: root.loader
            property: "closing"
            value: true
        }
        ParallelAnimation {
            Anim {
                target: root
                property: "opacity"
                to: 0
                type: Anim.StandardLarge
            }
            Anim {
                target: root
                properties: "rsx,rsy"
                to: 0
            }
            Anim {
                target: root
                property: "sw"
                to: root.screen.width
            }
            Anim {
                target: root
                property: "sh"
                to: root.screen.height
            }
        }
        PropertyAction {
            target: root.loader
            property: "activeAsync"
            value: false
        }
    }

    Timer {
        id: refreezeTimer
        interval: 60
        onTriggered: {
            screencopy.visible = true;
            root.loader.freeze = true;
        }
    }

    Process {
        running: true
        command: ["hyprctl", "cursorpos", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                const pos = JSON.parse(text);
                if (root.captureMode === "window" && !root.hasSelection)
                    root.checkClientRects(pos.x - root.screen.x, pos.y - root.screen.y);
            }
        }
    }

    Loader {
        id: screencopy

        asynchronous: true
        anchors.fill: parent

        active: root.loader.freeze

        sourceComponent: ScreencopyView {
            captureSource: root.screen

            onHasContentChanged: {
                if (!hasContent)
                    return;
                if (root.refreezing) {
                    root.refreezing = false;
                    root.hidingForCapture = false;
                } else if (!root.loader.freeze) {
                    root.hidingForCapture = false;
                    root.save();
                }
            }
        }
    }

    StyledRect {
        id: overlay

        visible: !root.hidingForCapture
        anchors.fill: parent
        color: Colours.palette.m3secondaryContainer
        opacity: 0.3

        layer.enabled: true
        layer.effect: Mask {
            maskSource: selectionWrapper
            maskInverted: true
        }
    }

    Item {
        id: selectionWrapper

        anchors.fill: parent
        layer.enabled: true
        visible: false

        Rectangle {
            id: selectionRect

            radius: root.realRounding
            x: root.rsx
            y: root.rsy
            implicitWidth: root.sw
            implicitHeight: root.sh
        }
    }

    Rectangle {
        id: border

        visible: root.validSelection && (root.hasSelection || root.dragMode === "create" || (root.captureMode === "window" && root.onClient)) && !root.hidingForCapture
        color: "transparent"
        radius: root.realRounding > 0 ? root.realRounding + root.realBorderWidth : 0
        border.width: root.realBorderWidth
        border.color: Colours.palette.m3primary

        x: selectionRect.x - root.realBorderWidth
        y: selectionRect.y - root.realBorderWidth
        implicitWidth: selectionRect.implicitWidth + root.realBorderWidth * 2
        implicitHeight: selectionRect.implicitHeight + root.realBorderWidth * 2

        Behavior on border.color {
            CAnim {}
        }
    }

    Item {
        id: handles

        anchors.fill: parent
        visible: root.hasSelection && root.captureMode !== "fullscreen" && !closeAnim.running && !root.hidingForCapture
        z: 10

        Repeater {
            model: ["nw", "n", "ne", "e", "se", "s", "sw", "w"]

            Rectangle {
                required property string modelData

                width: 8
                height: 8
                radius: 4
                color: Colours.palette.m3primary
                border.width: 1
                border.color: Colours.palette.m3onPrimary
                antialiasing: true
                x: {
                    const handleX = modelData.includes("w") ? root.rsx : modelData.includes("e") ? root.rsx + root.sw : root.rsx + root.sw / 2;
                    return handleX - width / 2;
                }
                y: {
                    const handleY = modelData.includes("n") ? root.rsy : modelData.includes("s") ? root.rsy + root.sh : root.rsy + root.sh / 2;
                    return handleY - height / 2;
                }
            }
        }
    }

    StyledRect {
        id: sizeBadge

        visible: root.validSelection && (root.hasSelection || root.dragMode === "create" || (root.captureMode === "window" && root.onClient)) && !closeAnim.running && !root.hidingForCapture
        width: sizeText.implicitWidth + 16
        height: 26
        x: Math.max(0, Math.min(root.width - width, root.rsx))
        y: root.rsy < 36 ? root.rsy + 6 : root.rsy - height - 6
        z: 15
        radius: Tokens.rounding.full
        color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.92)
        border.width: 1
        border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.7)

        StyledText {
            id: sizeText

            anchors.centerIn: parent
            text: `${Math.round(root.sw)} × ${Math.round(root.sh)}`
            color: Colours.palette.m3onSurface
            font: Tokens.font.label.small
        }
    }

    StyledRect {
        id: toolbar

        visible: !closeAnim.running && !root.hidingForCapture
        z: 20
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 28
        width: toolbarRow.implicitWidth + 16
        height: toolbarRow.implicitHeight + 12
        radius: Tokens.rounding.full
        color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.92)
        border.width: 1
        border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.7)

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            hoverEnabled: true
            preventStealing: true
            cursorShape: Qt.ArrowCursor
            onPressed: event => event.accepted = true
        }

        RowLayout {
            id: toolbarRow

            anchors.centerIn: parent
            spacing: 6

            ToolbarButton {
                icon: "crop_free"
                text: Tr.tr("Region")
                checked: root.captureMode === "region"
                onClicked: root.applyMode("region")
            }
            ToolbarButton {
                icon: "web_asset"
                text: Tr.tr("Window")
                checked: root.captureMode === "window"
                onClicked: root.applyMode("window")
            }
            ToolbarButton {
                icon: "fullscreen"
                text: Tr.tr("Screen")
                checked: root.captureMode === "fullscreen"
                onClicked: root.applyMode("fullscreen")
            }
            ToolbarDivider {}
            ToolbarButton {
                icon: "ac_unit"
                text: Tr.tr("Freeze")
                checked: root.loader.freeze
                onClicked: root.toggleFreeze()
            }
            ToolbarDivider {}
            ToolbarButton {
                icon: "edit"
                text: Tr.tr("Edit")
                enabled: root.validSelection
                onClicked: root.triggerCapture("edit")
            }
            ToolbarButton {
                icon: "photo_camera"
                text: Tr.tr("Capture")
                primary: true
                enabled: root.validSelection
                onClicked: root.triggerCapture(root.loader.clipboardOnly ? "copy" : "save-copy")
            }
            ToolbarButton {
                icon: "close"
                showText: false
                onClicked: closeAnim.start()
            }
        }
    }

    component ToolbarButton: StyledRect {
        id: button

        property string icon
        property string text
        property bool checked
        property bool primary
        property bool showText: true
        signal clicked

        readonly property color fgColor: primary ? Colours.palette.m3onTertiary : checked ? Colours.palette.m3onPrimary : Colours.palette.m3onSurfaceVariant

        implicitWidth: buttonContent.implicitWidth + 16
        implicitHeight: 32
        radius: Tokens.rounding.full
        color: primary ? Colours.palette.m3tertiary : checked ? Colours.palette.m3primary : (btnArea.containsMouse && enabled) ? Qt.alpha(Colours.palette.m3onSurface, 0.12) : "transparent"
        opacity: enabled ? 1 : 0.4

        Behavior on color {
            CAnim {}
        }

        MouseArea {
            id: btnArea

            anchors.fill: parent
            enabled: button.enabled
            hoverEnabled: true
            cursorShape: button.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: button.clicked()
        }

        Row {
            id: buttonContent

            anchors.centerIn: parent
            spacing: 6

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: button.icon
                color: button.fgColor
                fontStyle: Tokens.font.icon.medium
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                visible: button.showText
                text: button.text
                font: Tokens.font.label.medium
                color: button.fgColor
            }
        }
    }

    component ToolbarDivider: StyledRect {
        implicitWidth: 1
        implicitHeight: 20
        Layout.alignment: Qt.AlignVCenter
        color: Colours.palette.m3outlineVariant
    }

    Behavior on opacity {
        Anim {
            type: Anim.StandardLarge
        }
    }

    Behavior on rsx {
        enabled: !root.pressed && root.dragMode === ""

        Anim {}
    }

    Behavior on rsy {
        enabled: !root.pressed && root.dragMode === ""

        Anim {}
    }

    Behavior on sw {
        enabled: !root.pressed && root.dragMode === ""

        Anim {}
    }

    Behavior on sh {
        enabled: !root.pressed && root.dragMode === ""

        Anim {}
    }
}
