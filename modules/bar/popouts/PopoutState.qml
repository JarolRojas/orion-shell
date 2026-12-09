import QtQuick

QtObject {
    property string currentName
    property bool hasCurrent
    property bool shortcutOpen: false

    signal detachRequested(mode: string)
}
