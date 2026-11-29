pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import qs.services
import qs.modules.common
import qs.modules.common.widgets

// The convex bar itself: silhouette + the three chip clusters, with no window of
// its own. Used by ConvexBar (layer-shell bar) and by the lock surface, which
// has to draw its own copy because an ext-session-lock hides every layer surface.
Item {
    id: root

    property real barHeight: 36
    property real bezelSize: 4
    property real flareW: 26
    property real flareH: 15
    property real cornerRadius: 13
    property real sidePadding: 11
    property var monitor: null          // HyprlandMonitor, optional
    property bool locked: false

    implicitHeight: barHeight

    readonly property var workspaceIds: {
        if (root.locked)
            return [1, 2, 3, 4, 5];
        const ids = [1, 2, 3, 4, 5];
        const mon = root.monitor;
        if (mon) {
            for (const ws of Hyprland.workspaces.values) {
                if (ws.monitor === mon && !ids.includes(ws.id))
                    ids.push(ws.id);
            }
        }
        return ids.sort((a, b) => a - b);
    }

    readonly property real leftW: leftRow.width + root.flareW + root.sidePadding + 12
    readonly property real rightW: rightRow.width + root.flareW + root.sidePadding + 12
    readonly property real centerW: clockButton.width + root.flareW * 2 + 40

    ConvexShape {
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }
        height: root.barHeight
        baseHeight: root.barHeight
        topBezel: root.bezelSize
        flareWidth: root.flareW
        flareHeight: root.flareH
        bottomRadius: root.cornerRadius
        centerBottomRadius: root.cornerRadius
        leftW: root.leftW
        centerX: (root.width - root.centerW) / 2
        centerW: root.centerW
        rightW: root.rightW
        color: "#000000"
    }

                // ---- left cluster: workspaces ----
                Row {
                    id: leftRow

                    x: root.sidePadding
                    y: (root.barHeight - height) / 2
                    height: 22
                    spacing: 2

                    Repeater {
                        model: root.workspaceIds

                        delegate: Rectangle {
                            id: wsPill

                            required property var modelData

                            readonly property bool isActive: Hyprland.focusedWorkspace?.id === wsPill.modelData
                            readonly property bool isOccupied: {
                                const mon = root.monitor;
                                if (!mon) return false;
                                return Hyprland.workspaces.values.some(ws => ws.id === wsPill.modelData && ws.monitor === mon);
                            }

                            width: 22
                            height: 22
                            radius: Appearance.rounding.verysmall
                            color: wsPill.isActive
                                ? Qt.rgba(Appearance.colors.colPrimary.r, Appearance.colors.colPrimary.g, Appearance.colors.colPrimary.b, 0.9)
                                : (wsHover.hovered
                                    ? Qt.rgba(Appearance.colors.colOnLayer0.r, Appearance.colors.colOnLayer0.g, Appearance.colors.colOnLayer0.b, 0.08)
                                    : "transparent")

                            Behavior on color {
                                ColorAnimation {
                                    duration: 150
                                }
                            }

                            StyledText {
                                anchors.centerIn: parent
                                text: wsPill.modelData
                                font.pixelSize: Appearance.font.pixelSize.smaller
                                font.weight: wsPill.isActive ? Font.DemiBold : Font.Normal
                                color: wsPill.isActive
                                    ? Appearance.colors.colLayer0Base
                                    : (wsPill.isOccupied ? Appearance.colors.colOnLayer0 : Appearance.colors.colSubtext)
                            }

                            HoverHandler {
                                id: wsHover
                            }

                            TapHandler {
                                onTapped: {
                                if (!root.locked)
                                    Hyprland.dispatch("workspace " + wsPill.modelData);
                            }
                            }
                        }
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 1
                        height: 12
                        color: Qt.rgba(Appearance.colors.colOnLayer0.r, Appearance.colors.colOnLayer0.g, Appearance.colors.colOnLayer0.b, 0.18)
                    }

                    ConvexButton {
                        id: weatherButton

                        anchors.verticalCenter: parent.verticalCenter
                        icon: Icons.getWeatherIcon(Weather.data?.wCode) ?? "cloud"
                        label: Weather.data?.temp ?? "--°"
                        iconSize: 16
                        spacing: 6
                        onClicked: Weather.getData()

                        ConvexPopup {
                            available: !root.locked
                            topOffset: root.barHeight
                            hoverTarget: weatherButton.hoverTarget
                            ConvexWeatherPopup {}
                        }
                    }
                }

                // ---- center notch: clock ----
                ConvexButton {
                    id: clockButton

                    x: (root.width - width) / 2
                    y: (root.barHeight - height) / 2
                    spacing: 8

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: DateTime.time
                        font.pixelSize: Appearance.font.pixelSize.normal
                        font.weight: Font.DemiBold
                        color: Appearance.colors.colOnLayer0
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 3
                        height: 3
                        radius: 2
                        color: Qt.rgba(Appearance.colors.colOnLayer0.r, Appearance.colors.colOnLayer0.g, Appearance.colors.colOnLayer0.b, 0.35)
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: DateTime.shortDate
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: Appearance.colors.colSubtext
                    }

                    ConvexPopup {
                        available: !root.locked
                        topOffset: root.barHeight
                        hoverTarget: clockButton.hoverTarget
                        ConvexClockPopup {}
                    }
                }

                // ---- right cluster: media, tray, volume, network, battery ----
                Row {
                    id: rightRow

                    x: root.width - width - root.sidePadding
                    y: (root.barHeight - height) / 2
                    height: 22
                    spacing: 6

                    Row {
                        id: mediaCluster

                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        visible: MprisController.activePlayer !== null
                            && ((MprisController.activePlayer?.trackTitle ?? "").trim().length > 0)

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            implicitWidth: mediaContent.implicitWidth + 14
                            implicitHeight: 22
                            radius: Appearance.rounding.verysmall
                            color: mediaHover.hovered
                                ? Qt.rgba(Appearance.colors.colOnLayer0.r, Appearance.colors.colOnLayer0.g, Appearance.colors.colOnLayer0.b, 0.08)
                                : "transparent"

                            Row {
                                id: mediaContent

                                anchors.centerIn: parent
                                spacing: 6

                                MaterialSymbol {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: MprisController.isPlaying ? "pause" : "play_arrow"
                                    iconSize: 16
                                    color: Appearance.colors.colOnLayer0
                                }

                                StyledText {
                                    anchors.verticalCenter: parent.verticalCenter
                                    readonly property string title: MprisController.activePlayer?.trackTitle ?? ""
                                    text: title
                                    width: Math.min(implicitWidth, 150)
                                    elide: Text.ElideRight
                                    font.pixelSize: Appearance.font.pixelSize.smaller
                                    color: Appearance.colors.colSubtext
                                }
                            }

                            HoverHandler {
                                id: mediaHover
                            }

                            TapHandler {
                                onTapped: MprisController.togglePlaying()
                            }
                        }

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 1
                            height: 14
                            color: Qt.rgba(Appearance.colors.colOnLayer0.r, Appearance.colors.colOnLayer0.g, Appearance.colors.colOnLayer0.b, 0.15)
                        }
                    }

                    Repeater {
                        model: SystemTray.items.values

                        delegate: Rectangle {
                            id: trayItem

                            required property var modelData

                            anchors.verticalCenter: parent.verticalCenter
                            width: 20
                            height: 20
                            radius: Appearance.rounding.verysmall
                            color: trayHover.hovered
                                ? Qt.rgba(Appearance.colors.colOnLayer0.r, Appearance.colors.colOnLayer0.g, Appearance.colors.colOnLayer0.b, 0.08)
                                : "transparent"

                            Image {
                                anchors.centerIn: parent
                                width: 15
                                height: 15
                                source: trayItem.modelData.icon
                                sourceSize.width: 15
                                sourceSize.height: 15
                                smooth: true
                            }

                            HoverHandler {
                                id: trayHover
                            }

                            TapHandler {
                                onTapped: trayItem.modelData.activate()
                            }
                        }
                    }

                    ConvexButton {
                        id: memoryButton

                        anchors.verticalCenter: parent.verticalCenter
                        // Bar-only on purpose: never mirrored onto the lock screen bar.
                        visible: !root.locked
                        icon: "memory"
                        label: Math.round(ResourceUsage.memoryUsedPercentage * 100) + "%"
                        iconSize: 17
                        onClicked: Quickshell.execDetached(["plasma-systemmonitor", "--page-name", "Processes"])
                    }

                    ConvexButton {
                        id: volumeButton

                        anchors.verticalCenter: parent.verticalCenter
                        icon: (Audio.sink?.audio?.muted ?? false) ? "volume_off"
                            : (Audio.value <= 0.001 ? "volume_mute"
                            : (Audio.value < 0.5 ? "volume_down" : "volume_up"))
                        label: Math.round(Audio.value * 100) + "%"
                        iconSize: 17
                        onClicked: Audio.toggleMute()
                        onScrolledUp: Audio.incrementVolume()
                        onScrolledDown: Audio.decrementVolume()
                    }

                    ConvexButton {
                        id: networkButton

                        anchors.verticalCenter: parent.verticalCenter
                        icon: Network.wifi ? "wifi" : "lan"
                        iconSize: 17
                        onClicked: Quickshell.execDetached(["kcmshell6", "kcm_networkmanagement"])
                    }

                    ConvexButton {
                        id: batteryButton

                        anchors.verticalCenter: parent.verticalCenter
                        visible: Battery.available
                        icon: Battery.isCharging ? "battery_charging_full"
                            : (Battery.percentage < 0.2 ? "battery_alert" : "battery_full")
                        label: Math.round(Battery.percentage * 100) + "%"
                        iconSize: 17
                    }
                }
}
