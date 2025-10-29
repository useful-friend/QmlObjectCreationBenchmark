import QtQuick

Rectangle {
    id: root

    property real xPos: 0
    property real yPos: 0

    width: 60
    height: 60
    x: xPos
    y: yPos

    color: Qt.rgba(Math.random(), Math.random(), Math.random(), 0.8)
    border.color: Qt.darker(color, 1.5)
    border.width: 2
    radius: 8

    Rectangle {
        anchors.centerIn: parent
        width: parent.width * 0.6
        height: parent.height * 0.6
        color: Qt.lighter(parent.color, 1.3)
        radius: 4
    }

    Text {
        anchors.centerIn: parent
        text: "●"
        font.pixelSize: 20
        color: "white"
    }

    NumberAnimation on rotation {
        from: 0
        to: 360
        duration: 2000
        loops: Animation.Infinite
    }
}
