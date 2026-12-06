import QtQuick
import Quickshell
import Quickshell.Io

// qs ipc call <target> <function>
Scope {
    IpcHandler {
        target: "launcher"

        function toggle(): void {
            Panels.toggleLauncher("");
        }
    }

    IpcHandler {
        target: "controlcenter"

        function toggle(): void {
            Panels.toggleControlCenter("");
        }
    }

    IpcHandler {
        target: "notifications"

        // History lives in the control center
        function toggle(): void {
            Panels.toggleControlCenter("");
        }
        function dnd(): void {
            Notifications.toggleDnd();
        }
        function clear(): void {
            Notifications.clear();
        }
    }

    IpcHandler {
        target: "volume"

        function up(): void {
            Audio.step(0.05);
        }
        function down(): void {
            Audio.step(-0.05);
        }
        function mute(): void {
            Audio.toggleMute();
        }
    }

    IpcHandler {
        target: "brightness"

        function up(): void {
            Brightness.step(0.05);
        }
        function down(): void {
            Brightness.step(-0.05);
        }
        // For external tools that changed brightness themselves
        function refresh(): void {
            Brightness.refresh(true);
        }
    }
}
