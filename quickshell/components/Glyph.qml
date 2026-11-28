import QtQuick
import qs.theme

Text {
    property int size: 16

    color: Theme.text
    font.family: Theme.font
    font.pixelSize: size
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
