import Quickshell
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets

// Clock popup: live time with seconds + a Monday-first month grid.
ColumnLayout {
    id: root

    anchors.centerIn: parent
    spacing: 8

    property int viewMonth: barClock.date.getMonth()
    property int viewYear: barClock.date.getFullYear()

    readonly property string todayKey: {
        const now = barClock.date;
        return now.getFullYear() + "-" + now.getMonth() + "-" + now.getDate();
    }

    readonly property var cells: {
        const first = new Date(root.viewYear, root.viewMonth, 1);
        const offset = (first.getDay() + 6) % 7; // Monday-first
        const out = [];
        for (let i = 0; i < 42; i++)
            out.push(new Date(root.viewYear, root.viewMonth, 1 - offset + i));
        return out;
    }

    SystemClock {
        id: barClock
        precision: SystemClock.Seconds
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 4

        StyledText {
            text: Qt.formatTime(barClock.date, "hh:mm:ss")
            font.pixelSize: Appearance.font.pixelSize.large + 4
            font.weight: Font.DemiBold
            color: Appearance.colors.colOnLayer0
            Layout.fillWidth: true
        }

        ConvexButton {
            icon: "chevron_left"
            iconSize: 16
            onClicked: {
                if (root.viewMonth === 0) {
                    root.viewMonth = 11;
                    root.viewYear -= 1;
                } else {
                    root.viewMonth -= 1;
                }
            }
        }

        ConvexButton {
            icon: "chevron_right"
            iconSize: 16
            onClicked: {
                if (root.viewMonth === 11) {
                    root.viewMonth = 0;
                    root.viewYear += 1;
                } else {
                    root.viewMonth += 1;
                }
            }
        }
    }

    StyledText {
        Layout.fillWidth: true
        text: Qt.formatDate(barClock.date, "dddd, d MMMM yyyy")
        font.pixelSize: Appearance.font.pixelSize.smaller
        color: Appearance.colors.colSubtext
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Qt.rgba(1, 1, 1, 0.09)
    }

    StyledText {
        text: Qt.formatDate(new Date(root.viewYear, root.viewMonth, 1), "MMMM yyyy")
        font.pixelSize: Appearance.font.pixelSize.smaller
        font.weight: Font.DemiBold
        color: Appearance.colors.colOnLayer0
    }

    Grid {
        columns: 7
        rowSpacing: 1
        columnSpacing: 1

        Repeater {
            // Mon..Sun, derived from a known Monday so we don't touch Locale enums
            model: 7

            delegate: Item {
                id: weekdayCell

                required property int index

                width: 30
                height: 20

                StyledText {
                    anchors.centerIn: parent
                    text: Qt.formatDate(new Date(2024, 0, 1 + weekdayCell.index), "ddd")
                    font.pixelSize: Appearance.font.pixelSize.smaller - 2
                    color: Appearance.colors.colSubtext
                }
            }
        }
    }

    Grid {
        columns: 7
        rowSpacing: 1
        columnSpacing: 1

        Repeater {
            model: root.cells

            delegate: Rectangle {
                id: dayCell

                required property var modelData

                readonly property bool inMonth: dayCell.modelData.getMonth() === root.viewMonth
                readonly property bool isToday: (dayCell.modelData.getFullYear() + "-" + dayCell.modelData.getMonth() + "-" + dayCell.modelData.getDate()) === root.todayKey

                width: 30
                height: 24
                radius: Appearance.rounding.unsharpenmore
                color: dayCell.isToday
                    ? Appearance.colors.colPrimary
                    : (dayHover.hovered ? Qt.rgba(1, 1, 1, 0.08) : "transparent")

                StyledText {
                    anchors.centerIn: parent
                    text: dayCell.modelData.getDate()
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    font.weight: dayCell.isToday ? Font.DemiBold : Font.Normal
                    color: dayCell.isToday
                        ? Appearance.colors.colLayer0Base
                        : (dayCell.inMonth ? Appearance.colors.colOnLayer0 : Qt.rgba(1, 1, 1, 0.28))
                }

                HoverHandler {
                    id: dayHover
                }
            }
        }
    }
}
