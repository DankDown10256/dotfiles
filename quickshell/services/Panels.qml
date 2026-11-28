pragma Singleton

import QtQuick
import Quickshell
import Quickshell.I3

// Which popup is open, and on which screen
Singleton {
    id: root

    property bool launcherOpen: false
    property bool controlCenterOpen: false
    property string screenName: ""

    function focusedScreen() {
        return I3.focusedMonitor?.name ?? "";
    }

    function isScreen(screen) {
        if (!screenName)
            return screen === Quickshell.screens[0];
        return screen.name === screenName;
    }

    function toggleLauncher(name) {
        const open = !launcherOpen;
        closeAll();
        if (open) {
            screenName = name || focusedScreen();
            launcherOpen = true;
        }
    }

    function toggleControlCenter(name) {
        const open = !controlCenterOpen;
        closeAll();
        if (open) {
            screenName = name || focusedScreen();
            controlCenterOpen = true;
        }
    }

    function closeAll() {
        launcherOpen = false;
        controlCenterOpen = false;
    }
}
