import QtQuick
import Quickshell.I3
import qs.theme
import qs.components

Row {
    id: root

    property string screenName

    spacing: 2

    Repeater {
        model: Array.from(I3.workspaces.values).filter(w => !root.screenName || w.monitor?.name === root.screenName).sort((a, b) => a.num - b.num)

        delegate: Rectangle {
            id: ws

            required property var modelData
            readonly property bool focused: modelData.focused

            width: Math.max(focused ? 28 : 20, label.implicitWidth + 12)
            height: 20
            radius: 5
            color: focused ? Theme.accent : (mouse.containsMouse ? Theme.surface2 : "transparent")

            Behavior on width {
                NumberAnimation {
                    duration: Theme.anim
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on color {
                ColorAnimation {
                    duration: Theme.animFast
                }
            }

            Label {
                id: label
                anchors.centerIn: parent
                text: ws.modelData.name
                font.pixelSize: 12
                font.weight: ws.focused ? Font.DemiBold : Font.Normal
                color: {
                    if (ws.focused)
                        return Theme.bg;
                    if (ws.modelData.urgent)
                        return Theme.danger;
                    return ws.modelData.active ? Theme.text : Theme.textFaint;
                }
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: I3.dispatch(`workspace "${ws.modelData.name}"`)
            }
        }
    }
}
