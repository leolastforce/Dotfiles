import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import qs.modules.ii.sidebarRight.volumeMixer
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris

ColumnLayout {
    id: root
    spacing: 10

    readonly property var player: MprisController.activePlayer ?? null
    readonly property real pos: root.player?.position ?? 0
    readonly property real len: root.player?.length ?? 0
    readonly property bool hasPlayer: root.player !== null

    property bool seeking: false
    property real seekValue: 0

    // ---------- art + metadata ----------
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 140
        radius: Appearance.rounding.normal
        color: Appearance.colors.colLayer1
        clip: true

        Image {
            id: art
            anchors.fill: parent
            anchors.margins: 2
            source: root.player?.trackArtUrl ?? ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: source.toString().length > 0
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10
            visible: !art.visible

            MaterialSymbol {
                text: "music_note"
                iconSize: 44
                color: Appearance.colors.colOnLayer1
            }
            Item {
                Layout.fillWidth: true
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0

        StyledText {
            Layout.fillWidth: true
            text: root.player?.trackTitle ?? Translation.tr("Nothing playing")
            font.pixelSize: Appearance.font.pixelSize.normal
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            color: Appearance.colors.colOnLayer0
        }
        StyledText {
            Layout.fillWidth: true
            text: root.player?.trackArtist ?? ""
            font.pixelSize: Appearance.font.pixelSize.smaller
            elide: Text.ElideRight
            color: Appearance.colors.colSubtext
        }
        StyledText {
            Layout.fillWidth: true
            text: root.player?.trackAlbum ?? ""
            font.pixelSize: Appearance.font.pixelSize.smaller
            elide: Text.ElideRight
            color: Appearance.colors.colSubtext
        }
    }

    // ---------- seek ----------
    StyledSlider {
        Layout.fillWidth: true
        enabled: root.len > 0
        from: 0
        to: 1
        value: root.seeking ? root.seekValue : (root.len > 0 ? root.pos / root.len : 0)
        onMoved: root.seekValue = value
        onPressedChanged: {
            if (pressed) {
                root.seekValue = value;
                root.seeking = true;
            } else {
                if (root.player && root.len > 0)
                    root.player.position = root.seekValue * root.len;
                root.seeking = false;
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        StyledText {
            text: StringUtils.friendlyTimeForSeconds(root.seeking ? root.seekValue * root.len : root.pos)
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colSubtext
        }
        Item {
            Layout.fillWidth: true
        }
        StyledText {
            text: StringUtils.friendlyTimeForSeconds(root.len)
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colSubtext
        }
    }

    // ---------- transport ----------
    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: 14

        RippleButton {
            implicitWidth: 40
            implicitHeight: 40
            buttonRadius: Appearance.rounding.full
            colBackground: "transparent"
            enabled: root.player?.canGoPrevious ?? false
            onClicked: root.player?.previous()
            MaterialSymbol {
                anchors.centerIn: parent
                text: "skip_previous"
                iconSize: 26
                color: Appearance.colors.colOnLayer0
            }
        }

        RippleButton {
            implicitWidth: 54
            implicitHeight: 54
            buttonRadius: Appearance.rounding.full
            enabled: root.hasPlayer
            onClicked: MprisController.togglePlaying()
            MaterialSymbol {
                anchors.centerIn: parent
                text: MprisController.isPlaying ? "pause" : "play_arrow"
                iconSize: 32
                color: Appearance.colors.colOnPrimary
            }
        }

        RippleButton {
            implicitWidth: 40
            implicitHeight: 40
            buttonRadius: Appearance.rounding.full
            colBackground: "transparent"
            enabled: root.player?.canGoNext ?? false
            onClicked: root.player?.next()
            MaterialSymbol {
                anchors.centerIn: parent
                text: "skip_next"
                iconSize: 26
                color: Appearance.colors.colOnLayer0
            }
        }
    }

    // ---------- per-app volume ----------
    StyledText {
        Layout.topMargin: 6
        text: Translation.tr("Per-app volume")
        font.pixelSize: Appearance.font.pixelSize.smallie
        font.weight: Font.DemiBold
        color: Appearance.colors.colOnLayer0
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        Repeater {
            model: Audio.outputAppNodes ?? []
            delegate: VolumeMixerEntry {
                node: modelData
                Layout.fillWidth: true
            }
        }

        StyledText {
            visible: (Audio.outputAppNodes ?? []).length === 0
            text: Translation.tr("No apps playing audio")
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colSubtext
        }
    }
}
