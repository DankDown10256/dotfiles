import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.theme
import qs.services

// One notification. Used by the popups and the control center list.
Rectangle {
    id: root

    required property var notif
    // Popups close on their own: the close button only hides them
    property bool popup: false

    signal closeRequested

    readonly property bool critical: notif?.urgency === NotificationUrgency.Critical
    readonly property var buttons: Array.from(notif?.actions ?? []).filter(a => a.identifier !== "default" && a.text)
    readonly property bool hovered: mouse.containsMouse || closeBtn.hovered

    readonly property string imageSource: {
        if (!notif)
            return "";
        if (notif.image)
            return notif.image;
        const icon = notif.appIcon;
        if (!icon)
            return "";
        if (icon.startsWith("/"))
            return "file://" + icon;
        if (icon.includes("://"))
            return icon;
        return Quickshell.iconPath(icon, true);
    }

    implicitHeight: body.implicitHeight + 24
    radius: Theme.radiusSm
    color: popup ? Theme.bg : (mouse.containsMouse ? Theme.surface2 : Theme.surface)
    border.color: critical ? Theme.danger : (popup ? Theme.borderStrong : Theme.border)

    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: event => {
            if (event.button === Qt.MiddleButton)
                root.notif.dismiss();
            else
                Notifications.activate(root.notif);
        }
    }

    Row {
        id: body

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 12
        spacing: 10

        Rectangle {
            id: imageBox
            visible: img.status === Image.Ready
            width: visible ? 36 : 0
            height: 36
            radius: 6
            color: Theme.surface2
            clip: true

            Image {
                id: img
                anchors.fill: parent
                source: root.imageSource
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 72
                sourceSize.height: 72
                asynchronous: true
                smooth: true
            }
        }

        Column {
            width: parent.width - imageBox.width - (imageBox.visible ? parent.spacing : 0)
            spacing: 3

            // App name, time, close
            Item {
                width: parent.width
                height: 18

                Label {
                    anchors.left: parent.left
                    anchors.right: closeBtn.left
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: {
                        const app = root.notif?.appName || "Notification";
                        const time = root.notif ? Notifications.timeOf(root.notif) : "";
                        return time ? app + "  ·  " + time : app;
                    }
                    font.pixelSize: Theme.fontSmall
                    color: root.critical ? Theme.danger : Theme.textFaint
                }

                IconButton {
                    id: closeBtn

                    readonly property bool hovered: hover.hovered

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    size: 18
                    radius: 4
                    icon: Icons.close
                    iconColor: Theme.textMuted
                    opacity: root.hovered ? 1 : 0.5
                    onClicked: root.popup ? root.closeRequested() : root.notif.dismiss()

                    HoverHandler {
                        id: hover
                    }
                }
            }

            Label {
                width: parent.width
                visible: text !== ""
                text: root.notif?.summary ?? ""
                font.weight: Font.Medium
            }

            Text {
                width: parent.width
                visible: text !== ""
                text: root.notif?.body ?? ""
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: root.popup ? 4 : 2
                elide: Text.ElideRight
                color: Theme.textMuted
                linkColor: Theme.accent
                font.family: Theme.font
                font.pixelSize: 12
                onLinkActivated: link => Qt.openUrlExternally(link)
            }

            // Action buttons (Reply, Mark as read...)
            Row {
                visible: root.buttons.length > 0
                topPadding: 4
                spacing: 6

                Repeater {
                    model: root.buttons

                    delegate: Rectangle {
                        required property var modelData

                        implicitWidth: actionLabel.implicitWidth + 18
                        implicitHeight: 24
                        radius: 5
                        color: actionMouse.containsMouse ? Theme.borderStrong : Theme.surface2

                        Label {
                            id: actionLabel
                            anchors.centerIn: parent
                            text: modelData.text
                            font.pixelSize: Theme.fontSmall
                        }

                        MouseArea {
                            id: actionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: modelData.invoke()
                        }
                    }
                }
            }
        }
    }
}
