import Quickshell
import Quickshell.Services.Mpris
import QtQuick
import Qt5Compat.GraphicalEffects
import "../../matugen"

Rectangle {
    id: pill

    readonly property var player: {
        const list = Mpris.players?.values ?? []
        if (list.length === 0) return null

        for (let i = 0; i < list.length; i++) {
            const p = list.at(i)
            if (p && p.playbackState === MprisPlaybackState.Playing) return p
        }

        for (let i = 0; i < list.length; i++) {
            const p = list.at(i)
            if (p && ((p.trackTitle ?? "").length > 0 || (p.identity ?? "").length > 0)) return p
        }

        return list.at(0)
    }

    readonly property string displayTitle: {
        if (!player) return ""
        const title = (player.trackTitle ?? "").trim()
        if (title.length > 0) return title
        return (player.identity ?? "").trim()
    }

    readonly property bool hasMedia: player !== null && displayTitle.length > 0
    readonly property bool isPlaying: player?.playbackState === MprisPlaybackState.Playing

    function formatTime(secs) {
        if (!secs || isNaN(secs) || secs < 0) return "00:00"
        const total = Math.floor(secs)
        const m = Math.floor(total / 60)
        const s = total % 60
        return (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s
    }

    visible: hasMedia
    implicitHeight: 32
    implicitWidth: hasMedia ? 250 : 0
    height: implicitHeight
    width: implicitWidth
    radius: height / 2
    color: Colors.surface_container_high ?? Colors.md3?.surface_container_high ?? "#2a2a2a"

    Timer {
        interval: 1000
        running: pill.isPlaying
        repeat: true
        onTriggered: {
            if (pill.player) pill.player.positionChanged()
        }
    }

    Item {
        id: artContainer
        width: 24
        height: 24
        anchors {
            left: parent.left
            leftMargin: 4
            verticalCenter: parent.verticalCenter
        }

        Rectangle {
            id: artFallback
            anchors.fill: parent
            radius: 12
            color: Colors.surface_container_highest ?? Colors.md3?.surface_container_highest ?? "#3a3a3a"
            visible: !maskedArt.visible

            Text {
                anchors.centerIn: parent
                text: "\udb80\udf87"
                color: Colors.primary ?? Colors.md3?.primary ?? "#ffffff"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 13
            }
        }

        Image {
            id: coverImg
            anchors.fill: parent
            source: pill.player?.trackArtUrl ?? ""
            fillMode: Image.PreserveAspectCrop
            smooth: true
            visible: false
        }

        Rectangle {
            id: artMask
            anchors.fill: parent
            radius: 12
            visible: false
        }

        OpacityMask {
            id: maskedArt
            anchors.fill: parent
            source: coverImg
            maskSource: artMask
            visible: coverImg.source.toString().length > 0 && coverImg.status === Image.Ready
        }
    }

    Row {
        id: controlsRow
        anchors {
            right: parent.right
            rightMargin: 6
            verticalCenter: parent.verticalCenter
        }
        spacing: 2

        Rectangle {
            width: 22; height: 22; radius: 11
            color: prevHover.containsMouse ? (Colors.surface_container_highest ?? Colors.md3?.surface_container_highest ?? "#3a3a3a") : "transparent"
            Text {
                anchors.centerIn: parent
                text: "\udb81\udcae"
                color: prevHover.containsMouse ? (Colors.primary ?? Colors.md3?.primary ?? "#ffffff") : (Colors.on_surface ?? Colors.md3?.on_surface ?? "#ffffff")
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 13
            }
            MouseArea {
                id: prevHover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: if (pill.player?.canGoPrevious) pill.player.previous()
            }
        }

        Rectangle {
            width: 24; height: 24; radius: 12
            color: playHover.containsMouse ? (Colors.surface_container_highest ?? Colors.md3?.surface_container_highest ?? "#3a3a3a") : "transparent"
            Text {
                anchors.centerIn: parent
                text: pill.isPlaying ? "\udb80\udfe4" : "\udb81\udc0a"
                color: playHover.containsMouse ? (Colors.primary ?? Colors.md3?.primary ?? "#ffffff") : (Colors.on_surface ?? Colors.md3?.on_surface ?? "#ffffff")
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 15
            }
            MouseArea {
                id: playHover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: if (pill.player?.canTogglePlaying) pill.player.togglePlaying()
            }
        }

        Rectangle {
            width: 22; height: 22; radius: 11
            color: nextHover.containsMouse ? (Colors.surface_container_highest ?? Colors.md3?.surface_container_highest ?? "#3a3a3a") : "transparent"
            Text {
                anchors.centerIn: parent
                text: "\udb81\udcad"
                color: nextHover.containsMouse ? (Colors.primary ?? Colors.md3?.primary ?? "#ffffff") : (Colors.on_surface ?? Colors.md3?.on_surface ?? "#ffffff")
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 13
            }
            MouseArea {
                id: nextHover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: if (pill.player?.canGoNext) pill.player.next()
            }
        }
    }

    Column {
        anchors {
            left: artContainer.right
            leftMargin: 8
            right: controlsRow.left
            rightMargin: 6
            verticalCenter: parent.verticalCenter
        }
        spacing: 0

        Text {
            width: parent.width
            text: pill.displayTitle
            color: Colors.on_surface ?? Colors.md3?.on_surface ?? "#ffffff"
            font.family: "Google Sans Flex"
            font.pixelSize: 11
            font.weight: Font.Bold
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        Text {
            width: parent.width
            text: {
                const pos = pill.formatTime(pill.player?.position)
                const len = pill.formatTime(pill.player?.length)
                return (pill.player?.length ?? 0) > 0 ? (pos + " / " + len) : pos
            }
            color: Colors.on_surface_variant ?? Colors.md3?.on_surface_variant ?? "#aaaaaa"
            font.family: "Google Sans Flex"
            font.pixelSize: 9
            font.weight: Font.Medium
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }
}
