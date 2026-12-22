import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme

// Fondo de pantalla. Lo dibuja Quickshell para que el vidrio pueda usar la misma imagen.
Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData
        screen: modelData
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "quickshell-wallpaper"
        color: "black"

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        Image {
            anchors.fill: parent
            source: Theme.wallpaper
            sourceSize: Qt.size(parent.width, parent.height)
            fillMode: Image.PreserveAspectCrop
        }
    }
}
