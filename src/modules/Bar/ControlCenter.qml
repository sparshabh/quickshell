import QtQuick
import "../../matugen"
import "../../services"
import "../.."

Rectangle {
    id: ctrlBtn

    implicitHeight: 30
    implicitWidth: iconRow.implicitWidth + 18
    height: implicitHeight
    width: implicitWidth
    radius: height / 2

    color: Variables.controlCenterOpen || hoverArea.containsMouse
        ? (Colors.surface_container_highest ?? Colors.md3?.surface_container_highest ?? "#333333")
        : (Colors.surface_container_high ?? Colors.md3?.surface_container_high ?? "#252525")

    border.width: Variables.controlCenterOpen ? 1 : 0
    border.color: Colors.primary ?? Colors.md3?.primary ?? "#a6e3a1"

    Behavior on color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }

    Row {
        id: iconRow
        anchors.centerIn: parent
        spacing: 8

        // 1. Ethernet (lan) / Wi-Fi Icon
        MatIcon {
            anchors.verticalCenter: parent.verticalCenter
            size: 18
            icon: {
                if (Network.ethernetConnected) return "lan"
                if (Network.wifiConnected) {
                    if (Network.wifiStrength >= 50) return "wifi"
                    if (Network.wifiStrength >= 25) return "wifi_2_bar"
                    return "wifi_1_bar"
                }
                return "wifi_off"
            }
            color: Network.connected
                ? (Colors.on_surface ?? Colors.md3?.on_surface ?? "#ffffff")
                : (Colors.on_surface_variant ?? Colors.md3?.on_surface_variant ?? "#888888")
        }

        // 2. Audio Volume Icon
        MatIcon {
            anchors.verticalCenter: parent.verticalCenter
            size: 18
            icon: {
                if (Audio.muted || Audio.percentage === 0) return "volume_off"
                if (Audio.percentage >= 50) return "volume_up"
                if (Audio.percentage >= 20) return "volume_down"
                return "volume_mute"
            }
            color: (!Audio.muted && Audio.percentage > 0)
                ? (Colors.on_surface ?? Colors.md3?.on_surface ?? "#ffffff")
                : (Colors.on_surface_variant ?? Colors.md3?.on_surface_variant ?? "#888888")
        }

        // 3. Bluetooth Icon
        MatIcon {
            anchors.verticalCenter: parent.verticalCenter
            size: 18
            icon: BluetoothService.powered ? "bluetooth" : "bluetooth_disabled"
            color: BluetoothService.powered
                ? (Colors.primary ?? Colors.md3?.primary ?? "#ffffff")
                : (Colors.on_surface_variant ?? Colors.md3?.on_surface_variant ?? "#888888")
        }
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            Audio.stepVolume(event.angleDelta.y > 0 ? 5 : -5)
        }
    }

    MouseArea {
        id: hoverArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton) {
                Audio.toggleMute()
            } else {
                Variables.controlCenterOpen = !Variables.controlCenterOpen
            }
        }
    }
}
