import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

// Small pill above the bar for volume, brightness and do not disturb changes
Scope {
    id: root

    property string kind: "volume"
    property bool shown: false
    property bool ready: false

    readonly property bool isDnd: kind === "dnd"
    readonly property real value: kind === "volume" ? (Audio.muted ? 0 : Audio.volume) : Brightness.value
    readonly property string icon: {
        if (isDnd)
            return Notifications.dnd ? Icons.bellOff : Icons.bell;
        return kind === "volume" ? Icons.volume(Audio.volume, Audio.muted) : Icons.brightness;
    }

    function show(k) {
        // Skip startup noise, and the control center already shows sliders
        if (!ready || Panels.controlCenterOpen)
            return;
        kind = k;
        shown = true;
        hideTimer.restart();
    }

    Timer {
        interval: 1500
        running: true
        onTriggered: root.ready = true
    }

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: root.shown = false
    }

    Connections {
        target: Audio
        function onVolumeChanged() {
            root.show("volume");
        }
        function onMutedChanged() {
            root.show("volume");
        }
    }

    Connections {
        target: Brightness
        function onOsdRequested() {
            root.show("brightness");
        }
    }

    Connections {
        target: Notifications
        function onDndChanged() {
            root.show("dnd");
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property var modelData

            screen: modelData
            visible: root.shown || pill.opacity > 0
            anchors.bottom: true
            margins.bottom: Theme.barHeight + Theme.gap
            implicitWidth: pill.width
            implicitHeight: pill.height
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "qs-osd"
            WlrLayershell.layer: WlrLayer.Overlay

            // Click-through
            mask: Region {}

            Rectangle {
                id: pill

                width: 220
                height: 40
                radius: Theme.radius
                color: Theme.bg
                border.color: Theme.border

                opacity: root.shown ? 1 : 0
                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.anim
                        easing.type: Easing.OutCubic
                    }
                }

                Glyph {
                    id: osdIcon
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.icon
                    color: Theme.accent
                    size: 17
                }

                Label {
                    visible: root.isDnd
                    anchors.left: osdIcon.right
                    anchors.leftMargin: 12
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: Notifications.dnd ? "Do not disturb on" : "Do not disturb off"
                    font.pixelSize: 12
                    color: Theme.textMuted
                }

                Rectangle {
                    id: track
                    visible: !root.isDnd
                    anchors.left: osdIcon.right
                    anchors.leftMargin: 12
                    anchors.right: percent.left
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    height: 6
                    radius: 3
                    color: Theme.surface2

                    Rectangle {
                        height: parent.height
                        width: parent.width * Math.max(0, Math.min(1, root.value))
                        radius: 3
                        color: Theme.accent

                        Behavior on width {
                            NumberAnimation {
                                duration: Theme.animFast
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }

                Label {
                    id: percent
                    visible: !root.isDnd
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    horizontalAlignment: Text.AlignRight
                    text: Math.round(root.value * 100)
                    font.pixelSize: 12
                    color: Theme.textMuted
                }
            }
        }
    }
}
