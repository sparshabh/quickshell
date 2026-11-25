import Quickshell
import Quickshell.Hyprland
import QtQuick
import "../../matugen"

Item {
    id: mod

    readonly property int activeWorkspace: Hyprland.focusedWorkspace?.id ?? 1

    readonly property var appAliases: ({
        "google-chrome": "Google Chrome",
        "chromium": "Chromium",
        "firefox": "Firefox",
        "zen": "Zen Browser",
        "kitty": "Kitty",
        "alacritty": "Alacritty",
        "foot": "Foot",
        "org.wezfurlong.wezterm": "WezTerm",
        "code": "VS Code",
        "code-url-handler": "VS Code",
        "org.gnome.nautilus": "Files",
        "thunar": "Thunar",
        "discord": "Discord",
        "vesktop": "Vesktop",
        "spotify": "Spotify"
    })

    readonly property string rawAppId: {
        const win = Hyprland.activeToplevel
        const focusedWsId = Hyprland.focusedWorkspace?.id
        if (!win || !win.activated || win.workspace?.id !== focusedWsId) return ""
        return (win.wayland?.appId ?? win.lastIpcObject?.class ?? "").trim()
    }

    readonly property string activeAppName: {
        if (rawAppId.length === 0) return "Desktop"
        const lower = rawAppId.toLowerCase()
        if (appAliases[lower]) return appAliases[lower]
        const base = rawAppId.includes(".") ? rawAppId.split(".").pop() : rawAppId
        return base.replace(/[-_]+/g, " ").replace(/\b\w/g, c => c.toUpperCase())
    }

    readonly property string appIconSource: {
        if (rawAppId.length === 0) return ""
        const entry = DesktopEntries.byId(rawAppId) ?? DesktopEntries.heuristicLookup(rawAppId)
        const iconName = entry?.icon ?? rawAppId.toLowerCase()
        return Quickshell.iconPath(iconName, true) ?? ""
    }

    implicitHeight: 34
    implicitWidth: row.implicitWidth
    height: implicitHeight
    width: implicitWidth

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Item {
            width: 24
            height: 24
            anchors.verticalCenter: parent.verticalCenter

            Image {
                id: appImg
                anchors.centerIn: parent
                width: 22
                height: 22
                source: mod.appIconSource
                sourceSize: Qt.size(22, 22)
                smooth: true
                visible: mod.appIconSource.length > 0 && status === Image.Ready
            }

            MatIcon {
                anchors.centerIn: parent
                visible: !appImg.visible
                size: 20
                icon: mod.rawAppId.length > 0 ? "web_asset" : "desktop_windows"
                color: Colors.primary ?? Colors.md3?.primary ?? "#ffffff"
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0

            Text {
                text: mod.activeAppName
                color: Colors.on_surface ?? Colors.md3?.on_surface ?? "#ffffff"
                font.family: "Google Sans Flex"
                font.pixelSize: 12
                font.weight: Font.DemiBold
                maximumLineCount: 1
            }

            Text {
                text: "Workspace " + mod.activeWorkspace
                color: Colors.on_surface_variant ?? Colors.md3?.on_surface_variant ?? "#aaaaaa"
                font.family: "Google Sans Flex"
                font.pixelSize: 10
                font.weight: Font.DemiBold
                maximumLineCount: 1
            }
        }
    }
}
