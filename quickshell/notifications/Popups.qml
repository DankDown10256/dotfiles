import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.theme
import qs.services
import qs.components

// Notification popups, stacked above the bar on the right, newest at the bottom.
// No screen set: the compositor puts it on the focused output.
PanelWindow {
    id: win

    readonly property var shown: Notifications.popups.slice(-4)

    visible: shown.length > 0 && !Panels.controlCenterOpen
    anchors {
        bottom: true
        right: true
    }
    margins {
        bottom: Theme.barHeight + Theme.gap
        right: Theme.gap
    }
    implicitWidth: 360
    implicitHeight: Math.max(1, stack.implicitHeight)
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "qs-notifications"
    WlrLayershell.layer: WlrLayer.Overlay

    Column {
        id: stack

        width: parent.width
        spacing: Theme.gap

        Repeater {
            model: win.shown

            delegate: NotificationCard {
                id: card

                required property var modelData

                readonly property real arrived: Notifications.times[modelData.id]?.getTime() ?? Date.now()
                readonly property int timeout: {
                    if (critical)
                        return 0;
                    return modelData.expireTimeout > 0 ? modelData.expireTimeout * 1000 : 5000;
                }

                width: stack.width
                notif: modelData
                popup: true
                onCloseRequested: Notifications.removePopup(modelData)

                // The Repeater rebuilds delegates when the list changes,
                // so the timer works from the arrival time, not from creation
                Timer {
                    id: hideTimer
                    running: card.timeout > 0 && !card.hovered
                    interval: Math.max(1500, card.timeout - (Date.now() - card.arrived))
                    onTriggered: Notifications.removePopup(card.modelData)
                }

                opacity: 0
                transform: Translate {
                    id: slide
                    x: 0
                }

                Component.onCompleted: {
                    if (Date.now() - arrived < 400) {
                        slide.x = 24;
                        enter.start();
                    } else {
                        opacity = 1;
                    }
                }

                ParallelAnimation {
                    id: enter
                    NumberAnimation {
                        target: card
                        property: "opacity"
                        to: 1
                        duration: Theme.anim
                        easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        target: slide
                        property: "x"
                        to: 0
                        duration: Theme.anim
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }
}
