import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.modules.common

// Hover popup anchored under one of the convex bar chips.
// The window stays mapped and toggles `visible`, so moving the cursor from the
// chip into the popup doesn't destroy the surface mid-hover.
LazyLoader {
    id: root

    property Item hoverTarget          // a MouseArea with hoverEnabled: true
    property real topOffset: 36        // bar height
    property real popupMargin: 12
    property bool available: true

    default property Item content

    active: root.available

    component: PanelWindow {
        id: popupWindow

        color: "transparent"
        anchors.top: true
        anchors.left: true
        exclusionMode: ExclusionMode.Ignore
        exclusiveZone: 0
        focusable: false
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell:convexPopup"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        readonly property bool chipHovered: root.hoverTarget !== null && root.hoverTarget.containsMouse
        readonly property bool selfHovered: selfHover.hovered

        visible: chipHovered || selfHovered

        implicitWidth: Math.round(popupBackground.implicitWidth)
        implicitHeight: Math.round(popupBackground.implicitHeight)

        margins.top: root.topOffset
        // Depends on `visible` so it re-evaluates once the surface is real:
        // mapFromItem throws while the target isn't attached to a window yet.
        margins.left: {
            const w = popupWindow.implicitWidth;
            const target = root.hoverTarget;
            if (!w || !target || !popupWindow.visible) return 0;
            const point = root.QsWindow.mapFromItem(target, (target.width - w) / 2, 0);
            const screenWidth = popupWindow.screen ? popupWindow.screen.width : 1920;
            return Math.max(0, Math.min(screenWidth - w, Math.round(point.x)));
        }

        mask: Region {
            item: popupBackground
        }

        HoverHandler {
            id: selfHover
        }

        Rectangle {
            id: popupBackground

            anchors.fill: parent
            implicitWidth: root.content ? root.content.implicitWidth + root.popupMargin * 2 : 0
            implicitHeight: root.content ? root.content.implicitHeight + root.popupMargin * 2 : 0
            color: "#0a0b0c"
            radius: 14
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.1)
            children: root.content ? [root.content] : []
        }
    }
}
