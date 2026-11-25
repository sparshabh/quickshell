import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import QtQuick.Shapes
import "../../matugen"
import "../.."
import "../Bar"

Scope {
    id: launcherScope

    IpcHandler {
        target: "launcher"
        function toggle(): void { Variables.launcherOpen = !Variables.launcherOpen }
        function open(): void { Variables.launcherOpen = true }
        function close(): void { searchInput.text = ""; Variables.launcherOpen = false }
    }

    GlobalShortcut {
        name: "launcher"
        description: "Toggle App Launcher"
        onPressed: Variables.launcherOpen = !Variables.launcherOpen
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            readonly property bool isActiveScreen: modelData.name === (Hyprland.focusedMonitor?.name ?? modelData.name)

            property string query: ""
            property int selectedIndex: 0

            readonly property int earRadius: Variables.cornerRadius
            readonly property int cardWidth: 560
            readonly property int visibleRows: Math.min(8, win.filteredApps.length)
                        readonly property int dynamicHeight: (visibleRows > 0 ? (visibleRows * 56) : 0) + 68
            readonly property color cSurface: Qt.alpha(Colors.surface ?? Colors.md3?.surface ?? "#181918", 0.82)
            readonly property color cCard: Colors.surface_container_high ?? Colors.md3?.surface_container_high ?? "#222422"
            readonly property color cSelected: Colors.surface_container_highest ?? Colors.md3?.surface_container_highest ?? "#2d302d"
            readonly property color cPrimary: Colors.primary ?? Colors.md3?.primary ?? "#b4c5ff"
            readonly property color cText: Colors.on_surface ?? Colors.md3?.on_surface ?? "#e2e3df"
            readonly property color cSubText: Colors.on_surface_variant ?? Colors.md3?.on_surface_variant ?? "#9ea39d"

            property var allApps: []
            property var pinnedNames: []

            readonly property var pinnedApps: {
                const out = []
                for (let i = 0; i < win.pinnedNames.length; i++) {
                    const target = win.pinnedNames[i]
                    for (let j = 0; j < win.allApps.length; j++) {
                        if (win.allApps[j].name === target) { out.push(win.allApps[j]); break }
                    }
                }
                return out
            }

            readonly property bool showPinned: win.pinnedApps.length > 0 && win.query.trim().length === 0

            readonly property var displayList: {
                const q = win.query.trim()
                if (q.length > 0) return win.filteredApps
                const out = []
                if (win.pinnedApps.length > 0) {
                    out.push({ isHeader: true, title: "Pinned" })
                    for (let i = 0; i < win.pinnedApps.length; i++) out.push(win.pinnedApps[i])
                    out.push({ isHeader: true, title: "Applications" })
                    for (let i = 0; i < win.filteredApps.length; i++) {
                        if (win.pinnedNames.indexOf(win.filteredApps[i].name) === -1) out.push(win.filteredApps[i])
                    }
                } else {
                    if (win.filteredApps.length > 0) out.push({ isHeader: true, title: "Applications" })
                    for (let i = 0; i < win.filteredApps.length; i++) out.push(win.filteredApps[i])
                }
                return out
            }

            function moveSelection(step) {
                let idx = win.selectedIndex + step
                while (idx >= 0 && idx < win.displayList.length && win.displayList[idx].isHeader) idx += step
                if (idx >= 0 && idx < win.displayList.length) {
                    win.selectedIndex = idx
                    appList.positionViewAtIndex(idx, ListView.Contain)
                }
            }

            function togglePin(app) {
                if (!app || !app.name) return
                const list = win.pinnedNames.slice()
                const idx = list.indexOf(app.name)
                if (idx !== -1) list.splice(idx, 1)
                else list.push(app.name)
                win.pinnedNames = list
                savePinsProc.command = ["python3", "-c", "import json,os; open(os.path.expanduser('~/.config/quickshell/pinned_apps.json'),'w').write(json.dumps(" + JSON.stringify(list) + "))"]
                savePinsProc.running = true
            }

            Process { id: savePinsProc }

            Process {
                id: loadPinsProc
                command: ["python3", "-c", "import os; p=os.path.expanduser('~/.config/quickshell/pinned_apps.json'); print(open(p).read() if os.path.exists(p) else '[]')"]
                running: true
                stdout: StdioCollector {
                    onStreamFinished: {
                        try {
                            const arr = JSON.parse(this.text.trim())
                            if (Array.isArray(arr)) win.pinnedNames = arr
                        } catch (e) {}
                    }
                }
            }

            function syncApps() {
                const src = DesktopEntries.applications?.values ?? []
                if (false) {
                    const arr = []
                    for (let i = 0; i < src.length; i++) {
                        const a = src.at(i)
                        if (a && !a.noDisplay) {
                            arr.push({
                                name: a.name || "App",
                                comment: a.comment || a.genericName || "",
                                icon: a.icon || "",
                                exec: a.execString || "",
                                terminal: a.runInTerminal || false,
                                entry: a
                            })
                        }
                    }
                    arr.sort((a, b) => a.name.localeCompare(b.name))
                    win.allApps = arr
                } else {
                    desktopScanProc.running = true
                }
            }

            Process {
                id: desktopScanProc
                command: [
                    "python3", "-c",
                    "import glob, os, configparser, json\n" +
                    "dirs = ['/usr/share/applications', '/usr/local/share/applications', '/var/lib/flatpak/exports/share/applications', os.path.expanduser('~/.local/share/applications'), os.path.expanduser('~/.local/share/flatpak/exports/share/applications')]\n" +
                    "seen = {}\n" +
                    "for d in dirs:\n" +
                    "  for f in glob.glob(d + '/*.desktop'):\n" +
                    "    cp = configparser.ConfigParser(interpolation=None)\n" +
                    "    try:\n" +
                    "      cp.read(f, encoding='utf-8')\n" +
                    "      if 'Desktop Entry' not in cp: continue\n" +
                    "      e = cp['Desktop Entry']\n" +
                    "      if e.get('NoDisplay','').lower()=='true' or e.get('Hidden','').lower()=='true': continue\n" +
                    "      if e.get('Type','') != 'Application': continue\n" +
                    "      name = e.get('Name','').strip()\n" +
                    "      if not name: continue\n" +
                    "      exe = e.get('Exec','').replace('@@u','').replace('@@','').split('%')[0].strip()\n" +
                    "      seen[os.path.basename(f)] = {'name': name, 'comment': e.get('Comment', e.get('GenericName','')).strip(), 'icon': e.get('Icon','').strip(), 'exec': exe, 'terminal': e.get('Terminal','').lower()=='true'}\n" +
                    "    except Exception: pass\n" +
                    "print(json.dumps(sorted(seen.values(), key=lambda x: x['name'].lower())))"
                ]
                running: true
                stdout: StdioCollector {
                    onStreamFinished: {
                        try {
                            const parsed = JSON.parse(this.text.trim())
                            if (Array.isArray(parsed) && parsed.length > 0) win.allApps = parsed
                        } catch (e) {}
                    }
                }
            }

            Component.onCompleted: syncApps()

            readonly property var filteredApps: {
                const list = win.allApps
                const q = win.query.trim().toLowerCase()
                if (q.length === 0) return list
                const out = []
                for (let i = 0; i < list.length; i++) {
                    const app = list[i]
                    if (!app) continue
                    const name = (app.name || "").toLowerCase()
                    const comment = (app.comment || "").toLowerCase()
                    if (name.indexOf(q) !== -1 || comment.indexOf(q) !== -1) {
                        out.push(app)
                    }
                }
                out.sort((a, b) => {
                    const aS = (a.name || "").toLowerCase().indexOf(q) === 0 ? 0 : 1
                    const bS = (b.name || "").toLowerCase().indexOf(q) === 0 ? 0 : 1
                    return aS - bS
                })
                return out
            }

            function launchApp(app) {
                if (!app) return
                searchInput.text = ""; Variables.launcherOpen = false
                if (app.entry) {
                    if (app.terminal) Quickshell.execDetached(["sh", "-c", "kitty -e " + app.exec + " || foot " + app.exec])
                    else app.entry.execute()
                } else if (app.exec) {
                    if (app.terminal) Quickshell.execDetached(["sh", "-c", "kitty -e " + app.exec + " || foot " + app.exec])
                    else Quickshell.execDetached(["sh", "-c", app.exec + " &"])
                }
            }

            visible: (Variables.launcherOpen || Variables.launcherHeight > 0.5) && isActiveScreen
            anchors { bottom: true; left: true; right: true }
            margins.bottom: Variables.borderThickness - 4
            implicitHeight: 620
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell-launcher"
            WlrLayershell.keyboardFocus: Variables.launcherOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

            Timer {
                id: focusTimer
                interval: 30
                repeat: false
                onTriggered: searchInput.forceActiveFocus(Qt.PopupFocusReason)
            }

            onVisibleChanged: {
                if (visible) {
                    if (allApps.length === 0) syncApps()
                    searchInput.text = ""
                    query = ""
                    selectedIndex = (displayList.length > 0 && displayList[0].isHeader) ? 1 : 0
                    searchInput.forceActiveFocus()
                    focusTimer.restart()
                }
            }


            Connections {
                target: Variables
                function onLauncherOpenChanged() {
                    if (Variables.launcherOpen) {
                        if (win.allApps.length === 0) win.syncApps()
                        searchInput.text = ""
                        win.query = ""
                        win.selectedIndex = (win.displayList.length > 0 && win.displayList[0].isHeader) ? 1 : 0
                        searchInput.forceActiveFocus()
                    } else {
                        searchInput.text = ""
                        win.query = ""
                    }
                }
            }

            HyprlandFocusGrab {
                windows: [win]
                active: Variables.launcherOpen && isActiveScreen
                onActiveChanged: if (active) searchInput.forceActiveFocus(Qt.PopupFocusReason)
                onCleared: { searchInput.text = ""; Variables.launcherOpen = false }
            }

            // Clipping mask aligned to the inner edge of ScreenBorder
            Item {
                anchors.fill: parent
                clip: true

            // Centered Bottom-Docked Caelestia Drawer Container (integrated into ScreenBorders)
            Item {
                id: drawerRoot
                focus: true
                width: win.cardWidth + (win.earRadius * 2)
                height: Variables.launcherHeight
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 0
                clip: true
                Binding {
                    target: Variables
                    property: "launcherHeight"
                    value: (Variables.launcherOpen && win.isActiveScreen) ? win.dynamicHeight : 0
                    when: win.isActiveScreen
                }

                // Single seamless Shape: rounded top corners + concave inverted bottom ears melting into ScreenBorders
                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        fillColor: win.cSurface
                        strokeWidth: 0

                        // Start at bottom-left outer tip of the concave ear
                        startX: 0
                        startY: drawerRoot.height

                        // Bottom-left inverted concave fillet curving up into left wall
                        PathArc {
                            x: win.earRadius
                            y: drawerRoot.height - win.earRadius
                            radiusX: win.earRadius
                            radiusY: win.earRadius
                            direction: PathArc.Counterclockwise
                        }

                        // Left vertical wall up to top-left corner
                        PathLine { x: win.earRadius; y: win.earRadius }

                        // Top-left rounded corner
                        PathArc {
                            x: win.earRadius * 2
                            y: 0
                            radiusX: win.earRadius
                            radiusY: win.earRadius
                            direction: PathArc.Clockwise
                        }

                        // Top horizontal edge
                        PathLine { x: drawerRoot.width - (win.earRadius * 2); y: 0 }

                        // Top-right rounded corner
                        PathArc {
                            x: drawerRoot.width - win.earRadius
                            y: win.earRadius
                            radiusX: win.earRadius
                            radiusY: win.earRadius
                            direction: PathArc.Clockwise
                        }

                        // Right vertical wall down to bottom-right concave fillet
                        PathLine { x: drawerRoot.width - win.earRadius; y: drawerRoot.height - win.earRadius }

                        // Bottom-right inverted concave fillet curving out to bottom border
                        PathArc {
                            x: drawerRoot.width
                            y: drawerRoot.height
                            radiusX: win.earRadius
                            radiusY: win.earRadius
                            direction: PathArc.Counterclockwise
                        }

                        // Close along the bottom border seam
                        PathLine { x: 0; y: drawerRoot.height }
                    }
                }
                Column {
                    anchors {
                        fill: parent
                        leftMargin: win.earRadius + 14
                        rightMargin: win.earRadius + 14
                        topMargin: 14
                        bottomMargin: 0
                    }
                    spacing: 10

                    // Top Application List + Right-Edge Scrollbar
                    Item {
                        visible: win.visibleRows > 0
                        width: parent.width
                        height: win.visibleRows * 52

                    ListView {
                        id: appList
                        anchors.fill: parent
                        clip: true
                        model: win.displayList
                        boundsBehavior: Flickable.StopAtBounds
                        interactive: true

                        NumberAnimation {
                            id: smoothScrollAnim
                            target: appList
                            property: "contentY"
                            duration: 180
                            easing.type: Easing.OutCubic
                        }

                        WheelHandler {
                            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                            onWheel: (event) => {
                                const maxScroll = Math.max(0, appList.contentHeight - appList.height)
                                if (maxScroll <= 0) return
                                const step = (event.angleDelta.y / 120) * 110
                                const base = smoothScrollAnim.running ? smoothScrollAnim.to : appList.contentY
                                const targetY = Math.max(0, Math.min(maxScroll, base - step))
                                smoothScrollAnim.stop()
                                smoothScrollAnim.to = targetY
                                smoothScrollAnim.start()
                            }
                        }

                        currentIndex: win.selectedIndex
                        highlightFollowsCurrentItem: false
                        highlight: Rectangle {
                            width: appList.width
                            height: 54
                            radius: 16
                            color: win.cSelected
                            y: appList.currentItem ? appList.currentItem.y : 0
                            Behavior on y {
                                NumberAnimation { duration: 130; easing.type: Easing.OutQuart }
                            }
                        }

                        delegate: Item {
                            required property var modelData
                            required property int index
                            readonly property bool isHeader: modelData.isHeader === true
                            readonly property bool isSelected: !isHeader && index === win.selectedIndex
                            readonly property string iconUrl: !isHeader ? (Quickshell.iconPath(modelData.icon || "", true) ?? "") : ""

                            width: appList.width
                            height: isHeader ? 28 : 54

                            Row {
                                visible: isHeader
                                anchors { left: parent.left; right: parent.right; leftMargin: 12; rightMargin: 12; verticalCenter: parent.verticalCenter }
                                spacing: 10

                                Text {
                                    id: headerLabel
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.title || ""
                                    color: win.cPrimary
                                    font.family: "Google Sans Flex"
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                }

                                Rectangle {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - headerLabel.width - 10
                                    height: 1
                                    color: Colors.outline_variant ?? Colors.md3?.outline_variant ?? "#444444"
                                    opacity: 0.45
                                }
                            }

                            Item {
                                visible: !isHeader
                                anchors.fill: parent

                            Row {
                                anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                                spacing: 14

                                Item {
                                    width: 32; height: 32; anchors.verticalCenter: parent.verticalCenter
                                    Image {
                                        anchors.fill: parent; source: iconUrl; sourceSize: Qt.size(32, 32); smooth: true
                                        asynchronous: true
                                        visible: iconUrl.length > 0 && status === Image.Ready
                                    }
                                    MatIcon {
                                        anchors.centerIn: parent; visible: iconUrl.length === 0
                                        size: 24; icon: "apps"; color: win.cText
                                    }
                                }

                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 46
                                    spacing: 1
                                    Text {
                                        width: parent.width; text: modelData.name || "App"
                                        color: win.cText
                                        font.family: "Google Sans Flex"; font.pixelSize: 13; font.weight: Font.Bold; elide: Text.ElideRight
                                    }
                                    Text {
                                        visible: (modelData.comment || modelData.comment || "").length > 0
                                        width: parent.width; text: modelData.comment || modelData.comment || ""
                                        color: win.cSubText
                                        font.family: "Google Sans Flex"; font.pixelSize: 11; elide: Text.ElideRight
                                    }
                                }
                            }

                            MatIcon {
                                id: pinBadge
                                visible: win.pinnedNames.indexOf(modelData.name) !== -1
                                anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                                z: 2
                                size: 16
                                icon: "keep"
                                color: pinUnpinArea.containsMouse ? (Colors.error ?? "#ffb4ab") : win.cPrimary
                                opacity: pinUnpinArea.containsMouse ? 1.0 : 0.85

                                MouseArea {
                                    id: pinUnpinArea
                                    anchors { fill: parent; margins: -6 }
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: (mouse) => {
                                        mouse.accepted = true
                                        win.togglePin(modelData)
                                    }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent; hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: Qt.PointingHandCursor
                                onEntered: if (!isHeader) win.selectedIndex = index
                                onClicked: (mouse) => {
                                    if (isHeader) return
                                    if (mouse.button === Qt.RightButton) win.togglePin(modelData)
                                    else win.launchApp(modelData)
                                }
                            }
                            }
                        }
                    }
                    }

                    // Bottom Search Bar Pill (with search icon + clear X button)
                    Rectangle {
                        width: parent.width
                        height: 46
                        radius: 23
                        color: win.cCard

                        Row {
                            anchors { fill: parent; leftMargin: 14; rightMargin: 12 }
                            spacing: 10

                            MatIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                size: 20
                                icon: "search"
                                color: win.cSubText
                            }

                            TextInput {
                                id: searchInput
                                Component.onCompleted: { text = ""; win.query = "" }
                                focus: true
                                width: parent.width - 54
                                anchors.verticalCenter: parent.verticalCenter
                                color: win.cText
                                font.family: "Google Sans Flex"
                                font.pixelSize: 13
                                clip: true
                                onTextChanged: { win.query = text; win.selectedIndex = (win.displayList.length > 0 && win.displayList[0].isHeader) ? 1 : 0 }
                                Keys.onEscapePressed: { searchInput.text = ""; Variables.launcherOpen = false }
                                Keys.onDownPressed: win.moveSelection(1)
                                Keys.onUpPressed: win.moveSelection(-1)
                                Keys.onReturnPressed: { const item = win.displayList[win.selectedIndex]; if (item && !item.isHeader) win.launchApp(item) }
                                Keys.onEnterPressed: Keys.onReturnPressed(event)

                                Text {
                                    visible: searchInput.text.length === 0
                                    text: "Search applications..."
                                    color: win.cSubText
                                    font.family: "Google Sans Flex"
                                    font.pixelSize: 13
                                }
                            }

                            MatIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                size: 18
                                icon: "close"
                                color: clearBtn.containsMouse ? win.cText : win.cSubText
                                opacity: searchInput.text.length > 0 ? 1.0 : 0.4
                                MouseArea {
                                    id: clearBtn; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (searchInput.text.length > 0) { searchInput.text = ""; searchInput.forceActiveFocus() }
                                        else { searchInput.text = ""; Variables.launcherOpen = false }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        
    
}
}
}
}
