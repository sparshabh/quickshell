import Quickshell
import Quickshell.Hyprland
import QtQuick
import "../../matugen"

Item {
    id: container

    readonly property int workspaceCount: 10
    readonly property int baseSlotWidth: 24
    readonly property int slotHeight: 26
    readonly property int slotSpacing: 4

    function switchWorkspace(wsId) {
        Hyprland.dispatch("hl.dsp.focus({ workspace = " + wsId + " })")
    }

    function stepWorkspace(delta) {
        const current = Hyprland.focusedWorkspace?.id ?? 1
        let target = current + delta
        if (target < 1) target = workspaceCount
        if (target > workspaceCount) target = 1
        switchWorkspace(target)
    }

    function resolveAppIcon(rawClass) {
        if (!rawClass || rawClass.length === 0) return ""
        const entry = DesktopEntries.byId(rawClass) ?? DesktopEntries.heuristicLookup(rawClass)
        const iconName = entry?.icon ?? rawClass.toLowerCase()
        return Quickshell.iconPath(iconName, true) ?? ""
    }

    property var wsAppIcons: ({})

    function rebuildAppIcons() {
        const map = {}
        for (let i = 1; i <= workspaceCount; i++) map[i] = []

        const clients = Hyprland.toplevels?.values ?? []
        for (let i = 0; i < clients.length; i++) {
            const c = clients.at(i)
            if (!c) continue
            const wsId = c.lastIpcObject?.workspace?.id ?? c.workspace?.id ?? -1
            if (wsId < 1 || wsId > workspaceCount) continue
            const cls = (c.lastIpcObject?.class ?? c.wayland?.appId ?? "").trim()
            if (cls.length === 0) continue
            const iconPath = resolveAppIcon(cls)
            const key = iconPath.length > 0 ? iconPath : ("fallback:" + cls)
            if (map[wsId].length < 4 && map[wsId].indexOf(key) === -1) {
                map[wsId].push(key)
            }
        }
        container.wsAppIcons = map
    }

    Component.onCompleted: {
        Hyprland.refreshToplevels()
        rebuildAppIcons()
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            Hyprland.refreshToplevels()
            iconRefreshTimer.restart()
        }
    }

    Timer {
        id: iconRefreshTimer
        interval: 60
        repeat: false
        onTriggered: container.rebuildAppIcons()
    }

    function isWsOccupied(id) {
        if ((wsAppIcons[id]?.length ?? 0) > 0) return true
        const list = Hyprland.workspaces?.values ?? []
        for (let i = 0; i < list.length; i++) {
            const ws = list.at(i)
            if (ws && ws.id === id && (ws.lastIpcObject?.windows ?? 0) > 0) return true
        }
        return false
    }

    function isWsActive(id) {
        return Hyprland.focusedWorkspace?.id === id
    }
    readonly property int activeIndex: {
        const id = Hyprland.focusedWorkspace?.id ?? 1
        return Math.min(workspaceCount - 1, Math.max(0, id - 1))
    }

    implicitHeight: slotHeight
    implicitWidth: row.implicitWidth
    height: implicitHeight
    width: implicitWidth

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => container.stepWorkspace(event.angleDelta.y > 0 ? -1 : 1)
    }

    Item {
        anchors.fill: parent

        // 1. Sliding Active Workspace Pill (end-4 style)
        Rectangle {
            id: activeSlider
            readonly property Item targetItem: slotRepeater.count > container.activeIndex
                ? slotRepeater.itemAt(container.activeIndex)
                : null

            x: targetItem ? targetItem.x : 0
            y: 0
            width: targetItem ? targetItem.width : container.baseSlotWidth
            height: container.slotHeight
            radius: height / 2
            antialiasing: true
            color: Colors.primary ?? Colors.md3?.primary ?? "#ffffff"

            Behavior on x {
                NumberAnimation { duration: 130; easing.type: Easing.OutQuart }
            }
            Behavior on width {
                NumberAnimation { duration: 120; easing.type: Easing.OutQuart }
            }
        }

        // 2. Workspace Slots Row
        Row {
            id: row
            spacing: container.slotSpacing

            Repeater {
                id: slotRepeater
                model: container.workspaceCount

                delegate: Rectangle {
                    id: slot

                    required property int index
                    readonly property int wsId: index + 1
                    readonly property bool active: container.isWsActive(wsId)
                    readonly property var icons: container.wsAppIcons[wsId] ?? []
                    readonly property bool occupied: icons.length > 0 || container.isWsOccupied(wsId)

                    height: container.slotHeight
                    width: Math.max(container.baseSlotWidth, innerRow.implicitWidth + (active || occupied ? 12 : 0))
                    radius: height / 2
                    antialiasing: true

                    // Active background is handled by activeSlider underneath
                    color: {
                        if (slot.active) return "transparent"
                        if (slot.occupied) return Colors.surface_container_high ?? Colors.md3?.surface_container_high ?? "#2a2a2a"
                        if (hoverArea.containsMouse) return Colors.surface_container_highest ?? Colors.md3?.surface_container_highest ?? "#3a3a3a"
                        return "transparent"
                    }

                    Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutQuart } }

                    Row {
                        id: innerRow
                        anchors.centerIn: parent
                        spacing: 4

                        // Active center dot inside the sliding primary pill
                        Rectangle {
                            visible: slot.active
                            width: 7
                            height: 7
                            radius: 3.5
                            anchors.verticalCenter: parent.verticalCenter
                            color: Colors.on_primary ?? Colors.md3?.on_primary ?? "#000000"
                        }

                        // Application icons for windows on this workspace
                        Repeater {
                            model: slot.icons

                            delegate: Item {
                                required property string modelData
                                readonly property bool hasImg: !modelData.startsWith("fallback:")
                                width: 16
                                height: 16
                                anchors.verticalCenter: parent.verticalCenter

                                Image {
                                    anchors.fill: parent
                                    source: hasImg ? modelData : ""
                                    sourceSize: Qt.size(16, 16)
                                    smooth: true
                                    visible: hasImg && status === Image.Ready
                                }

                                MatIcon {
                                    anchors.centerIn: parent
                                    visible: !hasImg
                                    size: 14
                                    icon: "web_asset"
                                    color: slot.active
                                        ? (Colors.on_primary ?? Colors.md3?.on_primary ?? "#000000")
                                        : (Colors.on_surface ?? Colors.md3?.on_surface ?? "#ffffff")
                                }
                            }
                        }

                        // Empty inactive workspace dot
                        Rectangle {
                            visible: !slot.active && !slot.occupied
                            width: 5
                            height: 5
                            radius: 2.5
                            anchors.verticalCenter: parent.verticalCenter
                            color: hoverArea.containsMouse
                                ? (Colors.on_surface ?? Colors.md3?.on_surface ?? "#ffffff")
                                : (Colors.on_surface_variant ?? Colors.md3?.on_surface_variant ?? "#888888")
                        }
                    }

                    MouseArea {
                        id: hoverArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: container.switchWorkspace(slot.wsId)
                    }
                }
            }
        }
    }
}
