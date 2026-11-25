import Quickshell
import Quickshell.Wayland
import QtQuick
import "../matugen"
import ".."
import "Bar"

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: bar

        required property var modelData
        screen: modelData

        anchors {
            top: true
            left: true
            right: true
        }

        implicitHeight: Variables.topBarHeight
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "quickshell-bar"

        Item {
            anchors {
                fill: parent
                leftMargin: Variables.borderThickness + 6
                rightMargin: Variables.borderThickness + 6
            }

            // 1. Left Modules: OSIcon, Window, Media
            Row {
                id: leftModules
                property bool startupVisible: false
                opacity: startupVisible ? 1 : 0
                y: startupVisible ? 0 : -12
                enabled: startupVisible
                Behavior on opacity {
                    NumberAnimation { duration: 420; easing.type: Easing.OutCubic }
                }
                Behavior on y {
                    NumberAnimation { duration: 520; easing.type: Easing.OutCubic }
                }
                Timer {
                    interval: 180
                    running: true
                    onTriggered: leftModules.startupVisible = true
                }
                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                }
                spacing: 8

                OSIcon {
                    anchors.verticalCenter: parent.verticalCenter
                }

                Rectangle {
                    width: 1
                    height: 18
                    anchors.verticalCenter: parent.verticalCenter
                    color: Colors.outline_variant ?? Colors.md3?.outline_variant ?? "#444444"
                }

                Window {
                    anchors.verticalCenter: parent.verticalCenter
                }

                Media {
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            // 2. Center Modules: ClockDate + Weather, Workspaces
            Row {
                id: centerModules
                property bool startupVisible: false
                opacity: startupVisible ? 1 : 0
                y: startupVisible ? 0 : -12
                enabled: startupVisible
                Behavior on opacity {
                    NumberAnimation { duration: 420; easing.type: Easing.OutCubic }
                }
                Behavior on y {
                    NumberAnimation { duration: 520; easing.type: Easing.OutCubic }
                }
                Timer {
                    interval: 360
                    running: true
                    onTriggered: centerModules.startupVisible = true
                }
                anchors.centerIn: parent
                spacing: 12

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10

                    ClockDate {
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Rectangle {
                        width: 1
                        height: 18
                        anchors.verticalCenter: parent.verticalCenter
                        color: Colors.outline_variant ?? Colors.md3?.outline_variant ?? "#444444"
                    }

                    Weather {
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Rectangle {
                    width: 1
                    height: 18
                    anchors.verticalCenter: parent.verticalCenter
                    color: Colors.outline_variant ?? Colors.md3?.outline_variant ?? "#444444"
                }

                Workspaces {
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            // 3. Right Modules: Tray, ControlCenter, PowerButton
            Row {
                id: rightModules
                property bool startupVisible: false
                opacity: startupVisible ? 1 : 0
                y: startupVisible ? 0 : -12
                enabled: startupVisible
                Behavior on opacity {
                    NumberAnimation { duration: 420; easing.type: Easing.OutCubic }
                }
                Behavior on y {
                    NumberAnimation { duration: 520; easing.type: Easing.OutCubic }
                }
                Timer {
                    interval: 540
                    running: true
                    onTriggered: rightModules.startupVisible = true
                }
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                spacing: 8

                Tray {
                    id: trayItem
                    anchors.verticalCenter: parent.verticalCenter
                }

                Rectangle {
                    width: 1
                    height: 18
                    visible: trayItem.visible
                    anchors.verticalCenter: parent.verticalCenter
                    color: Colors.outline_variant ?? Colors.md3?.outline_variant ?? "#444444"
                }

                ControlCenter {
                    anchors.verticalCenter: parent.verticalCenter
                }

                PowerButton {
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }
}
