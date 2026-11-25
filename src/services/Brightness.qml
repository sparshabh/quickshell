pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property real brightness: 1.0
    property string backend: "gamma" // "ddcutil", "backlight", or "gamma"
    readonly property int percentage: Math.round(brightness * 100)

    function refresh() {
        detectProc.running = true
    }

    function setBrightness(ratio) {
        const clamped = Math.min(1.0, Math.max(0.1, ratio))
        brightness = clamped
        const pct = Math.round(clamped * 100)

        if (backend === "ddcutil") {
            setProc.cmd = ["ddcutil", "setvcp", "10", String(pct)]
            setProc.running = true
        } else if (backend === "backlight") {
            Quickshell.execDetached(["brightnessctl", "set", pct + "%"])
        } else {
            // Works on any desktop PC monitor via Hyprland's hyprsunset gamma
            Quickshell.execDetached(["sh", "-c", "pidof hyprsunset >/dev/null || (hyprsunset & sleep 0.1); hyprctl hyprsunset gamma " + pct])
        }
    }

    Process {
        id: detectProc
        command: [
            "sh", "-c",
            "if [ -n \"$(ls -A /sys/class/backlight 2>/dev/null)\" ]; then " +
            "  VAL=$(brightnessctl -m 2>/dev/null | cut -d',' -f4 | tr -d '%'); echo \"backlight|${VAL:-100}\"; " +
            "elif command -v ddcutil >/dev/null && ddcutil detect --brief 2>/dev/null | grep -q 'Display'; then " +
            "  VAL=$(ddcutil getvcp 10 --brief 2>/dev/null | awk '{print $4}'); echo \"ddcutil|${VAL:-100}\"; " +
            "else " +
            "  echo \"gamma|100\"; " +
            "fi"
        ]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const p = this.text.trim().split("|")
                if (p.length >= 2) {
                    root.backend = p.at(0)
                    const val = parseFloat(p.at(1))
                    if (!isNaN(val) && val > 0) {
                        root.brightness = Math.min(1.0, Math.max(0.1, val / 100.0))
                    }
                }
            }
        }
    }

    Process {
        id: setProc
        property var cmd: ["true"]
        command: cmd
    }
}
