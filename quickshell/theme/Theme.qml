pragma Singleton

import QtQuick
import Quickshell

// Palette taken from lore.dankdown.fr
Singleton {
    readonly property color bg: "#15120f"
    readonly property color surface: "#1c1814"
    readonly property color surface2: "#241f1a"
    readonly property color border: "#2e2822"
    readonly property color borderStrong: "#463c31"

    readonly property color text: "#ece3d3"
    readonly property color textMuted: "#a39886"
    readonly property color textFaint: "#7a705f"

    readonly property color accent: "#e2a85b"
    readonly property color accentDim: "#d39a4e"
    readonly property color sage: "#9bb592"
    readonly property color danger: "#cf7a5c"

    readonly property string font: "Iosevka Nerd Font Propo"
    readonly property int fontSmall: 11
    readonly property int fontSize: 13
    readonly property int fontLarge: 15

    readonly property int radius: 12
    readonly property int radiusSm: 8
    readonly property int gap: 8

    readonly property int barHeight: 26

    readonly property int animFast: 120
    readonly property int anim: 200
}
