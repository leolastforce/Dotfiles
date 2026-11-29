import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: root
    spacing: 8

    property var stats: ({})
    property var procs: []

    function refresh() {
        sysProc.running = true;
        psProc.running = true;
    }

    Component.onCompleted: refresh()

    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Process {
        id: sysProc
        command: ["bash", "-c", `
b=/sys/class/power_supply/BAT1
ct=-1
for d in /sys/class/hwmon/hwmon*; do
  if [ "$(cat "$d/name" 2>/dev/null)" = coretemp ]; then ct=$(( $(cat "$d/temp1_input" 2>/dev/null || echo 0) / 1000 )); break; fi
done
fan=-1
for d in /sys/class/hwmon/hwmon*; do
  if [ -r "$d/fan1_input" ]; then fan=$(cat "$d/fan1_input"); break; fi
done
health=-1
if [ -r "$b/energy_full" ] && [ -r "$b/energy_full_design" ]; then
  health=$(( 100 * $(cat "$b/energy_full") / $(cat "$b/energy_full_design") ))
fi
gpu=$(nvidia-smi --query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null | head -1 | tr -d ' ')
disk=$(df -h / | awk 'NR==2{print $3" / "$2}')
prof=$(powerprofilesctl get 2>/dev/null)
echo "cpu_temp=$ct"
echo "fan=$fan"
echo "health=$health"
echo "gpu=$gpu"
echo "disk=$disk"
echo "profile=$prof"
`]
        stdout: StdioCollector {
            id: sysOut
            onStreamFinished: {
                const m = {};
                sysOut.text.trim().split("\n").forEach(line => {
                    const i = line.indexOf("=");
                    if (i > 0)
                        m[line.slice(0, i)] = line.slice(i + 1);
                });
                root.stats = m;
            }
        }
    }

    Process {
        id: psProc
        command: ["bash", "-c", "ps -eo comm,pcpu --sort=-pcpu --no-headers | head -5"]
        stdout: StdioCollector {
            id: psOut
            onStreamFinished: {
                root.procs = psOut.text.trim().split("\n").filter(l => l.length > 0).map(line => {
                    const p = line.trim().split(/\s+/);
                    return { name: p[0], cpu: p[1] };
                });
            }
        }
    }

    // ---------- CPU ----------
    StatCard {
        title: Translation.tr("CPU")
        value: Math.round((ResourceUsage.cpuUsage ?? 0) * 100) + "%"
        fraction: ResourceUsage.cpuUsage ?? 0
        showBar: true
        detail: (root.stats.cpu_temp ?? -1) > 0 ? (root.stats.cpu_temp + "°C") : ""
    }

    // ---------- Memory ----------
    StatCard {
        title: Translation.tr("RAM")
        value: (ResourceUsage.memoryUsed / 1048576).toFixed(1) + " / " + (ResourceUsage.memoryTotal / 1048576).toFixed(1) + " GiB"
        fraction: ResourceUsage.memoryUsedPercentage ?? 0
        showBar: true
    }

    StatCard {
        title: Translation.tr("Swap")
        value: (ResourceUsage.swapUsed / 1048576).toFixed(1) + " / " + (ResourceUsage.swapTotal / 1048576).toFixed(1) + " GiB"
        fraction: ResourceUsage.swapUsedPercentage ?? 0
        showBar: true
    }

    // ---------- GPU ----------
    StatCard {
        title: Translation.tr("GPU")
        value: root.gpuUtil >= 0 ? (root.gpuUtil + "%") : Translation.tr("n/a")
        fraction: (root.gpuUtil < 0 ? 0 : root.gpuUtil / 100)
        showBar: root.gpuUtil >= 0
        detail: root.gpuTemp >= 0 ? (root.gpuTemp + "°C") : ""
    }

    StatCard {
        title: Translation.tr("VRAM")
        value: root.gpuTotal > 0 ? (root.gpuUsed + " / " + root.gpuTotal + " MiB") : Translation.tr("n/a")
        fraction: root.gpuTotal > 0 ? (root.gpuUsed / root.gpuTotal) : 0
        showBar: root.gpuTotal > 0
    }

    readonly property int gpuUtil: {
        const g = (root.stats.gpu ?? "").split(",");
        return g.length >= 1 ? (Number(g[0]) || 0) : -1;
    }
    readonly property int gpuTemp: {
        const g = (root.stats.gpu ?? "").split(",");
        return g.length >= 2 ? Math.round(Number(g[1]) || 0) : -1;
    }
    readonly property int gpuUsed: {
        const g = (root.stats.gpu ?? "").split(",");
        return g.length >= 3 ? (Number(g[2]) || 0) : 0;
    }
    readonly property int gpuTotal: {
        const g = (root.stats.gpu ?? "").split(",");
        return g.length >= 4 ? (Number(g[3]) || 0) : 0;
    }

    // ---------- Misc rows ----------
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        InfoRow { label: Translation.tr("Fan"); value: (root.stats.fan ?? -1) > 0 ? (root.stats.fan + " RPM") : Translation.tr("n/a") }
        InfoRow { label: Translation.tr("Power profile"); value: root.stats.profile && root.stats.profile.length ? root.stats.profile : Translation.tr("n/a") }
        InfoRow { label: Translation.tr("Battery health"); value: (root.stats.health ?? -1) > 0 ? (root.stats.health + "%") : Translation.tr("n/a") }
        InfoRow { label: Translation.tr("Disk /"); value: root.stats.disk && root.stats.disk.length ? root.stats.disk : Translation.tr("n/a") }
    }

    // ---------- Top processes ----------
    StyledText {
        Layout.topMargin: 4
        text: Translation.tr("Top processes")
        font.pixelSize: Appearance.font.pixelSize.smallie
        font.weight: Font.DemiBold
        color: Appearance.colors.colOnLayer0
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        Repeater {
            model: root.procs

            delegate: Rectangle {
                id: procRow
                required property var modelData
                Layout.fillWidth: true
                implicitHeight: procRowLayout.implicitHeight + 8
                radius: Appearance.rounding.verysmall
                color: procHover.hovered ? Appearance.colors.colLayer2 : Appearance.colors.colLayer1

                RowLayout {
                    id: procRowLayout
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 4
                    spacing: 6
                    StyledText {
                        Layout.fillWidth: true
                        text: procRow.modelData.name
                        elide: Text.ElideRight
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: Appearance.colors.colOnLayer1
                    }
                    StyledText {
                        text: procRow.modelData.cpu + "%"
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: Appearance.colors.colPrimary
                    }
                    RippleButton {
                        implicitWidth: 26
                        implicitHeight: 26
                        buttonRadius: Appearance.rounding.full
                        colBackground: "transparent"
                        onClicked: Quickshell.execDetached(["pkill", "-TERM", "-x", procRow.modelData.name])
                        MaterialSymbol {
                            anchors.centerIn: parent
                            text: "close"
                            iconSize: 16
                            color: Appearance.colors.colError
                        }
                    }
                }

                HoverHandler {
                    id: procHover
                }
            }
        }
    }

    component InfoRow: RowLayout {
        id: infoRow
        property string label
        property string value
        Layout.fillWidth: true
        spacing: 6
        StyledText {
            text: infoRow.label
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colOnLayer0
        }
        Item {
            Layout.fillWidth: true
        }
        StyledText {
            text: infoRow.value
            font.pixelSize: Appearance.font.pixelSize.smaller
            font.weight: Font.DemiBold
            color: Appearance.colors.colOnLayer0
        }
    }

    component StatCard: Rectangle {
        id: statCard
        property string title
        property string value
        property string detail: ""
        property real fraction: 0
        property bool showBar: false
        Layout.fillWidth: true
        implicitHeight: statCardLayout.implicitHeight + 16
        radius: Appearance.rounding.small
        color: Appearance.colors.colLayer1

        ColumnLayout {
            id: statCardLayout
            anchors.fill: parent
            anchors.margins: 8
            spacing: 4

            RowLayout {
                Layout.fillWidth: true
                StyledText {
                    text: statCard.title
                    font.pixelSize: Appearance.font.pixelSize.smallie
                    color: Appearance.colors.colOnLayer1
                }
                Item {
                    Layout.fillWidth: true
                }
                StyledText {
                    text: statCard.detail
                    visible: statCard.detail.length > 0
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colOnLayer1
                }
                StyledText {
                    text: statCard.value
                    font.pixelSize: Appearance.font.pixelSize.smallie
                    font.weight: Font.Bold
                    color: Appearance.colors.colPrimary
                }
            }

            StyledProgressBar {
                Layout.fillWidth: true
                visible: statCard.showBar
                value: statCard.fraction
            }
        }
    }
}
