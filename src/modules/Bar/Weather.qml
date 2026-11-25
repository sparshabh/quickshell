import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Shapes
import "../../matugen"

Row {
    id: root

    readonly property string apiKey: "2f928bf9ae71b23bc5fb8b87a7a9eeb1"
    readonly property string lat: "27.61"
    readonly property string lon: "84.56"
    readonly property string units: "metric"

    property string temperature: "--°C"
    property string condition: "Clouds"
    property int weatherId: 802

    readonly property color sunColor: "#FBBF24"
    readonly property color cloudColor: "#E2E8F0"
    readonly property color stormCloudColor: "#94A3B8"
    readonly property color rainColor: "#38BDF8"
    readonly property color snowColor: "#7DD3FC"
    readonly property color boltColor: "#FACC15"

    spacing: 5

    Process {
        id: owmProc
        command: [
            "sh", "-c",
            "KEY='" + root.apiKey + "'; " +
            "[ -z \"$KEY\" ] || [ \"$KEY\" = \"YOUR_OPENWEATHER_API_KEY\" ] && exit 1; " +
            "curl -s --max-time 8 \"https://" + "api.openweathermap.org" + "/data/2.5/weather?lat=" + root.lat + "&lon=" + root.lon + "&units=" + root.units + "&appid=$KEY\""
        ]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                const raw = this.text.trim()
                if (!raw.startsWith("{")) return
                try {
                    const json = JSON.parse(raw)
                    if (json.main && typeof json.main.temp === "number") {
                        root.temperature = json.main.temp.toFixed(1) + (root.units === "imperial" ? "°F" : "°C")
                    }
                    if (json.weather && json.weather.length > 0) {
                        root.condition = json.weather.at(0).main ?? "Clouds"
                        root.weatherId = json.weather.at(0).id ?? 802
                    }
                } catch (e) {}
            }
        }
    }

    Timer {
        interval: 600000
        running: true
        repeat: true
        onTriggered: owmProc.running = true
    }

    readonly property bool isClear: weatherId === 800
    readonly property bool isPartlyCloudy: weatherId === 801 || weatherId === 802
    readonly property bool isRain: (weatherId >= 300 && weatherId < 600)
    readonly property bool isSnow: (weatherId >= 600 && weatherId < 700)
    readonly property bool isThunder: (weatherId >= 200 && weatherId < 300)
    readonly property bool isMist: (weatherId >= 700 && weatherId < 800)
    readonly property bool isCloudy: (!isClear && !isPartlyCloudy && !isRain && !isSnow && !isThunder && !isMist)

    Item {
        width: 26
        height: 20
        anchors.verticalCenter: parent.verticalCenter

        // 1. SUNNY
        Item {
            anchors.fill: parent
            visible: root.isClear
            Rectangle { width: 11; height: 11; radius: 5.5; anchors.centerIn: parent; color: root.sunColor }
            Repeater {
                model: 8
                delegate: Rectangle {
                    required property int index
                    width: 2; height: 3.5; radius: 1; color: root.sunColor; anchors.centerIn: parent
                    transform: [ Translate { y: -8.5 }, Rotation { angle: index * 45; origin.x: 1; origin.y: 1.75 } ]
                }
            }
        }

        // 2. PARTLY CLOUDY
        Item {
            anchors.fill: parent
            visible: root.isPartlyCloudy
            Rectangle { width: 9; height: 9; radius: 4.5; x: 14; y: 2; color: root.sunColor }
            Shape {
                width: 24; height: 18; x: 0; y: 2; preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: root.cloudColor; strokeColor: "transparent"; strokeWidth: 0
                    startX: 5; startY: 16
                    PathLine { x: 19; y: 16 }
                    PathArc { x: 19.5; y: 8.5; radiusX: 3.8; radiusY: 3.8; direction: PathArc.Counterclockwise }
                    PathArc { x: 9.2; y: 7.5; radiusX: 5.5; radiusY: 5.5; direction: PathArc.Counterclockwise }
                    PathArc { x: 5; y: 16; radiusX: 4.3; radiusY: 4.3; direction: PathArc.Counterclockwise }
                }
            }
        }

        // 3. CLOUDY
        Shape {
            anchors.centerIn: parent; width: 24; height: 18; visible: root.isCloudy; preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: root.cloudColor; strokeColor: "transparent"; strokeWidth: 0
                startX: 5; startY: 16
                PathLine { x: 19; y: 16 }
                PathArc { x: 19.5; y: 8.5; radiusX: 3.8; radiusY: 3.8; direction: PathArc.Counterclockwise }
                PathArc { x: 9.2; y: 7.5; radiusX: 5.5; radiusY: 5.5; direction: PathArc.Counterclockwise }
                PathArc { x: 5; y: 16; radiusX: 4.3; radiusY: 4.3; direction: PathArc.Counterclockwise }
            }
        }

        // 4. RAIN
        Item {
            anchors.fill: parent; visible: root.isRain
            Shape {
                width: 22; height: 14; anchors.horizontalCenter: parent.horizontalCenter; y: 0; preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: root.cloudColor; strokeColor: "transparent"; strokeWidth: 0
                    startX: 4.5; startY: 13
                    PathLine { x: 17.5; y: 13 }
                    PathArc { x: 18; y: 6.8; radiusX: 3.2; radiusY: 3.2; direction: PathArc.Counterclockwise }
                    PathArc { x: 8.5; y: 6; radiusX: 4.8; radiusY: 4.8; direction: PathArc.Counterclockwise }
                    PathArc { x: 4.5; y: 13; radiusX: 3.6; radiusY: 3.6; direction: PathArc.Counterclockwise }
                }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter; y: 14; spacing: 4
                Repeater { model: 3; delegate: Rectangle { width: 2; height: 4.5; radius: 1; rotation: 18; color: root.rainColor } }
            }
        }

        // 5. SNOW
        Item {
            anchors.fill: parent; visible: root.isSnow
            Shape {
                width: 22; height: 14; anchors.horizontalCenter: parent.horizontalCenter; y: 0; preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: root.cloudColor; strokeColor: "transparent"; strokeWidth: 0
                    startX: 4.5; startY: 13
                    PathLine { x: 17.5; y: 13 }
                    PathArc { x: 18; y: 6.8; radiusX: 3.2; radiusY: 3.2; direction: PathArc.Counterclockwise }
                    PathArc { x: 8.5; y: 6; radiusX: 4.8; radiusY: 4.8; direction: PathArc.Counterclockwise }
                    PathArc { x: 4.5; y: 13; radiusX: 3.6; radiusY: 3.6; direction: PathArc.Counterclockwise }
                }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter; y: 15; spacing: 4
                Repeater { model: 3; delegate: Rectangle { width: 3; height: 3; radius: 1.5; color: root.snowColor } }
            }
        }

        // 6. THUNDERSTORM
        Item {
            anchors.fill: parent; visible: root.isThunder
            Shape {
                width: 22; height: 14; anchors.horizontalCenter: parent.horizontalCenter; y: 0; preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: root.stormCloudColor; strokeColor: "transparent"; strokeWidth: 0
                    startX: 4.5; startY: 13
                    PathLine { x: 17.5; y: 13 }
                    PathArc { x: 18; y: 6.8; radiusX: 3.2; radiusY: 3.2; direction: PathArc.Counterclockwise }
                    PathArc { x: 8.5; y: 6; radiusX: 4.8; radiusY: 4.8; direction: PathArc.Counterclockwise }
                    PathArc { x: 4.5; y: 13; radiusX: 3.6; radiusY: 3.6; direction: PathArc.Counterclockwise }
                }
            }
            Shape {
                width: 10; height: 10; anchors.horizontalCenter: parent.horizontalCenter; y: 11; preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: root.boltColor; strokeColor: "transparent"; strokeWidth: 0
                    startX: 5; startY: 0
                    PathLine { x: 2; y: 5 }
                    PathLine { x: 5; y: 5 }
                    PathLine { x: 3.5; y: 10 }
                    PathLine { x: 8; y: 4 }
                    PathLine { x: 5; y: 4 }
                    PathLine { x: 5; y: 0 }
                }
            }
        }

        // 7. MIST
        Column {
            anchors.centerIn: parent; spacing: 3; visible: root.isMist
            Rectangle { width: 18; height: 2.2; radius: 1.1; color: root.stormCloudColor }
            Rectangle { width: 22; height: 2.2; radius: 1.1; color: root.stormCloudColor; x: 2 }
            Rectangle { width: 16; height: 2.2; radius: 1.1; color: root.stormCloudColor; x: 1 }
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.temperature
        color: Colors.on_surface ?? Colors.md3?.on_surface ?? "#ffffff"
        font.family: "Google Sans Flex"
        font.pixelSize: 14
        font.weight: Font.DemiBold
    }
}
