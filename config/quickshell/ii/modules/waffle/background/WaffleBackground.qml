pragma ComponentBehavior: Bound

import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.widgets.widgetCanvas
import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

import qs.modules.ii.background.widgets
import qs.modules.ii.background.widgets.clock
import qs.modules.ii.background.widgets.weather

Variants {
    id: root
    model: Quickshell.screens

    PanelWindow {
        id: panelRoot
        required property var modelData

        screen: modelData
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "quickshell:background"
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        color: "transparent"

        readonly property string monitorName: modelData?.name ?? ""
        readonly property string wallpaperPath: {
            const byMonitor = Config.options.background.wallpaperPathByMonitor ?? {};
            return (panelRoot.monitorName && byMonitor[panelRoot.monitorName]) || Config.options.background.wallpaperPath;
        }
        StyledImage {
            anchors.fill: parent
            source: panelRoot.wallpaperPath
            fillMode: Image.PreserveAspectCrop
        }
    }
}
