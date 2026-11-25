import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Shapes
import "../matugen"
import ".."

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: borderWin

        required property var modelData
        screen: modelData
        readonly property bool isActiveScreen: modelData.name === (Quickshell.Hyprland?.focusedMonitor?.name ?? modelData.name)

        anchors { top: true; bottom: true; left: true; right: true }
        mask: Region {}
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "quickshell-border"

        PanelWindow {
            screen: borderWin.modelData
            anchors { top: true; left: true; right: true }
            implicitHeight: Variables.topExclusiveZone
            exclusiveZone: Variables.topExclusiveZone
            mask: Region {}
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Background
        }
        PanelWindow {
            screen: borderWin.modelData
            anchors { bottom: true; left: true; right: true }
            implicitHeight: Variables.bottomExclusiveZone
            exclusiveZone: Variables.bottomExclusiveZone
            mask: Region {}
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Background
        }
        PanelWindow {
            screen: borderWin.modelData
            anchors { left: true; top: true; bottom: true }
            implicitWidth: Variables.leftExclusiveZone
            exclusiveZone: Variables.leftExclusiveZone
            mask: Region {}
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Background
        }
        PanelWindow {
            screen: borderWin.modelData
            anchors { right: true; top: true; bottom: true }
            implicitWidth: Variables.rightExclusiveZone
            exclusiveZone: Variables.rightExclusiveZone
            mask: Region {}
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Background
        }

        Shape {
            id: frameShape
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            // The frame is the first element in the startup sequence.
            opacity: 0
            Component.onCompleted: opacity = 1
            Behavior on opacity {
                NumberAnimation {
                    duration: 520
                    easing.type: Easing.OutCubic
                }
            }

            ShapePath {
                id: framePath
                fillColor: Colors.surface ?? Colors.md3?.surface ?? "#1a1a1a"
                strokeColor: Colors.outline_variant ?? Colors.md3?.outline_variant ?? "#444444"
                strokeWidth: 1
                fillRule: ShapePath.OddEvenFill

                readonly property real w: borderWin.width
                readonly property real h: borderWin.height
                readonly property real t: Variables.borderThickness
                readonly property real topY: Variables.topBarHeight
                readonly property real r: Variables.cornerRadius
                readonly property real lh: borderWin.isActiveScreen ? Variables.launcherHeight : 0
                readonly property real lw: 560
                readonly property real lx1: (w - lw) / 2
                readonly property real lx2: (w + lw) / 2
                readonly property real er: Math.min(r, lh / 2)
                readonly property real botY: h - t

                // Outer screen perimeter
                startX: 0; startY: 0
                PathLine { x: framePath.w; y: 0 }
                PathLine { x: framePath.w; y: framePath.h }
                PathLine { x: 0; y: framePath.h }
                PathLine { x: 0; y: 0 }

                // Inner cutout: Top-Left -> Bottom-Left
                PathMove { x: framePath.t + framePath.r; y: framePath.topY }
                PathArc { x: framePath.t; y: framePath.topY + framePath.r; radiusX: framePath.r; radiusY: framePath.r; direction: PathArc.Counterclockwise }
                PathLine { x: framePath.t; y: framePath.botY - framePath.r }
                PathArc { x: framePath.t + framePath.r; y: framePath.botY; radiusX: framePath.r; radiusY: framePath.r; direction: PathArc.Counterclockwise }

                // Bottom edge -> Morphs smoothly upward around the Launcher when lh > 0
                PathLine { x: framePath.lh > 0 ? (framePath.lx1 - framePath.er) : (framePath.w - framePath.t - framePath.r); y: framePath.botY }
                PathArc {
                    x: framePath.lh > 0 ? framePath.lx1 : (framePath.w - framePath.t - framePath.r)
                    y: framePath.botY - framePath.er
                    radiusX: framePath.er; radiusY: framePath.er; direction: PathArc.Counterclockwise
                }
                PathLine {
                    x: framePath.lh > 0 ? framePath.lx1 : (framePath.w - framePath.t - framePath.r)
                    y: framePath.botY - framePath.lh + framePath.er
                }
                PathArc {
                    x: framePath.lh > 0 ? (framePath.lx1 + framePath.er) : (framePath.w - framePath.t - framePath.r)
                    y: framePath.botY - framePath.lh
                    radiusX: framePath.er; radiusY: framePath.er; direction: PathArc.Clockwise
                }
                PathLine {
                    x: framePath.lh > 0 ? (framePath.lx2 - framePath.er) : (framePath.w - framePath.t - framePath.r)
                    y: framePath.botY - framePath.lh
                }
                PathArc {
                    x: framePath.lh > 0 ? framePath.lx2 : (framePath.w - framePath.t - framePath.r)
                    y: framePath.botY - framePath.lh + framePath.er
                    radiusX: framePath.er; radiusY: framePath.er; direction: PathArc.Clockwise
                }
                PathLine {
                    x: framePath.lh > 0 ? framePath.lx2 : (framePath.w - framePath.t - framePath.r)
                    y: framePath.botY - framePath.er
                }
                PathArc {
                    x: framePath.lh > 0 ? (framePath.lx2 + framePath.er) : (framePath.w - framePath.t - framePath.r)
                    y: framePath.botY
                    radiusX: framePath.er; radiusY: framePath.er; direction: PathArc.Counterclockwise
                }

                // Bottom-Right -> Top-Right -> Close
                PathLine { x: framePath.w - framePath.t - framePath.r; y: framePath.botY }
                PathArc { x: framePath.w - framePath.t; y: framePath.botY - framePath.r; radiusX: framePath.r; radiusY: framePath.r; direction: PathArc.Counterclockwise }
                PathLine { x: framePath.w - framePath.t; y: framePath.topY + framePath.r }
                PathArc { x: framePath.w - framePath.t - framePath.r; y: framePath.topY; radiusX: framePath.r; radiusY: framePath.r; direction: PathArc.Counterclockwise }
                PathLine { x: framePath.t + framePath.r; y: framePath.topY }
            }
        }
    }
}
