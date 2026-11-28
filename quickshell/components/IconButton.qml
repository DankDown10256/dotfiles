import QtQuick
import qs.theme

Rectangle {
    id: root

    property string icon
    property color iconColor: Theme.text
    property int size: 28

    signal clicked

    implicitWidth: size
    implicitHeight: size
    radius: Theme.radiusSm
    color: mouse.containsMouse ? Theme.surface2 : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }

    Glyph {
        anchors.centerIn: parent
        text: root.icon
        color: root.iconColor
        size: Math.round(root.size * 0.55)
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
