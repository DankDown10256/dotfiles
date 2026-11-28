pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property var locale: Qt.locale("en_GB")
    readonly property date now: clock.date
    readonly property string time: now.toLocaleTimeString(locale, "HH:mm")
    readonly property string shortDate: now.toLocaleDateString(locale, "ddd d MMM")
    readonly property string longDate: now.toLocaleDateString(locale, "dddd d MMMM")

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
