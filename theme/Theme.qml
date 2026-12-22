pragma Singleton

import QtQuick
import Quickshell

// Colores y medidas compartidos (tomados del tema oscuro de mclub).
Singleton {
    readonly property color barColor: "#1c1c1e" // gris para ventanas aún sin imagen
    readonly property int barHeight: 34
    readonly property int barReserved: 24        // lo que ceden las ventanas (menos = suben)
    readonly property int barPadding: 18         // margen a los lados de la barra

    readonly property color textColor: "#ffffff"
    readonly property string fontFamily: "Geist"
    readonly property int barTextSize: 13

    // Buscador de la barra (Super + Espacio)
    readonly property int searchWidth: 380
    readonly property int searchClosedWidth: 80  // desde aquí se extiende
    readonly property int searchHeight: 22
    readonly property int searchTextSize: 12

    // Vidrio oscuro de mclub (.glass-menu)
    readonly property color glassBase: "transparent"   // fondo extra si cuesta leer, p. ej. "#991c1c1e"
    readonly property color glassTop: Qt.rgba(1, 1, 1, 0.16)
    readonly property color glassBottom: Qt.rgba(1, 1, 1, 0.07)
    readonly property color glassBorder: Qt.rgba(1, 1, 1, 0.16)
    readonly property color glassShadow: Qt.rgba(0, 0, 0, 0.75)
    readonly property int glassRadius: 26

    // Colores de texto y acento
    readonly property color foreground: "#f2f2f7"
    readonly property color muted: "#98989f"
    readonly property color primary: "#ff453a"
    readonly property color primaryForeground: "#ffffff"

    // Curvas (formato de Easing.BezierSpline)
    readonly property var springCurve: [0.34, 1.3, 0.5, 1, 1, 1]
    readonly property var easeInCurve: [0.42, 0, 1, 1, 1, 1]
    readonly property var easeCurve: [0.25, 0.1, 0.25, 1, 1, 1]

    // Liquid glass del calendario
    readonly property int glassBevel: 24          // ancho del borde que deforma
    readonly property int glassRefraction: 36     // fuerza de la deformación
    readonly property real glassAberration: 0.12  // separación de colores
    readonly property real glassBlur: 0.6         // 0 nítido, 1 muy borroso
    readonly property color glassTint: Qt.rgba(0.11, 0.11, 0.12, 0.45)

    readonly property string wallpaper: "file:///usr/share/hypr/wall2.png"
}
