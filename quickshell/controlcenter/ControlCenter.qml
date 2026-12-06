import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

PanelWindow {
    id: win

    required property var modelData
    readonly property bool open: Panels.controlCenterOpen && Panels.isScreen(modelData)

    screen: modelData
    visible: open || panel.opacity > 0
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "qs-controlcenter"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onOpenChanged: {
        if (open) {
            Brightness.refresh(false);
            calendar.reset();
            panel.forceActiveFocus();
        }
    }

    // Click outside closes
    MouseArea {
        anchors.fill: parent
        onClicked: Panels.closeAll()
    }

    Rectangle {
        id: panel

        width: 340
        height: content.implicitHeight + 32
        x: win.width - width - Theme.gap
        y: win.height - Theme.barHeight - Theme.gap - height
        radius: Theme.radius
        color: Theme.bg
        border.color: Theme.border

        opacity: win.open ? 1 : 0
        transform: Translate {
            y: win.open ? 0 : 10
            Behavior on y {
                NumberAnimation {
                    duration: Theme.anim
                    easing.type: Easing.OutCubic
                }
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.anim
                easing.type: Easing.OutCubic
            }
        }

        focus: true
        Keys.onEscapePressed: Panels.closeAll()

        // Swallow clicks so they don't reach the backdrop
        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            id: content

            anchors.fill: parent
            anchors.margins: 16
            spacing: 14

            // Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Column {
                    Layout.fillWidth: true
                    spacing: 2

                    Label {
                        text: Time.time
                        font.pixelSize: 26
                        font.weight: Font.DemiBold
                    }
                    Label {
                        text: Time.longDate
                        color: Theme.textMuted
                    }
                }

                Column {
                    visible: Battery.available
                    Layout.alignment: Qt.AlignRight | Qt.AlignBottom
                    spacing: 2

                    Row {
                        anchors.right: parent.right
                        spacing: 4

                        Glyph {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Icons.battery(Battery.percentage, Battery.charging)
                            color: Battery.low ? Theme.danger : (Battery.charging ? Theme.sage : Theme.text)
                        }
                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Math.round(Battery.percentage * 100) + "%"
                            font.pixelSize: Theme.fontLarge
                        }
                    }
                    Label {
                        anchors.right: parent.right
                        text: Battery.status
                        font.pixelSize: Theme.fontSmall
                        color: Theme.textFaint
                    }
                }
            }

            // Sliders
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                ValueSlider {
                    Layout.fillWidth: true
                    icon: Icons.volume(Audio.volume, Audio.muted)
                    value: Audio.muted ? 0 : Audio.volume
                    onMoved: v => Audio.setVolume(v)
                    onIconClicked: Audio.toggleMute()
                }

                ValueSlider {
                    Layout.fillWidth: true
                    visible: Brightness.available
                    icon: Icons.brightness
                    value: Brightness.value
                    onMoved: v => Brightness.set(v)
                }
            }

            // Toggles
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 8
                rowSpacing: 8

                Tile {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    icon: Network.wifiEnabled ? Icons.wifi(Network.activeWifi ? Network.strength : 1) : Icons.wifiOff
                    label: "Wi-Fi"
                    sublabel: {
                        if (!Network.wifiEnabled)
                            return "Off";
                        return Network.activeWifi?.name ?? "Not connected";
                    }
                    active: Network.wifiEnabled
                    onClicked: Network.setWifi(!Network.wifiEnabled)
                }

                Tile {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    icon: Audio.micMuted ? Icons.micOff : Icons.mic
                    label: "Microphone"
                    sublabel: Audio.micMuted ? "Muted" : "On"
                    active: !Audio.micMuted
                    onClicked: Audio.toggleMic()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.border
            }

            // Notifications
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Label {
                        Layout.fillWidth: true
                        text: Notifications.count > 0 ? "Notifications (" + Notifications.count + ")" : "Notifications"
                        font.weight: Font.Medium
                    }

                    IconButton {
                        size: 24
                        icon: Notifications.dnd ? Icons.bellOff : Icons.bell
                        iconColor: Notifications.dnd ? Theme.accent : Theme.textMuted
                        onClicked: Notifications.toggleDnd()
                    }

                    IconButton {
                        visible: Notifications.count > 0
                        size: 24
                        icon: Icons.clearAll
                        iconColor: Theme.textMuted
                        onClicked: Notifications.clear()
                    }
                }

                Label {
                    visible: Notifications.count === 0
                    Layout.fillWidth: true
                    text: Notifications.dnd ? "Do not disturb is on" : "Nothing new"
                    font.pixelSize: Theme.fontSmall
                    color: Theme.textFaint
                }

                Flickable {
                    visible: Notifications.count > 0
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(list.implicitHeight, 240)
                    contentHeight: list.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: list
                        width: parent.width
                        spacing: 6

                        Repeater {
                            model: Notifications.history

                            delegate: NotificationCard {
                                required property var modelData
                                width: list.width
                                notif: modelData
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.border
            }

            Calendar {
                id: calendar
                Layout.fillWidth: true
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.border
            }

            // Session
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                PowerButton {
                    Layout.fillWidth: true
                    icon: Icons.lock
                    label: "Lock"
                    command: ["swaylock", "-f", "-c", "15120f"]
                }
                PowerButton {
                    Layout.fillWidth: true
                    icon: Icons.suspend
                    label: "Sleep"
                    command: ["systemctl", "suspend"]
                }
                PowerButton {
                    Layout.fillWidth: true
                    icon: Icons.reboot
                    label: "Restart"
                    command: ["systemctl", "reboot"]
                    confirm: true
                }
                PowerButton {
                    Layout.fillWidth: true
                    icon: Icons.power
                    label: "Shut down"
                    command: ["systemctl", "poweroff"]
                    confirm: true
                }
            }
        }
    }
}
