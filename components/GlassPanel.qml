import QtQuick
import QtQuick.Effects
import Quickshell
import qs.theme

// Superficie de vidrio. Con `backdrop` (foto de la pantalla) es liquid glass;
// sin ella, vidrio simple y el desenfoque lo pide la ventana que la contiene.
Item {
    id: root
    default property alias content: body.data
    property real radius: Theme.glassRadius
    property real bevel: Theme.glassBevel
    property real refraction: Theme.glassRefraction
    property bool shadow: true
    readonly property int shadowMargin: 72

    property Item backdrop: null
    property rect screenRect
    property size screenSize
    readonly property bool liquid: backdrop !== null

    // Sombra, recortada para que no oscurezca el interior del vidrio.
    Item {
        id: shadowSource
        anchors.fill: parent
        anchors.margins: -root.shadowMargin
        visible: false
        layer.enabled: true

        RectangularShadow {
            x: root.shadowMargin
            y: root.shadowMargin
            width: root.width
            height: root.height
            radius: root.radius
            offset.y: 18
            blur: 48
            spread: -12
            color: Theme.glassShadow
        }
    }

    Item {
        id: cutout
        anchors.fill: shadowSource
        visible: false
        layer.enabled: true

        Rectangle {
            x: root.shadowMargin
            y: root.shadowMargin
            width: root.width
            height: root.height
            radius: root.radius
        }
    }

    MultiEffect {
        anchors.fill: shadowSource
        visible: root.shadow
        source: shadowSource
        maskEnabled: true
        maskSource: cutout
        maskInverted: true
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
        autoPaddingEnabled: false
    }

    MultiEffect {
        id: blurEffect
        width: root.screenSize.width
        height: root.screenSize.height
        visible: root.liquid
        source: root.backdrop
        autoPaddingEnabled: false
        blurEnabled: true
        blur: Theme.glassBlur
        blurMax: 48
        saturation: 0.5
    }

    ShaderEffectSource {
        id: blurredTexture
        sourceItem: blurEffect
        hideSource: true
        visible: false
    }

    ShaderEffect {
        anchors.fill: parent
        visible: root.liquid

        property var sharp: root.backdrop
        property var blurred: blurredTexture
        property size size: Qt.size(width, height)
        property vector4d screenRect: Qt.vector4d(root.screenRect.x, root.screenRect.y,
            root.screenRect.width, root.screenRect.height)
        property size screenSize: root.screenSize
        property real radius: root.radius
        property real bevel: root.bevel
        property real refraction: root.refraction
        property real aberration: Theme.glassAberration
        property color tint: Theme.glassTint

        fragmentShader: "file://" + Quickshell.shellPath("shaders/glass.frag.qsb")
    }

    Rectangle {
        anchors.fill: parent
        visible: !root.liquid
        radius: root.radius
        color: Theme.glassBase
    }

    Rectangle {
        anchors.fill: parent
        visible: !root.liquid
        radius: root.radius
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.glassTop }
            GradientStop { position: 1; color: Theme.glassBottom }
        }
        border.width: 1
        border.color: Theme.glassBorder
    }

    // Brillo de 1 px en el borde superior e inferior.
    Canvas {
        visible: !root.liquid
        anchors.fill: parent
        anchors.margins: 1
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            const r = root.radius - 1;
            ctx.reset();

            function edge(offset, alpha) {
                ctx.save();
                ctx.beginPath();
                ctx.roundedRect(0, 0, width, height, r, r);
                ctx.clip();
                ctx.beginPath();
                ctx.roundedRect(0, 0, width, height, r, r);
                ctx.roundedRect(0, offset, width, height, r, r);
                ctx.fillRule = Qt.OddEvenFill;
                ctx.fillStyle = Qt.rgba(1, 1, 1, alpha);
                ctx.fill();
                ctx.restore();
            }

            edge(1, 0.24);
            edge(-1, 0.04);
        }
    }

    Item {
        id: body
        anchors.fill: parent
    }
}
