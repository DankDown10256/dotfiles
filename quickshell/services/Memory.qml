pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // In KiB, as reported by /proc/meminfo
    property real total: 0
    property real used: 0

    function gib(kib) {
        return (kib / 1048576).toFixed(1);
    }

    readonly property string label: total > 0 ? `${gib(used)}/${gib(total)}G` : ""

    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: {
            const text = meminfo.text();
            const total = parseInt(text.match(/MemTotal:\s+(\d+)/)?.[1] ?? 0);
            const available = parseInt(text.match(/MemAvailable:\s+(\d+)/)?.[1] ?? 0);
            root.total = total;
            root.used = total - available;
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: meminfo.reload()
    }
}
