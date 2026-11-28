import QtQuick
import qs.theme

// Track with a filled part. The icon block on the left is always filled,
// clicking it triggers iconClicked (mute, etc).
Item {
    id: root

    property real value: 0
    property string icon

    signal moved(real v)
    signal iconClicked

    implicitHeight: 36

    function valueAt(x) {
        const span = width - height;
        return Math.max(0, Math.min(1, (x - height / 2) / span));
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusSm
        color: Theme.surface
        border.color: Theme.border
    }

    Rectangle {
        id: fill
        height: parent.height
        width: root.height + (root.width - root.height) * Math.max(0, Math.min(1, root.value))
        radius: Theme.radiusSm
        color: Theme.accent

        Behavior on width {
            enabled: !drag.pressed
            NumberAnimation {
                duration: Theme.animFast
                easing.type: Easing.OutCubic
            }
        }
    }

    Label {
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        text: Math.round(root.value * 100)
        font.pixelSize: Theme.fontSmall
        color: fill.width > root.width - 36 ? Theme.bg : Theme.textMuted
    }

    MouseArea {
        id: drag
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => root.moved(root.valueAt(mouse.x))
        onPositionChanged: mouse => {
            if (pressed)
                root.moved(root.valueAt(mouse.x));
        }
        onWheel: wheel => root.moved(Math.max(0, Math.min(1, root.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))))
    }

    // Icon block sits above the drag area so it can be clicked on its own
    MouseArea {
        width: root.height
        height: root.height
        cursorShape: Qt.PointingHandCursor
        onClicked: root.iconClicked()

        Glyph {
            anchors.centerIn: parent
            text: root.icon
            color: Theme.bg
            size: 17
        }
    }
}
