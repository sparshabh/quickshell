import Quickshell
import QtQuick
import "../../matugen"

Item {
    id: powerMod

    implicitWidth: 28
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight

    MatIcon {
        anchors.centerIn: parent
        size: 15
        icon: "power_settings_new"
        color: Colors.error ?? Colors.md3?.error ?? "#ffb4ab"
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Quickshell.execDetached(["sh", "-c", "wlogout || systemctl poweroff"])
    }
}
