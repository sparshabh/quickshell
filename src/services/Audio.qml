pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property real volume: 0.5
    property bool muted: false
    readonly property int percentage: Math.round(volume * 100)

    function refresh() {
        volProc.running = true
    }

    function setVolume(ratio) {
        const clamped = Math.min(1.0, Math.max(0.0, ratio))
        volume = clamped
        muted = false
        Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", Math.round(clamped * 100) + "%"])
    }

    function stepVolume(delta) {
        if (delta > 0) {
            Quickshell.execDetached(["wpctl", "set-volume", "-l", "1.0", "@DEFAULT_AUDIO_SINK@", Math.abs(delta) + "%+"])
        } else {
            Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", Math.abs(delta) + "%-"])
        }
        refresh()
    }

    function toggleMute() {
        muted = !muted
        Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"])
    }

    // Event-driven PipeWire/PulseAudio sink listener
    Process {
        id: audioMonitor
        command: ["pactl", "subscribe"]
        running: true
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("sink") || line.includes("server")) {
                    root.refresh()
                }
            }
        }
    }

    Process {
        id: volProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const raw = this.text.trim()
                if (raw.length === 0) return
                root.muted = raw.includes("MUTED")
                const m = raw.match(/([0-9]+\.[0-9]+)/)
                if (m) {
                    root.volume = Math.min(1.0, Math.max(0.0, parseFloat(m[1])))
                }
            }
        }
    }
}
