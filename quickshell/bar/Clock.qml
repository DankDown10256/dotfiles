import QtQuick
import qs.theme
import qs.services
import qs.components

Row {
    spacing: 8

    Label {
        text: Time.time
        font.weight: Font.DemiBold
    }

    Label {
        text: Time.shortDate
        color: Theme.textFaint
    }
}
