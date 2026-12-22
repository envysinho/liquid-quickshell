import QtQuick
import Quickshell
import qs.modules.calendar
import qs.theme

// Barra superior sólida, una por monitor, con la hora en el centro.
Variants {
    model: Quickshell.screens

    Scope {
        id: monitor
        required property var modelData

        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }

        PanelWindow {
            screen: monitor.modelData

            anchors {
                top: true
                left: true
                right: true
            }

            implicitHeight: Theme.barHeight
            color: Theme.barColor

            Text {
                anchors.centerIn: parent
                text: Qt.formatDateTime(clock.date, "HH:mm")
                color: Theme.textColor
                font.family: Theme.fontFamily
                font.pixelSize: Theme.clockSize
                font.weight: Font.Bold

                // Clic en la hora: abre el calendario.
                MouseArea {
                    anchors.fill: parent
                    anchors.leftMargin: -12
                    anchors.rightMargin: -12
                    cursorShape: Qt.PointingHandCursor
                    onClicked: calendar.toggle()
                }
            }
        }

        CalendarPopup {
            id: calendar
            screen: monitor.modelData
            today: clock.date
        }
    }
}
