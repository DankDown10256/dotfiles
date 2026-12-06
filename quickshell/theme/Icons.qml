pragma Singleton

import QtQuick
import Quickshell

// Nerd Font (Material Design) glyphs
Singleton {
    function g(cp) {
        return String.fromCodePoint(cp);
    }

    readonly property string apps: g(0xF003B)
    readonly property string search: g(0xF0349)
    readonly property string brightness: g(0xF00DF)
    readonly property string mic: g(0xF036C)
    readonly property string micOff: g(0xF036D)
    readonly property string ethernet: g(0xF0200)
    readonly property string memory: g(0xF035B)
    readonly property string wifiOff: g(0xF05AA)
    readonly property string lock: g(0xF033E)
    readonly property string suspend: g(0xF0594)
    readonly property string reboot: g(0xF0709)
    readonly property string power: g(0xF0425)
    readonly property string chevronLeft: g(0xF0141)
    readonly property string chevronRight: g(0xF0142)
    readonly property string bell: g(0xF009A)
    readonly property string bellOff: g(0xF009B)
    readonly property string close: g(0xF0156)
    readonly property string clearAll: g(0xF045A)

    function volume(v, muted) {
        if (muted || v <= 0)
            return g(0xF0581);
        if (v < 0.34)
            return g(0xF057F);
        if (v < 0.67)
            return g(0xF0580);
        return g(0xF057E);
    }

    function wifi(strength) {
        if (strength < 0.25)
            return g(0xF091F);
        if (strength < 0.5)
            return g(0xF0922);
        if (strength < 0.75)
            return g(0xF0925);
        return g(0xF0928);
    }

    function battery(p, charging) {
        if (charging)
            return g(0xF0084);
        if (p < 0.1)
            return g(0xF0083);
        if (p >= 0.95)
            return g(0xF0079);
        // battery_10 (F007A) to battery_90 (F0082)
        return g(0xF007A + Math.max(0, Math.min(8, Math.floor(p * 10) - 1)));
    }
}
