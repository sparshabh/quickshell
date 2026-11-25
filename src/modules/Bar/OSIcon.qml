import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import "../../matugen"
import "../.."

Rectangle {
    id: osBtn

    property string logoName: "distributor-logo"

    implicitWidth: 32
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    radius: height / 2

    color: hoverArea.containsMouse
        ? (Colors.surface_container_highest ?? Colors.md3?.surface_container_highest ?? "#333333")
        : "transparent"

    Behavior on color { ColorAnimation { duration: 160 } }

    FileView {
        id: osRelease
        path: "/etc/os-release"
        preload: true
        onLoaded: {
            const lines = text().split("\n")
            for (let i = 0; i < lines.length; i++) {
                const line = lines.at(i).trim()
                if (line.startsWith("LOGO=")) {
                    const val = line.substring(5).replace(/^["']|["']$/g, "").trim()
                    if (val.length > 0) osBtn.logoName = val
                    break
                }
            }
        }
    }

    IconImage {
        id: iconImg
        anchors.centerIn: parent
        width: 24
        height: 24
        source: Quickshell.iconPath(osBtn.logoName, true)
        visible: source.toString().length > 0
        smooth: true
    }

    Text {
        anchors.centerIn: parent
        visible: !iconImg.visible
        text: "\uf303"
        color: Colors.primary ?? Colors.md3?.primary ?? "#ffffff"
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 20
    }

    MouseArea {
        id: hoverArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: { Variables.controlCenterOpen = false; Variables.launcherOpen = !Variables.launcherOpen }
    }
}
