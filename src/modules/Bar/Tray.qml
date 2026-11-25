import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick
import "../../matugen"

Item {
    id: trayMod

    readonly property int trayCount: SystemTray.items?.values?.length ?? 0

    visible: trayCount > 0
    implicitHeight: 32
    implicitWidth: trayCount > 0 ? trayRow.implicitWidth : 0
    height: implicitHeight
    width: implicitWidth

    Row {
        id: trayRow
        anchors.centerIn: parent
        spacing: 4

        Repeater {
            model: SystemTray.items

            delegate: Rectangle {
                id: traySlot
                required property SystemTrayItem modelData

                width: 28
                height: 28
                radius: 14
                anchors.verticalCenter: parent.verticalCenter

                color: itemHover.containsMouse
                    ? (Colors.surface_container_highest ?? Colors.md3?.surface_container_highest ?? "#333333")
                    : "transparent"

                Behavior on color {
                    ColorAnimation { duration: 160; easing.type: Easing.OutCubic }
                }

                QsMenuAnchor {
                    id: menuAnchor
                    menu: traySlot.modelData.menu
                    anchor.item: traySlot
                    anchor.edges: Edges.Bottom
                    anchor.gravity: Edges.Bottom
                }

                IconImage {
                    anchors.centerIn: parent
                    width: 17
                    height: 17
                    source: traySlot.modelData.icon
                    smooth: true
                }

                MouseArea {
                    id: itemHover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                    onClicked: mouse => {
                        if (mouse.button === Qt.LeftButton) {
                            if (traySlot.modelData.onlyMenu && traySlot.modelData.hasMenu) {
                                menuAnchor.open()
                            } else {
                                traySlot.modelData.activate()
                            }
                        } else if (mouse.button === Qt.MiddleButton) {
                            traySlot.modelData.secondaryActivate()
                        } else if (mouse.button === Qt.RightButton) {
                            if (traySlot.modelData.hasMenu) {
                                menuAnchor.open()
                            }
                        }
                    }
                }
            }
        }
    }
}
