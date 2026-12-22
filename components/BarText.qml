import QtQuick
import qs.theme

// Texto de la barra superior.
Text {
    anchors.verticalCenter: parent.verticalCenter
    color: Theme.textColor
    font.family: Theme.fontFamily
    font.pixelSize: Theme.barTextSize
    font.weight: Font.Medium
}
