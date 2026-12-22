import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

// Buscador dentro de la barra: una píldora de vidrio que se extiende desde el centro.
// La aplicación encontrada se muestra en la misma línea. Enter abre, ↑ ↓ o Tab cambian
// de resultado, Escape cierra.
Item {
    id: root

    property bool open: false
    property size screenSize
    signal closeRequested()

    readonly property var results: input.text.trim() === "" ? [] : Apps.search(input.text)
    readonly property var match: results[index] ?? null
    property int index: 0

    function step(delta) {
        if (results.length > 0)
            index = (index + delta + results.length) % results.length;
    }

    onOpenChanged: {
        if (!open) return;
        input.text = "";
        index = 0;
        input.forceActiveFocus();
    }

    // Detrás de la barra solo está el fondo de pantalla: basta su franja superior.
    Item {
        id: scene
        width: root.screenSize.width
        height: 80
        clip: true

        Image {
            width: root.screenSize.width
            height: root.screenSize.height
            source: Theme.wallpaper
            sourceSize: root.screenSize
            fillMode: Image.PreserveAspectCrop
        }
    }

    ShaderEffectSource {
        id: sceneTexture
        width: scene.width
        height: scene.height
        sourceItem: scene
        hideSource: true
        visible: false
    }

    GlassPanel {
        id: pill
        anchors.centerIn: parent
        width: Theme.searchClosedWidth
        height: Theme.searchHeight
        radius: height / 2
        bevel: 8
        refraction: 10
        shadow: false
        opacity: 0
        visible: opacity > 0

        backdrop: sceneTexture
        screenSize: Qt.size(scene.width, scene.height)
        screenRect: Qt.rect(x, y, width, height)

        Item {
            id: body
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 12
            clip: true
            opacity: 0

            // Lupa, o el icono de la aplicación encontrada.
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: 16
                horizontalAlignment: Text.AlignHCenter
                visible: !root.match
                text: "\uf002"
                color: Theme.muted
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
            }

            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: 14
                visible: root.match !== null
                source: root.match ? Quickshell.iconPath(root.match.icon, "application-x-executable") : ""
            }

            TextInput {
                id: input
                x: 24
                width: parent.width - x
                height: parent.height
                verticalAlignment: TextInput.AlignVCenter
                enabled: root.open
                clip: true
                color: Theme.textColor
                selectionColor: Theme.primary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.searchTextSize
                font.weight: Font.Medium

                onTextChanged: root.index = 0
                onAccepted: {
                    if (!root.match) return;
                    Apps.launch(root.match);
                    root.closeRequested();
                }
                Keys.onEscapePressed: root.closeRequested()
                Keys.onDownPressed: root.step(1)
                Keys.onUpPressed: root.step(-1)
                Keys.onTabPressed: root.step(1)
                Keys.onBacktabPressed: root.step(-1)
            }

            // Lo que falta del nombre, en gris; si no empieza igual, el nombre completo.
            Text {
                x: input.x + input.contentWidth + (completes ? 0 : 6)
                width: Math.max(0, parent.width - x)
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                readonly property bool completes: input.text === "" || (root.match !== null
                    && root.match.name.toLowerCase().startsWith(input.text.toLowerCase()))
                text: input.text === "" ? "Buscar aplicación…"
                    : input.text.trim() === "" ? ""
                    : !root.match ? "— sin resultados"
                    : completes ? root.match.name.slice(input.text.length)
                    : "— " + root.match.name
                color: Theme.muted
                font: input.font
            }
        }
    }

    states: State {
        name: "open"
        when: root.open
        PropertyChanges { pill.width: Theme.searchWidth; pill.opacity: 1; body.opacity: 1 }
    }

    transitions: [
        Transition {
            to: "open"
            NumberAnimation { target: pill; property: "opacity"; duration: 160 }
            NumberAnimation {
                target: pill; property: "width"; duration: 420
                easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.springCurve
            }
            SequentialAnimation {
                PauseAnimation { duration: 120 }
                NumberAnimation { target: body; property: "opacity"; duration: 200 }
            }
        },
        Transition {
            from: "open"
            NumberAnimation { target: body; property: "opacity"; duration: 90 }
            NumberAnimation {
                target: pill; property: "width"; duration: 220
                easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeCurve
            }
            SequentialAnimation {
                PauseAnimation { duration: 110 }
                NumberAnimation { target: pill; property: "opacity"; duration: 110 }
            }
        }
    ]
}
