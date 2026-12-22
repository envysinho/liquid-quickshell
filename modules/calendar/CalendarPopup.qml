import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.theme

// Ventana transparente a pantalla completa: un clic fuera o Escape cierran el calendario.
PanelWindow {
    id: root

    property bool open: false
    property date today: new Date()

    function toggle() {
        if (open) {
            close();
            return;
        }
        closeAnimation.stop();
        calendar.reset();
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
    readonly property rect glassArea: Qt.rect((width - calendar.implicitWidth) / 2 - 60, 0,
        calendar.implicitWidth + 120, Theme.barHeight + calendar.implicitHeight + 68)

    // Lo que hay detrás del vidrio: el fondo de pantalla y las ventanas en vivo.
    // (Capturar la pantalla entera no sirve: el calendario saldría dentro de sí mismo.)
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

                // Borde de la ventana, como lo pinta Hyprland (solo el contorno).
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -2
                    radius: 12
                    color: "transparent"
                    border.width: 2
                    border.color: win.ipc.focusHistoryID === 0 ? "#33ccff" : "#595959"
                }

                // Mientras no llega imagen, un gris neutro.
                Rectangle {
                    anchors.fill: parent
                    radius: 10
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
    WlrLayershell.namespace: "quickshell-calendar"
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
        x: Math.round((parent.width - width) / 2)
        y: Theme.barHeight + 8
        width: calendar.implicitWidth
        height: calendar.implicitHeight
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

        Calendar {
            id: calendar
            anchors.fill: parent
            today: root.today
            onPicked: root.close()
        }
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
