pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick

Singleton {
    id: root

    property bool wifiEnabled: true
    property string activeSsid: ""
    property int wifiStrength: 0
    property var networks: []
    property string statusMessage: ""

    readonly property bool ethernetConnected: ethCarrier.text().trim() === "1"
    readonly property bool wifiConnected: !ethernetConnected && activeSsid.length > 0
    readonly property bool connected: ethernetConnected || wifiConnected

    readonly property string connectionType: ethernetConnected ? "ethernet" : (wifiConnected ? "wifi" : "none")
    readonly property string displayTitle: ethernetConnected ? "Ethernet" : (wifiConnected ? "Wi-Fi" : "Network")
    readonly property string displaySubtitle: ethernetConnected ? "enp5s0" : (wifiConnected ? activeSsid : "Disconnected")

    // Detect a physical Ethernet link on the requested interface.
    // carrier=1 means the enp5s0 link is present; carrier=0 means disconnected.
    FileView {
        id: ethCarrier
        path: "/sys/class/net/enp5s0/carrier"
        preload: true
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: ethCarrier.reload()
    }

    function refresh() {
        ethCarrier.reload()
        scanProc.running = true
    }

    function setWifiEnabled(enabled) {
        wifiEnabled = enabled
        statusMessage = enabled ? "Enabling Wi-Fi..." : "Disabling Wi-Fi..."
        actionProc.cmd = ["nmcli", "radio", "wifi", enabled ? "on" : "off"]
        actionProc.running = true
    }

    function connect(ssid, password) {
        statusMessage = "Connecting to " + ssid + "..."
        if (password && password.length > 0) {
            actionProc.cmd = ["nmcli", "dev", "wifi", "connect", ssid, "password", password]
        } else {
            actionProc.cmd = ["nmcli", "dev", "wifi", "connect", ssid]
        }
        actionProc.running = true
    }

    function disconnect(ssid) {
        statusMessage = "Disconnecting..."
        actionProc.cmd = ["nmcli", "con", "down", "id", ssid]
        actionProc.running = true
    }

    // Event-driven NetworkManager monitor (fires immediately on link/wifi changes)
    Process {
        id: monitorProc
        command: ["nmcli", "monitor"]
        running: true
        stdout: SplitParser {
            onRead: root.refresh()
        }
    }

    Process {
        id: scanProc
        command: [
            "sh", "-c",
            "echo RADIO:$(nmcli radio wifi 2>/dev/null | tr -d ' '); " +
            "nmcli -t -f ACTIVE,SIGNAL,SECURITY,SSID dev wifi list 2>/dev/null | awk -F: 'NF>=4 && $4!=\"\" && !seen[$4]++ {print $1\"|\"$2\"|\"$3\"|\"$4}'"
        ]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n")
                const list = []
                let foundActive = ""
                let foundSig = 0

                for (let i = 0; i < lines.length; i++) {
                    const line = lines.at(i).trim()
                    if (line.startsWith("RADIO:")) {
                        root.wifiEnabled = (line.substring(6) === "enabled")
                    } else if (line.includes("|")) {
                        const parts = line.split("|")
                        if (parts.length >= 4) {
                            const isAct = (parts.at(0) === "yes")
                            const sig = parseInt(parts.at(1), 10) || 0
                            const ssid = parts.slice(3).join(":")
                            if (isAct) {
                                foundActive = ssid
                                foundSig = sig
                            }
                            list.push({
                                active: isAct,
                                signal: sig,
                                secure: parts.at(2).length > 0 && parts.at(2) !== "--",
                                ssid: ssid
                            })
                        }
                    }
                }
                list.sort((a, b) => (b.active - a.active) || (b.signal - a.signal))
                root.activeSsid = foundActive
                root.wifiStrength = foundSig
                root.networks = list
            }
        }
    }

    Process {
        id: actionProc
        property var cmd: ["true"]
        command: cmd
        onExited: {
            root.statusMessage = ""
            root.refresh()
        }
    }
}
