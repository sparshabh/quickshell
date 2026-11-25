pragma Singleton
import Quickshell
import Quickshell.Bluetooth
import QtQuick

Singleton {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
        ?? ((Bluetooth.adapters?.values?.length ?? 0) > 0 ? Bluetooth.adapters.values.at(0) : null)

    readonly property bool powered: adapter !== null && adapter.enabled
    readonly property var devices: Bluetooth.devices

    property string connectedDeviceName: ""
    readonly property bool hasConnectedDevice: connectedDeviceName.length > 0
    readonly property string displaySubtitle: {
        if (!powered) return "Off"
        return hasConnectedDevice ? connectedDeviceName : "No Connected Device"
    }

    function updateConnectedName() {
        const list = Bluetooth.devices?.values ?? []
        const names = []
        for (let i = 0; i < list.length; i++) {
            const d = list.at(i)
            if (d && d.connected) {
                const label = (d.name || d.deviceName || d.address || "").trim()
                if (label.length > 0) names.push(label)
            }
        }
        root.connectedDeviceName = names.join(", ")
    }

    function refresh() {
        updateConnectedName()
    }

    function setPowered(enabled) {
        if (adapter) {
            adapter.enabled = enabled
            adapter.discovering = enabled
        }
    }

    function setDiscovering(active) {
        if (adapter && adapter.enabled) {
            adapter.discovering = active
        }
    }

    // Reactive watcher on every BluetoothDevice's .connected property
    Instantiator {
        model: Bluetooth.devices
        delegate: QtObject {
            required property BluetoothDevice modelData
            readonly property bool conn: modelData.connected
            onConnChanged: root.updateConnectedName()
            Component.onCompleted: root.updateConnectedName()
        }
        onObjectRemoved: root.updateConnectedName()
    }
}
