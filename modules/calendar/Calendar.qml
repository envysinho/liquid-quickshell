import QtQuick
import qs.components
import qs.theme

// Réplica de IosCalendar.tsx de mclub: mes, ‹ ›, rejilla desde lunes e "Ir a hoy".
Item {
    id: root

    property date today: new Date()
    property date value: new Date()
    property int viewYear: value.getFullYear()
    property int viewMonth: value.getMonth()
    signal picked(date day)

    readonly property var months: ["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio",
        "Agosto", "Setiembre", "Octubre", "Noviembre", "Diciembre"]
    readonly property var weekdays: ["LUN", "MAR", "MIÉ", "JUE", "VIE", "SÁB", "DOM"]
    readonly property int daysInMonth: new Date(viewYear, viewMonth + 1, 0).getDate()
    readonly property int leadingBlanks: (new Date(viewYear, viewMonth, 1).getDay() + 6) % 7
    readonly property real cellWidth: (width - 24) / 7

    implicitWidth: 320
    implicitHeight: column.implicitHeight + 24

    function sameDay(a, b) {
        return a.toDateString() === b.toDateString();
    }

    // Vuelve al mes del día elegido (al abrir).
    function reset() {
        viewYear = value.getFullYear();
        viewMonth = value.getMonth();
    }

    function go(delta) {
        const next = new Date(viewYear, viewMonth + delta, 1);
        viewYear = next.getFullYear();
        viewMonth = next.getMonth();
        slide.from = delta > 0 ? 24 : -24;
        monthChange.restart();
    }

    function pick(day) {
        value = day;
        reset();
        picked(day);
    }

    ParallelAnimation {
        id: monthChange
        NumberAnimation {
            id: slide
            target: gridShift; property: "x"; to: 0; duration: 300
            easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeCurve
        }
        NumberAnimation {
            target: grid; property: "opacity"; from: 0; to: 1; duration: 300
            easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeCurve
        }
    }

    // Deslizar más de 50 px cambia de mes.
    DragHandler {
        property real moved: 0
        target: null
        yAxis.enabled: false
        onActiveTranslationChanged: if (active) moved = activeTranslation.x
        onActiveChanged: {
            if (active) moved = 0;
            else if (Math.abs(moved) > 50) root.go(moved < 0 ? 1 : -1);
        }
    }

    Column {
        id: column
        x: 12
        y: 12
        width: root.width - 24

        Item {
            width: parent.width
            height: 44

            Text {
                x: 8
                y: (36 - height) / 2
                text: root.months[root.viewMonth] + " de " + root.viewYear
                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: 17
                font.weight: Font.DemiBold
                font.letterSpacing: -0.4
            }

            Row {
                anchors.right: parent.right

                Repeater {
                    model: [-1, 1]

                    Rectangle {
                        id: arrow
                        required property int modelData

                        width: 36
                        height: 36
                        radius: 18
                        color: arrowMouse.containsMouse ? Qt.alpha(Theme.foreground, 0.06) : "transparent"
                        scale: arrowMouse.pressed ? 0.9 : 1
                        Behavior on scale { NumberAnimation { duration: 150 } }

                        Chevron {
                            anchors.centerIn: parent
                            pointsRight: arrow.modelData > 0
                            color: Theme.primary
                        }

                        MouseArea {
                            id: arrowMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.go(arrow.modelData)
                        }
                    }
                }
            }
        }

        Row {
            bottomPadding: 4

            Repeater {
                model: root.weekdays

                Text {
                    required property string modelData
                    width: root.cellWidth
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: Qt.alpha(Theme.muted, 0.7)
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
            }
        }

        Grid {
            id: grid
            columns: 7
            rowSpacing: 2
            transform: Translate { id: gridShift }

            Repeater {
                model: root.leadingBlanks + root.daysInMonth

                Item {
                    id: cell
                    required property int index

                    readonly property int day: index - root.leadingBlanks + 1
                    readonly property date date: new Date(root.viewYear, root.viewMonth, day)
                    readonly property bool selected: root.sameDay(date, root.value)
                    readonly property bool isToday: root.sameDay(date, root.today)

                    width: root.cellWidth
                    height: 40

                    Rectangle {
                        anchors.centerIn: parent
                        visible: cell.day > 0
                        width: 40
                        height: 40
                        radius: 20
                        color: cell.selected ? Theme.primary
                            : !dayMouse.containsMouse ? "transparent"
                            : cell.isToday ? Qt.alpha(Theme.primary, 0.1)
                            : Qt.alpha(Theme.foreground, 0.06)
                        scale: dayMouse.pressed ? 0.9 : 1
                        Behavior on color { ColorAnimation { duration: 200 } }
                        Behavior on scale { NumberAnimation { duration: 200 } }

                        Text {
                            anchors.centerIn: parent
                            text: cell.day
                            color: cell.selected ? Theme.primaryForeground
                                : cell.isToday ? Theme.primary : Theme.foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: 17
                            font.weight: cell.selected || cell.isToday ? Font.DemiBold : Font.Normal
                            font.features: ({ "tnum": 1 })
                        }

                        MouseArea {
                            id: dayMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.pick(cell.date)
                        }
                    }
                }
            }
        }

        // "Ir a hoy", solo si el día elegido no es hoy.
        Item {
            width: parent.width
            height: 47
            visible: !root.sameDay(root.value, root.today)

            Rectangle {
                y: 4
                width: parent.width
                height: 1
                color: Qt.alpha(Theme.foreground, 0.1)
            }

            Rectangle {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                width: todayText.implicitWidth + 24
                height: 36
                radius: 18
                color: todayMouse.containsMouse ? Qt.alpha(Theme.primary, 0.1) : "transparent"

                Text {
                    id: todayText
                    anchors.centerIn: parent
                    text: "Ir a hoy"
                    color: Theme.primary
                    font.family: Theme.fontFamily
                    font.pixelSize: 15
                    font.weight: Font.Medium
                }

                MouseArea {
                    id: todayMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.pick(root.today)
                }
            }
        }
    }
}
