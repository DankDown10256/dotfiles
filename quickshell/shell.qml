import Quickshell
import qs.services
import qs.bar
import qs.controlcenter
import qs.launcher
import qs.osd
import qs.notifications

ShellRoot {
    Ipc {}

    Variants {
        model: Quickshell.screens
        Bar {}
    }

    Variants {
        model: Quickshell.screens
        ControlCenter {}
    }

    Variants {
        model: Quickshell.screens
        Launcher {}
    }

    Osd {}

    Popups {}
}
