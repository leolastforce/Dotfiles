pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.modules.common

// Layer-shell host for the convex bar: one full-screen surface per monitor whose
// input mask only exposes the bar strip (plus the bezel when the frame is on),
// so the workspace stays clickable. The visuals live in ConvexBarStrip.
Scope {
    id: root

    readonly property real barHeight: 36
    readonly property real bezelSize: 4
    readonly property real flareW: 26
    readonly property real flareH: 15
    readonly property real cornerRadius: 13
    readonly property real sidePadding: 11

    // Desktop bezel around the workspace. Off = floating bar only.
    readonly property bool frameEnabled: false

    // ---- layer windows reserving the frame so windows tile inside it ----
    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property ShellScreen modelData
            screen: modelData
            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: root.barHeight
            color: "transparent"
            focusable: false
            exclusiveZone: root.barHeight
            exclusionMode: ExclusionMode.Normal
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "quickshell:convexInset"
            mask: Region {}
        }
    }

    Variants {
        model: root.frameEnabled ? Quickshell.screens : []

        PanelWindow {
            required property ShellScreen modelData
            screen: modelData
            anchors {
                top: true
                bottom: true
                left: true
            }
            implicitWidth: root.bezelSize
            color: "transparent"
            focusable: false
            exclusiveZone: root.bezelSize
            exclusionMode: ExclusionMode.Normal
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "quickshell:convexInset"
            mask: Region {}
        }
    }

    Variants {
        model: root.frameEnabled ? Quickshell.screens : []

        PanelWindow {
            required property ShellScreen modelData
            screen: modelData
            anchors {
                top: true
                bottom: true
                right: true
            }
            implicitWidth: root.bezelSize
            color: "transparent"
            focusable: false
            exclusiveZone: root.bezelSize
            exclusionMode: ExclusionMode.Normal
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "quickshell:convexInset"
            mask: Region {}
        }
    }

    Variants {
        model: root.frameEnabled ? Quickshell.screens : []

        PanelWindow {
            required property ShellScreen modelData
            screen: modelData
            anchors {
                bottom: true
                left: true
                right: true
            }
            implicitHeight: root.bezelSize
            color: "transparent"
            focusable: false
            exclusiveZone: root.bezelSize
            exclusionMode: ExclusionMode.Normal
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "quickshell:convexInset"
            mask: Region {}
        }
    }

    // ---- the visible shell ----
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property ShellScreen modelData
            screen: win.modelData

            anchors {
                top: true
                left: true
                right: true
                bottom: true
            }
            color: "transparent"
            focusable: false
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "quickshell:convexBar"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            readonly property HyprlandMonitor monitor: Hyprland.monitorFor(win.modelData)

            // Input only reaches the frame and the bar strip; the workspace stays clickable.
            mask: Region {
                Region {
                    x: 0
                    y: 0
                    width: win.width
                    height: root.barHeight
                }
                Region {
                    x: 0
                    y: root.barHeight
                    width: root.frameEnabled ? root.bezelSize : 0
                    height: Math.max(0, win.height - root.barHeight)
                }
                Region {
                    x: Math.max(0, win.width - root.bezelSize)
                    y: root.barHeight
                    width: root.frameEnabled ? root.bezelSize : 0
                    height: Math.max(0, win.height - root.barHeight)
                }
                Region {
                    x: root.bezelSize
                    y: Math.max(0, win.height - root.bezelSize)
                    width: Math.max(0, win.width - root.bezelSize * 2)
                    height: root.frameEnabled ? root.bezelSize : 0
                }
            }

            ConvexFrame {
                anchors.fill: parent
                visible: root.frameEnabled
                anchors.topMargin: root.barHeight
                bezelSize: root.bezelSize
                innerRadius: root.cornerRadius + 2
                color: "#000000"
            }

            ConvexBarStrip {
                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                }
                height: root.barHeight
                barHeight: root.barHeight
                bezelSize: root.bezelSize
                flareW: root.flareW
                flareH: root.flareH
                cornerRadius: root.cornerRadius
                sidePadding: root.sidePadding
                monitor: win.monitor
            }
        }
    }
}
