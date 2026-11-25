pragma Singleton
import Quickshell
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: root

    property bool dnd: false
    readonly property var list: server.trackedNotifications
    readonly property int count: server.trackedNotifications?.values?.length ?? 0

    NotificationServer {
        id: server
        keepOnReload: true
        onNotification: notif => {
            notif.tracked = true
        }
    }

    function clearAll() {
        const raw = server.trackedNotifications?.values ?? []
        const copy = []
        for (let i = 0; i < raw.length; i++) {
            copy.push(raw.at(i))
        }
        for (let i = 0; i < copy.length; i++) {
            copy.at(i).dismiss()
        }
        Quickshell.execDetached(["sh", "-c", "swaync-client -C 2>/dev/null; makoctl dismiss -a 2>/dev/null"])
    }
}
