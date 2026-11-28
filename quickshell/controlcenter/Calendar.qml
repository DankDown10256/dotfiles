import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

ColumnLayout {
    id: root

    property int month: Time.now.getMonth()
    property int year: Time.now.getFullYear()

    // Monday first
    readonly property int offset: (new Date(year, month, 1).getDay() + 6) % 7

    function reset() {
        month = Time.now.getMonth();
        year = Time.now.getFullYear();
    }

    function shift(d) {
        const date = new Date(year, month + d, 1);
        month = date.getMonth();
        year = date.getFullYear();
    }

    spacing: 6

    RowLayout {
        Layout.fillWidth: true

        Label {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            text: Time.locale.standaloneMonthName(root.month, Locale.LongFormat) + " " + root.year
            font.weight: Font.Medium
        }

        IconButton {
            icon: Icons.chevronLeft
            iconColor: Theme.textMuted
            size: 24
            onClicked: root.shift(-1)
        }

        IconButton {
            icon: Icons.chevronRight
            iconColor: Theme.textMuted
            size: 24
            onClicked: root.shift(1)
        }
    }

    Grid {
        id: grid

        readonly property real cell: width / 7

        Layout.fillWidth: true
        columns: 7

        Repeater {
            model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

            Label {
                required property string modelData
                width: grid.cell
                height: 24
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                font.pixelSize: Theme.fontSmall
                color: Theme.textFaint
            }
        }

        Repeater {
            model: 42

            Item {
                id: day

                required property int index
                readonly property date date: new Date(root.year, root.month, 1 - root.offset + index)
                readonly property bool inMonth: date.getMonth() === root.month
                readonly property bool today: date.toDateString() === Time.now.toDateString()

                width: grid.cell
                height: 28

                Rectangle {
                    anchors.centerIn: parent
                    width: 28
                    height: 24
                    radius: 6
                    color: day.today ? Theme.accent : "transparent"
                }

                Label {
                    anchors.centerIn: parent
                    text: day.date.getDate()
                    font.pixelSize: 12
                    font.weight: day.today ? Font.DemiBold : Font.Normal
                    color: day.today ? Theme.bg : (day.inMonth ? Theme.text : Theme.textFaint)
                    opacity: day.inMonth || day.today ? 1 : 0.5
                }
            }
        }
    }
}
