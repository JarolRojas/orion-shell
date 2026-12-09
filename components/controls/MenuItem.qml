import QtQuick

QtObject {
    required property string text
    property string icon
    property string imageIcon: ""
    property string trailingIcon
    property string activeIcon: icon
    property string activeText: text
    property var value

    signal clicked
}
