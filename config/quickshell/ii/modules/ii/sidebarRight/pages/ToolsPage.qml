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
    spacing: 10

    property string calcResult: ""
    property string keybindText: ""

    readonly property var actions: [
        { icon: "search", label: Translation.tr("Search"), run: () => { GlobalStates.searchOpen = true; } },
        { icon: "dashboard", label: Translation.tr("Overview"), run: () => { GlobalStates.overviewOpen = true; } },
        { icon: "wallpaper", label: Translation.tr("Wallpaper"), run: () => { GlobalStates.wallpaperSelectorOpen = true; } },
        { icon: "translate", label: Translation.tr("Translate"), run: () => { GlobalStates.screenTranslatorOpen = true; } },
        { icon: "photo_camera", label: Translation.tr("Screenshot"), run: () => Quickshell.execDetached(["bash", "-c", "grim -g \"$(slurp)\" - | wl-copy"]) },
        { icon: "radio_button_checked", label: Translation.tr("Record"), run: () => Quickshell.execDetached(["bash", "-c", "p=/tmp/qs-rec.pid; if [ -f $p ] && kill -0 $(cat $p) 2>/dev/null; then kill -INT $(cat $p); rm -f $p; else mkdir -p ~/Videos; gpu-screen-recorder -w eDP-1 -f 60 -a default_output -o ~/Videos/$(date +%F_%H-%M-%S).mp4 & echo $! > $p; fi"]) },
        { icon: "edit_note", label: Translation.tr("Notes"), run: () => Quickshell.execDetached(["bash", "-c", "mkdir -p ~/.local/share/notes && kitty -e nvim ~/.local/share/notes/scratch.md"]) },
        { icon: "power_settings_new", label: Translation.tr("Session"), run: () => { GlobalStates.sessionOpen = true; } },
        { icon: "refresh", label: Translation.tr("Reload shell"), run: () => Quickshell.reload(true) }
    ]

    // ---------- action tiles ----------
    GridLayout {
        Layout.fillWidth: true
        columns: 3
        columnSpacing: 6
        rowSpacing: 6

        Repeater {
            model: root.actions

            delegate: RippleButton {
                id: tile
                required property var modelData
                Layout.fillWidth: true
                implicitHeight: 54
                buttonRadius: Appearance.rounding.small
                onClicked: tile.modelData.run()

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 0
                    MaterialSymbol {
                        Layout.alignment: Qt.AlignHCenter
                        text: tile.modelData.icon
                        iconSize: 20
                        color: Appearance.colors.colOnLayer1
                    }
                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: tile.modelData.label
                        font.pixelSize: Appearance.font.pixelSize.smallest
                        color: Appearance.colors.colOnLayer1
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }

    // ---------- calculator ----------
    StyledText {
        Layout.topMargin: 4
        text: Translation.tr("Calculator")
        font.pixelSize: Appearance.font.pixelSize.smallie
        font.weight: Font.DemiBold
        color: Appearance.colors.colOnLayer0
    }

    MaterialTextField {
        id: calcInput
        Layout.fillWidth: true
        placeholderText: "2 * (3 + 4)"
        onTextChanged: {
            const expr = text.trim();
            if (expr.length === 0) {
                root.calcResult = "";
                return;
            }
            if (!/^[0-9+\-*/(). %]+$/.test(expr)) {
                root.calcResult = Translation.tr("invalid");
                return;
            }
            try {
                const v = Function("\"use strict\";return (" + expr + ")")();
                root.calcResult = (typeof v === "number" && isFinite(v)) ? String(v) : Translation.tr("invalid");
            } catch (e) {
                root.calcResult = "";
            }
        }
    }

    StyledText {
        text: root.calcResult
        visible: root.calcResult.length > 0
        font.pixelSize: Appearance.font.pixelSize.normal
        font.weight: Font.Bold
        color: Appearance.colors.colPrimary
    }

    // ---------- clipboard ----------
    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 4
        StyledText {
            text: Translation.tr("Clipboard")
            font.pixelSize: Appearance.font.pixelSize.smallie
            font.weight: Font.DemiBold
            color: Appearance.colors.colOnLayer0
        }
        Item {
            Layout.fillWidth: true
        }
        RippleButton {
            implicitWidth: 26
            implicitHeight: 26
            buttonRadius: Appearance.rounding.full
            onClicked: Cliphist.refresh()
            MaterialSymbol {
                anchors.centerIn: parent
                text: "refresh"
                iconSize: 16
                color: Appearance.colors.colOnLayer1
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        Repeater {
            model: (Cliphist.entries ?? []).slice(0, 12)

            delegate: RippleButton {
                id: clipEntry
                required property var modelData
                Layout.fillWidth: true
                implicitHeight: 28
                buttonRadius: Appearance.rounding.verysmall
                onClicked: Cliphist.copy(clipEntry.modelData)

                StyledText {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    verticalAlignment: Text.AlignVCenter
                    text: String(clipEntry.modelData).replace(/^\s*\S+\s+/, "").replace(/\n/g, " ")
                    elide: Text.ElideRight
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colOnLayer1
                }
            }
        }
    }

    // ---------- keybinds ----------
    StyledText {
        Layout.topMargin: 4
        text: Translation.tr("Keybinds")
        font.pixelSize: Appearance.font.pixelSize.smallie
        font.weight: Font.DemiBold
        color: Appearance.colors.colOnLayer0
    }

    Process {
        id: bindsProc
        command: ["bash", "-c", "hyprctl binds | grep -E '^\\s*(key|modmask|dispatcher|arg):' | tr -s ' ' | head -120"]
        stdout: StdioCollector {
            id: bindsOut
            onStreamFinished: root.keybindText = bindsOut.text
        }
    }

    Component.onCompleted: bindsProc.running = true

    Flickable {
        Layout.fillWidth: true
        Layout.preferredHeight: 150
        clip: true
        contentHeight: bindsText.implicitHeight
        boundsBehavior: Flickable.StopAtBounds

        StyledText {
            id: bindsText
            width: parent.width
            text: root.keybindText
            wrapMode: Text.NoWrap
            font.pixelSize: Appearance.font.pixelSize.smallest
            font.family: Appearance.font.family.monospace
            color: Appearance.colors.colOnLayer1
        }
    }

    Item {
        Layout.fillHeight: true
    }
}
