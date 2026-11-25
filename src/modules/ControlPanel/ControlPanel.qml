import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Layouts
import "../../matugen"
import "../../services"
import "../.."

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: panelWindow
        required property var modelData
        screen: modelData

        visible: Variables.controlCenterOpen
        implicitWidth: 356
        implicitHeight: panelSurface.implicitHeight
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        // The panel touches the bottom edge of the top bar (no floating gap).
        anchors {
            top: true
            right: true
        }
        margins {
            top: Variables.topBarHeight - 1
            right: Variables.borderThickness + 6
        }

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "quickshell-control-center"

        readonly property var player: {
            const list = Mpris.players?.values ?? []
            for (let i = 0; i < list.length; i++) {
                const p = list.at(i)
                if (p && p.playbackState === MprisPlaybackState.Playing) return p
            }
            for (let i = 0; i < list.length; i++) {
                const p = list.at(i)
                if (p && ((p.trackTitle ?? "").length > 0 || (p.identity ?? "").length > 0)) return p
            }
            return list.length > 0 ? list.at(0) : null
        }

        function mediaTitle() {
            if (!player) return "Nothing playing"
            const title = (player.trackTitle ?? "").trim()
            return title.length > 0 ? title : ((player.identity ?? "").trim() || "Unknown track")
        }

        onVisibleChanged: {
            if (visible) {
                Brightness.refresh()
                Audio.refresh()
                Network.refresh()
                BluetoothService.refresh()
            }
        }

        component Tile: Rectangle {
            id: tile
            property string iconName: ""
            property string title: ""
            property string subtitle: ""
            property bool active: false
            property bool actionable: true
            signal clicked()

            Layout.fillWidth: true
            Layout.preferredHeight: 58
            radius: 18
            color: tileMouse.containsMouse
                ? (Colors.surface_container_highest ?? Colors.md3?.surface_container_highest ?? "#30312f")
                : (Colors.surface_container_high ?? Colors.md3?.surface_container_high ?? "#20211f")

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 9
                spacing: 9

                Rectangle {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    radius: 16
                    color: tile.active
                        ? (Colors.primary ?? Colors.md3?.primary ?? "#8fc99e")
                        : (Colors.surface_container_highest ?? Colors.md3?.surface_container_highest ?? "#393a37")
                    Text {
                        anchors.centerIn: parent
                        text: tile.iconName
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 18
                        color: tile.active
                            ? (Colors.on_primary ?? Colors.md3?.on_primary ?? "#14251a")
                            : (Colors.on_surface ?? Colors.md3?.on_surface ?? "#eeeeea")
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1
                    Text {
                        Layout.fillWidth: true
                        text: tile.title
                        color: Colors.on_surface ?? Colors.md3?.on_surface ?? "#eeeeea"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    Text {
                        Layout.fillWidth: true
                        text: tile.subtitle
                        color: Colors.on_surface_variant ?? Colors.md3?.on_surface_variant ?? "#aaa9a2"
                        font.pixelSize: 10
                        elide: Text.ElideRight
                    }
                }
            }

            MouseArea {
                id: tileMouse
                anchors.fill: parent
                enabled: tile.actionable
                hoverEnabled: true
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: tile.clicked()
            }
        }

        component SliderCard: ColumnLayout {
            id: sliderCard
            property string title: ""
            property string iconName: ""
            property real value: 0
            property bool muteButton: false
            signal moved(real value)
            signal iconClicked()

            Layout.fillWidth: true
            spacing: 5

            RowLayout {
                Layout.fillWidth: true
                spacing: 7
                Text {
                    text: sliderCard.iconName
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 16
                    color: Colors.on_surface_variant ?? Colors.md3?.on_surface_variant ?? "#aaa9a2"
                    MouseArea {
                        anchors.fill: parent
                        enabled: sliderCard.muteButton
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: sliderCard.iconClicked()
                    }
                }
                Text {
                    Layout.fillWidth: true
                    text: sliderCard.title
                    color: Colors.on_surface ?? Colors.md3?.on_surface ?? "#eeeeea"
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
                Text {
                    text: Math.round(sliderCard.value * 100) + "%"
                    color: Colors.on_surface_variant ?? Colors.md3?.on_surface_variant ?? "#aaa9a2"
                    font.pixelSize: 10
                    font.family: "monospace"
                }
            }

            Item {
                Layout.fillWidth: true
                implicitHeight: 22

                Rectangle {
                    anchors.fill: parent
                    radius: 11
                    color: Colors.surface_container_highest ?? Colors.md3?.surface_container_highest ?? "#343531"
                }
                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: parent.width * Math.max(0, Math.min(1, sliderCard.value))
                    radius: 11
                    color: Colors.primary ?? Colors.md3?.primary ?? "#8fc99e"
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: sliderCard.iconName
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 12
                    color: sliderCard.value > 0.42
                        ? (Colors.on_primary ?? Colors.md3?.on_primary ?? "#14251a")
                        : (Colors.on_surface ?? Colors.md3?.on_surface ?? "#eeeeea")
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    function setFromMouse(mouseX) {
                        sliderCard.moved(Math.max(0, Math.min(1, mouseX / width)))
                    }
                    onPressed: mouse => setFromMouse(mouse.x)
                    onPositionChanged: mouse => { if (pressed) setFromMouse(mouse.x) }
                }
            }
        }

        Rectangle {
            id: panelSurface
            anchors.fill: parent
            implicitWidth: 356
            implicitHeight: panelContent.implicitHeight + 26
            radius: 22
            color: Colors.surface ?? Colors.md3?.surface ?? "#111210"
            border.width: 1
            border.color: Colors.outline_variant ?? Colors.md3?.outline_variant ?? "#292a27"

            ColumnLayout {
                id: panelContent
                anchors.fill: parent
                anchors.margins: 10
                spacing: 9

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Tile {
                        iconName: Network.ethernetConnected ? "lan" : (Network.wifiEnabled ? "wifi" : "wifi_off")
                        title: Network.ethernetConnected ? "Ethernet" : "Wi-Fi"
                        subtitle: Network.ethernetConnected
                            ? "Connected · enp5s0"
                            : (Network.wifiConnected ? Network.activeSsid : (Network.wifiEnabled ? "Not connected" : "Off"))
                        active: Network.ethernetConnected || Network.wifiEnabled
                        actionable: !Network.ethernetConnected
                        onClicked: Network.setWifiEnabled(!Network.wifiEnabled)
                    }

                    Tile {
                        iconName: BluetoothService.powered ? "bluetooth" : "bluetooth_disabled"
                        title: "Bluetooth"
                        subtitle: BluetoothService.displaySubtitle
                        active: BluetoothService.powered
                        onClicked: BluetoothService.setPowered(!BluetoothService.powered)
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    radius: 15
                    color: Colors.surface_container_low ?? Colors.md3?.surface_container_low ?? "#191a18"
                    implicitHeight: soundSlider.implicitHeight + 14
                    SliderCard {
                        id: soundSlider
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 8
                        title: "Sound"
                        iconName: Audio.muted || Audio.percentage === 0 ? "volume_off" : "volume_up"
                        value: Audio.muted ? 0 : Audio.volume
                        muteButton: true
                        onMoved: value => Audio.setVolume(value)
                        onIconClicked: Audio.toggleMute()
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    radius: 15
                    color: Colors.surface_container_low ?? Colors.md3?.surface_container_low ?? "#191a18"
                    implicitHeight: brightnessSlider.implicitHeight + 14
                    SliderCard {
                        id: brightnessSlider
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 8
                        title: "Display"
                        iconName: "brightness_6"
                        value: Brightness.brightness
                        onMoved: value => Brightness.setBrightness(value)
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 94
                    radius: 15
                    color: Colors.surface_container_low ?? Colors.md3?.surface_container_low ?? "#191a18"

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 9
                        spacing: 10

                        Rectangle {
                            Layout.preferredWidth: 62
                            Layout.preferredHeight: 62
                            radius: 11
                            color: Colors.surface_container_highest ?? Colors.md3?.surface_container_highest ?? "#343531"
                            clip: true
                            Image {
                                anchors.fill: parent
                                source: panelWindow.player?.trackArtUrl ?? ""
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                visible: status === Image.Ready
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: !(panelWindow.player?.trackArtUrl ?? "")
                                text: "music_note"
                                font.family: "Material Symbols Rounded"
                                font.pixelSize: 25
                                color: Colors.primary ?? Colors.md3?.primary ?? "#8fc99e"
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3
                            Text {
                                Layout.fillWidth: true
                                text: panelWindow.mediaTitle()
                                color: Colors.on_surface ?? Colors.md3?.on_surface ?? "#eeeeea"
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }
                            Text {
                                Layout.fillWidth: true
                                text: panelWindow.player ? ((panelWindow.player.trackArtist ?? "").trim() || panelWindow.player.identity || "Media") : "Nothing playing"
                                color: Colors.on_surface_variant ?? Colors.md3?.on_surface_variant ?? "#aaa9a2"
                                font.pixelSize: 10
                                elide: Text.ElideRight
                            }
                            RowLayout {
                                Layout.topMargin: 1
                                spacing: 18
                                Item { Layout.fillWidth: true }
                                Text {
                                    text: "skip_previous"
                                    font.family: "Material Symbols Rounded"
                                    font.pixelSize: 19
                                    color: Colors.on_surface ?? Colors.md3?.on_surface ?? "#eeeeea"
                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: if (panelWindow.player?.canGoPrevious) panelWindow.player.previous()
                                    }
                                }
                                Text {
                                    text: panelWindow.player?.playbackState === MprisPlaybackState.Playing ? "pause" : "play_arrow"
                                    font.family: "Material Symbols Rounded"
                                    font.pixelSize: 22
                                    color: Colors.primary ?? Colors.md3?.primary ?? "#8fc99e"
                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: if (panelWindow.player?.canTogglePlaying) panelWindow.player.togglePlaying()
                                    }
                                }
                                Text {
                                    text: "skip_next"
                                    font.family: "Material Symbols Rounded"
                                    font.pixelSize: 19
                                    color: Colors.on_surface ?? Colors.md3?.on_surface ?? "#eeeeea"
                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: if (panelWindow.player?.canGoNext) panelWindow.player.next()
                                    }
                                }
                                Item { Layout.fillWidth: true }
                            }
                        }
                    }
                }
            }
        }

        Timer {
            interval: 1000
            repeat: true
            running: panelWindow.visible && panelWindow.player?.playbackState === MprisPlaybackState.Playing
            onTriggered: if (panelWindow.player) panelWindow.player.positionChanged()
        }
    }
}
