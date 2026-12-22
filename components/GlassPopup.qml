import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.theme

// Panel de vidrio desplegable. La ventana es transparente y a pantalla completa:
// un clic fuera o Escape lo cierran. Quien lo usa da `content`, tamaño y `cardX`.
PanelWindow {
    id: root

    property bool open: false
    property alias content: card.content
    property real cardWidth: 320
    property real cardHeight: 320
    property real cardX: Math.round((width - cardWidth) / 2)
    property string name: "popup"
    signal opening()

    function toggle() {
        if (open) {
            close();
            return;
        }
        closeAnimation.stop();
        opening();
        Hyprland.refreshToplevels();
        card.opacity = 0;
        shown = false;
        open = true;
        fallback.restart();
    }

    function close() {
        if (!open) return;
        open = false;
        openAnimation.stop();
        closeAnimation.restart();
    }

    // Espera un instante a que llegue el primer fotograma de las ventanas.
    function reveal() {
        if (!open || shown) return;
        shown = true;
        openAnimation.restart();
    }

    property bool shown: false

    Timer {
        id: fallback
        interval: 60
        onTriggered: root.reveal()
    }

    // Hyprland no avisa al mover ventanas: se consultan mientras está abierto.
    Timer {
        running: root.visible
        repeat: true
        interval: 30
        onTriggered: Hyprland.refreshToplevels()
    }

    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)

    // Zona que el vidrio puede llegar a mostrar; solo se capturan las ventanas que la tocan.
    readonly property rect glassArea: Qt.rect(card.x - 60, 0, card.width + 120,
        card.y + card.height + 60)

    // Lo que hay detrás del vidrio: el fondo de pantalla y las ventanas en vivo.
    // (Capturar la pantalla entera no sirve: el panel saldría dentro de sí mismo.)
    Item {
        id: scene
        width: root.width
        height: root.height

        Image {
            anchors.fill: parent
            source: Theme.wallpaper
            sourceSize: Qt.size(root.screen?.width ?? 0, root.screen?.height ?? 0)
            fillMode: Image.PreserveAspectCrop
        }

        Repeater {
            model: Hyprland.toplevels

            Item {
                id: win
                required property HyprlandToplevel modelData

                readonly property var ipc: modelData.lastIpcObject
                readonly property bool placed: ipc.at !== undefined && root.monitor !== null
                    && modelData.workspace === root.monitor.activeWorkspace && !ipc.hidden
                readonly property bool behindGlass: placed
                    && x < root.glassArea.x + root.glassArea.width && x + width > root.glassArea.x
                    && y < root.glassArea.y + root.glassArea.height && y + height > root.glassArea.y

                x: placed ? ipc.at[0] - root.monitor.x : 0
                y: placed ? ipc.at[1] - root.monitor.y : 0
                width: placed ? ipc.size[0] : 0
                height: placed ? ipc.size[1] : 0
                z: placed ? (ipc.floating ? 2000 : 1000) - ipc.focusHistoryID : 0
                visible: behindGlass

                // Suaviza el salto a la posición nueva, como la animación de Hyprland.
                Behavior on x { enabled: root.shown; NumberAnimation { duration: 180; easing.type: Easing.OutQuint } }
                Behavior on y { enabled: root.shown; NumberAnimation { duration: 180; easing.type: Easing.OutQuint } }
                Behavior on width { enabled: root.shown; NumberAnimation { duration: 180; easing.type: Easing.OutQuint } }
                Behavior on height { enabled: root.shown; NumberAnimation { duration: 180; easing.type: Easing.OutQuint } }

                property bool recycling: false
                readonly property bool hasImage: capture.item !== null && capture.item.hasContent

                // La captura se corta al cambiar de tamaño la ventana y no se recupera
                // sola: mientras no haya imagen, se vuelve a crear.
                Timer {
                    running: capture.active && !win.hasImage
                    repeat: true
                    interval: 200
                    onTriggered: {
                        win.recycling = true;
                        Qt.callLater(() => win.recycling = false);
                    }
                }

                // Mientras no llega imagen, un gris neutro.
                Rectangle {
                    anchors.fill: parent
                    radius: 0
                    visible: !win.hasImage
                    color: Theme.barColor
                }

                Loader {
                    id: capture
                    anchors.fill: parent
                    active: root.visible && win.behindGlass && !win.recycling
                    sourceComponent: ScreencopyView {
                        captureSource: win.modelData.wayland
                        live: true
                        onStopped: {
                            win.recycling = true;
                            Qt.callLater(() => win.recycling = false);
                        }
                    }
                }
            }
        }
    }

    ShaderEffectSource {
        id: sceneTexture
        width: root.width
        height: root.height
        sourceItem: scene
        hideSource: true
        visible: false
    }

    visible: open || closeAnimation.running
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-" + name
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.close()
    }

    GlassPanel {
        id: card
        x: root.cardX
        y: Theme.barHeight + 8
        width: root.cardWidth
        height: root.cardHeight
        opacity: 0
        scale: 0.4
        transformOrigin: Item.Top
        transform: Translate { id: shift; y: -8 }
        focus: true
        Keys.onEscapePressed: root.close()

        backdrop: sceneTexture
        screenSize: Qt.size(root.width, root.height)
        screenRect: Qt.rect(card.x + card.width * (1 - card.scale) / 2, card.y + shift.y,
            card.width * card.scale, card.height * card.scale)

        // Evita que un clic dentro de la tarjeta la cierre.
        MouseArea { anchors.fill: parent }
    }

    ParallelAnimation {
        id: openAnimation
        NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: 420; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.springCurve }
        NumberAnimation { target: card; property: "scale"; from: 0.4; to: 1; duration: 420; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.springCurve }
        NumberAnimation { target: shift; property: "y"; from: -8; to: 0; duration: 420; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.springCurve }
    }

    ParallelAnimation {
        id: closeAnimation
        NumberAnimation { target: card; property: "opacity"; to: 0; duration: 180; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInCurve }
        NumberAnimation { target: card; property: "scale"; to: 0.6; duration: 180; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInCurve }
        NumberAnimation { target: shift; property: "y"; to: -6; duration: 180; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInCurve }
    }
}
