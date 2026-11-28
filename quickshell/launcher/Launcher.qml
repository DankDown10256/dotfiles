import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

PanelWindow {
    id: win

    required property var modelData
    readonly property bool open: Panels.launcherOpen && Panels.isScreen(modelData)
    readonly property int rowHeight: 42
    readonly property int maxRows: 7

    readonly property var apps: Array.from(DesktopEntries.applications.values).filter(e => !e.noDisplay).sort((a, b) => a.name.localeCompare(b.name))

    readonly property var results: {
        const q = input.text.trim().toLowerCase();
        if (!q)
            return apps;
        return apps.map(e => ({
                    entry: e,
                    score: score(e, q)
                })).filter(r => r.score > 0).sort((a, b) => b.score - a.score).map(r => r.entry);
    }

    // Prefix > substring > generic name / keywords > fuzzy subsequence
    function score(entry, q) {
        const name = entry.name.toLowerCase();
        if (name.startsWith(q))
            return 100 - name.length * 0.1;
        const idx = name.indexOf(q);
        if (idx >= 0)
            return 80 - idx;
        const extra = ((entry.genericName ?? "") + " " + (entry.keywords ?? []).join(" ")).toLowerCase();
        if (extra.includes(q))
            return 50;
        let j = 0, last = -1, gaps = 0;
        for (let i = 0; i < name.length && j < q.length; i++) {
            if (name[i] === q[j]) {
                if (last >= 0)
                    gaps += i - last - 1;
                last = i;
                j++;
            }
        }
        return j === q.length ? Math.max(1, 30 - gaps) : 0;
    }

    function launch(index) {
        const entry = results[index];
        if (!entry)
            return;
        Panels.closeAll();
        entry.execute();
    }

    screen: modelData
    visible: open || panel.opacity > 0
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "qs-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onOpenChanged: {
        if (open) {
            input.text = "";
            list.currentIndex = 0;
            list.positionViewAtBeginning();
            input.forceActiveFocus();
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Panels.closeAll()
    }

    Rectangle {
        id: panel

        width: Math.min(520, win.width - Theme.gap * 4)
        height: searchRow.height + 1 + listArea.height
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.barHeight + Theme.gap
        radius: Theme.radius
        color: Theme.bg
        border.color: Theme.border
        clip: true

        opacity: win.open ? 1 : 0
        transform: Translate {
            y: win.open ? 0 : 10
            Behavior on y {
                NumberAnimation {
                    duration: Theme.anim
                    easing.type: Easing.OutCubic
                }
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.anim
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            anchors.fill: parent
        }

        Item {
            id: searchRow
            width: parent.width
            height: 50

            Glyph {
                id: searchIcon
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                text: Icons.search
                color: Theme.accent
                size: 17
            }

            TextInput {
                id: input

                anchors.left: searchIcon.right
                anchors.leftMargin: 12
                anchors.right: count.left
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.text
                selectionColor: Theme.accent
                selectedTextColor: Theme.bg
                font.family: Theme.font
                font.pixelSize: Theme.fontLarge
                clip: true

                onTextChanged: list.currentIndex = 0

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: input.text === ""
                    text: "Search apps"
                    font.pixelSize: Theme.fontLarge
                    color: Theme.textFaint
                }

                Keys.onPressed: event => {
                    switch (event.key) {
                    case Qt.Key_Down:
                    case Qt.Key_Tab:
                        list.incrementCurrentIndex();
                        break;
                    case Qt.Key_Up:
                    case Qt.Key_Backtab:
                        list.decrementCurrentIndex();
                        break;
                    case Qt.Key_Return:
                    case Qt.Key_Enter:
                        win.launch(list.currentIndex);
                        break;
                    case Qt.Key_Escape:
                        Panels.closeAll();
                        break;
                    default:
                        return;
                    }
                    event.accepted = true;
                }
            }

            Label {
                id: count
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                text: win.results.length
                font.pixelSize: Theme.fontSmall
                color: Theme.textFaint
            }
        }

        Rectangle {
            id: divider
            anchors.top: searchRow.bottom
            width: parent.width
            height: 1
            color: Theme.border
        }

        Item {
            id: listArea

            anchors.top: divider.bottom
            width: parent.width
            height: win.results.length === 0 ? 48 : Math.min(win.results.length, win.maxRows) * win.rowHeight + 12

            Label {
                anchors.centerIn: parent
                visible: win.results.length === 0
                text: "Nothing found"
                color: Theme.textFaint
            }

            ListView {
                id: list

                anchors.fill: parent
                anchors.margins: 6
                model: win.results
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: 0

                delegate: Rectangle {
                    id: row

                    required property var modelData
                    required property int index
                    readonly property bool current: ListView.isCurrentItem

                    width: list.width
                    height: win.rowHeight
                    radius: Theme.radiusSm
                    color: current ? Theme.surface2 : "transparent"

                    IconImage {
                        id: appIcon
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        implicitSize: 24
                        source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                    }

                    Label {
                        id: appName
                        anchors.left: appIcon.right
                        anchors.leftMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, row.width * 0.5)
                        text: row.modelData.name
                        color: row.current ? Theme.text : Theme.textMuted
                    }

                    Label {
                        anchors.left: appName.right
                        anchors.leftMargin: 10
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.genericName ?? ""
                        font.pixelSize: Theme.fontSmall
                        color: Theme.textFaint
                        visible: row.current
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: list.currentIndex = row.index
                        onClicked: win.launch(row.index)
                    }
                }
            }
        }
    }
}
