pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// Notification daemon (org.freedesktop.Notifications).
// Every notification stays in the history until dismissed.
// Popups are a separate, short lived list.
Singleton {
    id: root

    property bool dnd: false

    // Oldest first, newest last
    property var popups: []

    // Notification id -> Date it arrived (Notification has no timestamp)
    property var times: ({})

    readonly property var history: Array.from(server.trackedNotifications.values).reverse()
    readonly property int count: server.trackedNotifications.values.length

    function timeOf(n) {
        const d = times[n.id];
        return d ? Qt.formatTime(d, "HH:mm") : "";
    }

    function removePopup(n) {
        popups = popups.filter(p => p && p !== n);
    }

    // Clicking the body runs the default action if the app gave one
    function activate(n) {
        const def = Array.from(n.actions).find(a => a.identifier === "default");
        if (def)
            def.invoke();
        if (!n.resident)
            n.dismiss();
    }

    function clear() {
        for (const n of Array.from(server.trackedNotifications.values))
            n.dismiss();
        popups = [];
    }

    function toggleDnd() {
        dnd = !dnd;
        if (dnd)
            popups = [];
    }

    NotificationServer {
        id: server

        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            n.tracked = true;

            const t = Object.assign({}, root.times);
            t[n.id] = new Date();
            root.times = t;

            n.closed.connect(() => root.removePopup(n));

            if (!root.dnd || n.urgency === NotificationUrgency.Critical)
                root.popups = [...root.popups, n];
        }
    }
}
