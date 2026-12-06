import QtQuick
import qs.theme
import qs.services
import qs.components

// Network, volume, battery. Opens the control center.
Rectangle {
    id: root

    property string screenName

    implicitWidth: row.implicitWidth + 16
    implicitHeight: 22
    radius: 5
    color: Panels.controlCenterOpen || mouse.containsMouse ? Theme.surface2 : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 12

        // Only shows up when there is something to read, or DND is on
        Row {
            visible: Notifications.dnd || Notifications.count > 0
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Glyph {
                anchors.verticalCenter: parent.verticalCenter
                text: Notifications.dnd ? Icons.bellOff : Icons.bell
                color: Notifications.dnd ? Theme.textFaint : Theme.accent
                size: 15
            }

            Label {
                visible: !Notifications.dnd
                anchors.verticalCenter: parent.verticalCenter
                text: Notifications.count
                font.pixelSize: 12
                color: Theme.textMuted
            }
        }

        Row {
            visible: Memory.total > 0
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Glyph {
                anchors.verticalCenter: parent.verticalCenter
                text: Icons.memory
                color: Theme.textMuted
                size: 15
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: Memory.label
                font.pixelSize: 12
                color: Theme.textMuted
            }
        }

        Glyph {
            anchors.verticalCenter: parent.verticalCenter
            text: {
                if (Network.wiredConnected)
                    return Icons.ethernet;
                if (!Network.connected)
                    return Icons.wifiOff;
                return Icons.wifi(Network.strength);
            }
            color: Network.connected ? Theme.text : Theme.textFaint
            size: 15
        }

        Glyph {
            anchors.verticalCenter: parent.verticalCenter
            text: Icons.volume(Audio.volume, Audio.muted)
            color: Audio.muted ? Theme.textFaint : Theme.text
            size: 15
        }

        Row {
            visible: Battery.available
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Glyph {
                anchors.verticalCenter: parent.verticalCenter
                text: Icons.battery(Battery.percentage, Battery.charging)
                color: Battery.low ? Theme.danger : (Battery.charging ? Theme.sage : Theme.text)
                size: 15
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(Battery.percentage * 100)
                font.pixelSize: 12
                color: Battery.low ? Theme.danger : Theme.textMuted
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Panels.toggleControlCenter(root.screenName)
        onWheel: wheel => Audio.step(wheel.angleDelta.y > 0 ? 0.05 : -0.05)
    }
}
