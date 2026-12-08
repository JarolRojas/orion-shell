pragma ComponentBehavior: Bound

import QtQuick
import Caelestia
import Caelestia.Config
import qs.components
import qs.services

Item {
    id: root

    required property ScreenState screenState
    readonly property Props props: Props {}

    readonly property bool shouldBeActive: screenState.sidebar && Config.sidebar.enabled
    property real offsetScale: shouldBeActive ? 0 : 1

    visible: offsetScale < 1
    anchors.leftMargin: OrionConfig.barOnRight ? (-implicitWidth - 5) * offsetScale : 0
    anchors.rightMargin: OrionConfig.barOnRight ? 0 : (-implicitWidth - 5) * offsetScale
    implicitWidth: Tokens.sizes.sidebar.width
    opacity: 1 - offsetScale

    Behavior on offsetScale {
        Anim {}
    }

    Loader {
        id: content

        readonly property real innerMargin: Tokens.padding.large
        readonly property real edgeMargin: CUtils.clamp(innerMargin - Config.border.thickness, 0, innerMargin)

        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: OrionConfig.barOnRight ? undefined : parent.left
        anchors.right: OrionConfig.barOnRight ? parent.right : undefined
        anchors.topMargin: edgeMargin
        anchors.bottomMargin: 0
        anchors.leftMargin: OrionConfig.barOnRight ? edgeMargin : innerMargin
        anchors.rightMargin: OrionConfig.barOnRight ? innerMargin : edgeMargin

        active: root.shouldBeActive || root.visible

        sourceComponent: Content {
            implicitWidth: Tokens.sizes.sidebar.width - content.innerMargin - content.edgeMargin
            props: root.props
            screenState: root.screenState
        }
    }
}
