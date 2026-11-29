import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets

// Weather card for the convex bar chip. Uses ii's Weather service directly.
ColumnLayout {
    id: root

    anchors.centerIn: parent
    spacing: 10

    readonly property var wx: Weather.data ?? ({})

    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: 8

        MaterialSymbol {
            text: Icons.getWeatherIcon(root.wx.wCode) ?? "cloud"
            iconSize: 30
            color: Appearance.colors.colOnLayer0
            Layout.alignment: Qt.AlignVCenter
        }

        ColumnLayout {
            spacing: 0

            StyledText {
                text: root.wx.temp ?? "--°"
                font.pixelSize: Appearance.font.pixelSize.large + 6
                font.weight: Font.DemiBold
                color: Appearance.colors.colOnLayer0
            }

            StyledText {
                text: root.wx.city ?? ""
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colSubtext
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Qt.rgba(1, 1, 1, 0.09)
    }

    ColumnLayout {
        spacing: 5

        Repeater {
            model: [
                { "icon": "thermostat", "label": "Feels like", "value": root.wx.tempFeelsLike ?? "--" },
                { "icon": "water_drop", "label": "Humidity", "value": root.wx.humidity ?? "--" },
                { "icon": "air", "label": "Wind", "value": (root.wx.wind ?? "--") + " km/h " + (root.wx.windDir ?? "") },
                { "icon": "wb_sunny", "label": "UV index", "value": String(root.wx.uv ?? "--") },
                { "icon": "visibility", "label": "Visibility", "value": (root.wx.visib ?? "--") + " km" }
            ]

            delegate: RowLayout {
                id: weatherRow

                required property var modelData

                Layout.fillWidth: true
                spacing: 8

                MaterialSymbol {
                    text: weatherRow.modelData.icon
                    iconSize: 15
                    color: Appearance.colors.colSubtext
                    Layout.alignment: Qt.AlignVCenter
                }

                StyledText {
                    text: weatherRow.modelData.label
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colSubtext
                    Layout.fillWidth: true
                }

                StyledText {
                    text: weatherRow.modelData.value
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colOnLayer0
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Qt.rgba(1, 1, 1, 0.09)
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        MaterialSymbol {
            text: "wb_twilight"
            iconSize: 15
            color: Appearance.colors.colSubtext
        }

        StyledText {
            text: (root.wx.sunrise ?? "--") + "  →  " + (root.wx.sunset ?? "--")
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colSubtext
            Layout.fillWidth: true
        }
    }
}
