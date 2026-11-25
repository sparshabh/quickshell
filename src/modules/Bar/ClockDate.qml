import Quickshell
import QtQuick
import "../../matugen"

Item {
    id: clockMod

    implicitHeight: 30
    implicitWidth: row.implicitWidth
    height: implicitHeight
    width: implicitWidth

    SystemClock {
        id: sysClock
        precision: SystemClock.Minutes
    }

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        MatIcon {
            anchors.verticalCenter: parent.verticalCenter
            size: 16
            icon: "schedule"
            color: Colors.primary ?? Colors.md3?.primary ?? "#ffffff"
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(sysClock.date, "hh:mm AP")
            color: Colors.on_surface ?? Colors.md3?.on_surface ?? "#ffffff"
            font.family: "Google Sans Flex"
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "•"
            color: Colors.on_surface_variant ?? Colors.md3?.on_surface_variant ?? "#aaaaaa"
            font.family: "Google Sans Flex"
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        MatIcon {
            anchors.verticalCenter: parent.verticalCenter
            size: 16
            icon: "calendar_today"
            color: Colors.primary ?? Colors.md3?.primary ?? "#ffffff"
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(sysClock.date, "dddd, MMMM d")
            color: Colors.on_surface ?? Colors.md3?.on_surface ?? "#ffffff"
            font.family: "Google Sans Flex"
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
    }
}
