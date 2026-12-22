import QtQuick
import QtQuick.Shapes

// Flecha ‹ › como el CaretLeft/CaretRight (bold) de Phosphor.
Shape {
    id: root
    property bool pointsRight: false
    property color color: "white"

    width: 20
    height: 20
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: root.color
        strokeWidth: 2
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
        startX: root.pointsRight ? 7.5 : 12.5
        startY: 4
        PathLine { x: root.pointsRight ? 13.5 : 6.5; y: 10 }
        PathLine { x: root.pointsRight ? 7.5 : 12.5; y: 16 }
    }
}
