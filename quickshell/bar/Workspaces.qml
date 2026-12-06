import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Hyprland
import qs.theme
import qs.components

Row {
    id: root

    property string screenName

    readonly property bool isHyprland: !!Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")

    // Special workspaces (scratchpads) are hidden on Hyprland
    readonly property var workspaces: isHyprland
        ? Array.from(Hyprland.workspaces.values).filter(w => !w.name.startsWith("special:")).sort((a, b) => a.id - b.id)
        : Array.from(I3.workspaces.values).sort((a, b) => a.num - b.num)

    function activate(ws) {
        if (isHyprland)
            Hyprland.dispatch(ws.id > 0 ? `workspace ${ws.id}` : `workspace name:${ws.name}`);
        else
            I3.dispatch(`workspace "${ws.name}"`);
    }

    spacing: 2

    Repeater {
        model: root.workspaces.filter(w => !root.screenName || w.monitor?.name === root.screenName)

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
                onClicked: root.activate(ws.modelData)
            }
        }
    }
}
