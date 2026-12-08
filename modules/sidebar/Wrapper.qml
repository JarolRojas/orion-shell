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
    x: OrionConfig.barOnRight ? (-implicitWidth - 5) * offsetScale : parent.width - width + (implicitWidth + 5) * offsetScale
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
        anchors.topMargin: edgeMargin
        anchors.bottomMargin: 0
        x: OrionConfig.barOnRight ? edgeMargin : innerMargin

        active: root.shouldBeActive || root.visible

        sourceComponent: Content {
            implicitWidth: Tokens.sizes.sidebar.width - content.innerMargin - content.edgeMargin
            props: root.props
            screenState: root.screenState
        }
    }
}
