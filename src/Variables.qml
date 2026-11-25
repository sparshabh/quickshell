pragma Singleton
import Quickshell
import QtQuick

Singleton {
    id: root

    // Border & Bar Dimensions
    property int borderThickness: 15
    property int topBarHeight: 50
    property int cornerRadius: 20

    // Exclusive Zone Offsets
    property int topExclusiveZone: 34
    property int bottomExclusiveZone: 0
    property int leftExclusiveZone: 0
    property int rightExclusiveZone: 0

    // Popup States
    property bool controlCenterOpen: false
    property bool launcherOpen: false
    property real launcherHeight: 0
    Behavior on launcherHeight { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
}
