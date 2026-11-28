import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

PanelWindow {
    id: bar

    required property var modelData

    screen: modelData
    anchors {
        bottom: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    exclusiveZone: implicitHeight
    color: Theme.bg
    WlrLayershell.namespace: "qs-bar"

    Item {
        id: body

        anchors.fill: parent

        // Top edge line
        Rectangle {
            width: parent.width
            height: 1
            color: Theme.border
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 2
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                icon: Icons.apps
                iconColor: Panels.launcherOpen ? Theme.accent : Theme.textMuted
                size: 22
                radius: 5
                onClicked: Panels.toggleLauncher(bar.modelData.name)
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: 14
                color: Theme.border
            }

            Workspaces {
                anchors.verticalCenter: parent.verticalCenter
                screenName: bar.modelData.name
            }
        }

        Clock {
            anchors.centerIn: parent
        }

        StatusArea {
            anchors.right: parent.right
            anchors.rightMargin: 2
            anchors.verticalCenter: parent.verticalCenter
            screenName: bar.modelData.name
        }
    }
}
