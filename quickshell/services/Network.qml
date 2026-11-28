pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root

    readonly property var devices: Networking.devices?.values ?? []
    readonly property var wifiDevice: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wiredDevice: devices.find(d => d.type === DeviceType.Wired) ?? null

    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property bool wiredConnected: wiredDevice?.connected ?? false
    readonly property var activeWifi: {
        if (!wifiDevice?.networks)
            return null;
        return wifiDevice.networks.values.find(n => n.connected) ?? null;
    }

    readonly property bool connected: wiredConnected || activeWifi !== null
    readonly property string name: wiredConnected ? "Ethernet" : (activeWifi?.name ?? "")
    readonly property real strength: {
        const s = activeWifi?.signalStrength ?? 0;
        return s > 1 ? s / 100 : s;
    }

    function setWifi(on) {
        Networking.wifiEnabled = on;
    }
}
