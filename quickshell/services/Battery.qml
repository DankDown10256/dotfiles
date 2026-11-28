pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    id: root

    readonly property var device: UPower.displayDevice
    readonly property bool available: device?.isLaptopBattery ?? false
    readonly property real percentage: device?.percentage ?? 0
    readonly property bool charging: device?.state === UPowerDeviceState.Charging
    readonly property bool full: device?.state === UPowerDeviceState.FullyCharged
    readonly property bool pluggedIn: !UPower.onBattery
    readonly property bool low: !charging && percentage < 0.15

    function duration(secs) {
        const h = Math.floor(secs / 3600);
        const m = Math.floor((secs % 3600) / 60);
        return h > 0 ? `${h}h${m.toString().padStart(2, "0")}` : `${m}min`;
    }

    readonly property string status: {
        if (full)
            return "Full";
        if (charging) {
            const t = device?.timeToFull ?? 0;
            return t > 0 ? `Charging, ${duration(t)} to full` : "Charging";
        }
        if (pluggedIn)
            return "Plugged in";
        const t = device?.timeToEmpty ?? 0;
        return t > 0 ? `${duration(t)} left` : "On battery";
    }
}
