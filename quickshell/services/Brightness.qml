pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property real value: 0
    property bool available: false
    property bool pendingOsd: false

    signal osdRequested

    function refresh(showOsd) {
        pendingOsd = showOsd === true;
        reader.running = true;
    }

    function set(v) {
        v = Math.max(0.01, Math.min(1, v));
        value = v;
        Quickshell.execDetached(["brightnessctl", "-q", "set", Math.round(v * 100) + "%"]);
    }

    function step(d) {
        set(value + d);
        osdRequested();
    }

    // brightnessctl -m prints: device,class,current,percent,max
    Process {
        id: reader
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(",");
                if (parts.length < 5)
                    return;
                const cur = parseInt(parts[2]);
                const max = parseInt(parts[4]);
                if (max > 0) {
                    root.value = cur / max;
                    root.available = true;
                }
                if (root.pendingOsd) {
                    root.pendingOsd = false;
                    root.osdRequested();
                }
            }
        }
    }

    Component.onCompleted: refresh(false)
}
