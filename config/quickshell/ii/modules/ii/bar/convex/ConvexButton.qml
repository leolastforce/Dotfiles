import QtQuick
import qs.modules.common
import qs.modules.common.widgets

// Hover pill used by the convex bar clusters.
// Exposes `hoverTarget` (a MouseArea) so ConvexPopup can anchor to it.
Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property real iconSize: 16
    property real labelSize: Appearance.font.pixelSize.smaller
    property bool active: false
    property alias spacing: contentRow.spacing
    readonly property alias hoverTarget: chipMouseArea
    readonly property bool hovered: chipMouseArea.containsMouse

    default property alias content: contentRow.data

    signal clicked()
    signal scrolledUp()
    signal scrolledDown()

    implicitWidth: contentRow.implicitWidth + 16
    implicitHeight: 22
    radius: Appearance.rounding.verysmall
    color: root.active
        ? Qt.rgba(1, 1, 1, 0.12)
        : (root.hovered ? Qt.rgba(1, 1, 1, 0.08) : "transparent")

    Behavior on color {
        ColorAnimation {
            duration: 150
        }
    }

    Row {
        id: contentRow

        anchors.centerIn: parent
        spacing: 5

        MaterialSymbol {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon.length > 0
            text: root.icon
            iconSize: root.iconSize
            color: Appearance.colors.colOnLayer0
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.label.length > 0
            text: root.label
            font.pixelSize: root.labelSize
            color: Appearance.colors.colOnLayer0
        }
    }

    MouseArea {
        id: chipMouseArea

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        onClicked: root.clicked()
        onWheel: wheel => {
            if (wheel.angleDelta.y > 0)
                root.scrolledUp();
            else if (wheel.angleDelta.y < 0)
                root.scrolledDown();
        }
    }
}
