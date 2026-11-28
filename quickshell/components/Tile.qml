import QtQuick
import qs.theme

Rectangle {
    id: root

    property string icon
    property string label
    property string sublabel
    property bool active: false

    signal clicked

    implicitHeight: 54
    radius: Theme.radiusSm
    color: active ? Theme.accent : (mouse.containsMouse ? Theme.surface2 : Theme.surface)
    border.color: active ? Theme.accent : Theme.border

    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Glyph {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            size: 18
            color: root.active ? Theme.bg : Theme.text
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 28
            spacing: 1

            Label {
                width: parent.width
                text: root.label
                font.weight: Font.Medium
                color: root.active ? Theme.bg : Theme.text
            }

            Label {
                width: parent.width
                text: root.sublabel
                font.pixelSize: Theme.fontSmall
                color: root.active ? Theme.bg : Theme.textMuted
                opacity: root.active ? 0.75 : 1
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
