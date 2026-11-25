import QtQuick

Text {
    id: iconText

    property string icon: ""
    property int size: 18
    property real fill: 1

    text: iconText.icon
    font.family: "Material Symbols Rounded"
    font.styleName: "Medium"
    font.pixelSize: iconText.size
    font.preferShaping: true
    font.variableAxes: ({
        "FILL": iconText.fill,
        "GRAD": 0,
        "opsz": 24,
        "wght": 500
    })
    renderType: Text.NativeRendering
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter
}
