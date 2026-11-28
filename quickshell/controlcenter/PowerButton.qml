import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.components

// When confirm is set, the first click arms the button and the second one runs it
Rectangle {
    id: root

    property string icon
    property string label
    property var command: []
    property bool confirm: false
    property bool armed: false

    implicitHeight: 56
    radius: Theme.radiusSm
    color: armed ? Theme.danger : (mouse.containsMouse ? Theme.surface2 : Theme.surface)
    border.color: armed ? Theme.danger : Theme.border

    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 4

        Glyph {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.icon
            size: 17
            color: root.armed ? Theme.bg : Theme.text
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.armed ? "Sure?" : root.label
            font.pixelSize: Theme.fontSmall
            color: root.armed ? Theme.bg : Theme.textMuted
        }
    }

    Timer {
        id: disarm
        interval: 3000
        onTriggered: root.armed = false
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.confirm && !root.armed) {
                root.armed = true;
                disarm.restart();
                return;
            }
            root.armed = false;
            Panels.closeAll();
            Quickshell.execDetached(root.command);
        }
    }
}
