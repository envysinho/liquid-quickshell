import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.modules.calendar
import qs.modules.launcher
import qs.theme

// Barra superior transparente, al estilo de macOS, una por monitor:
// menús a la izquierda, hora al centro, fecha a la derecha.
Scope {
    id: root

    // Monitor donde está abierto el buscador; vacío si está cerrado.
    property string searchScreen: ""

    // Lo dispara Hyprland: bind a global("quickshell:search").
    GlobalShortcut {
        name: "search"
        description: "Buscar aplicaciones en la barra"
        onPressed: root.searchScreen = root.searchScreen === ""
            ? (Hyprland.focusedMonitor?.name ?? Quickshell.screens[0].name) : ""
    }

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
                id: bar
                readonly property bool searching: root.searchScreen === monitor.modelData.name

                screen: monitor.modelData
                WlrLayershell.keyboardFocus: searching ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

                anchors {
                    top: true
                    left: true
                    right: true
                }

                implicitHeight: Theme.barHeight
                exclusiveZone: Theme.barReserved
                color: "transparent"

                // Clic en un hueco de la barra: cierra el buscador.
                MouseArea {
                    anchors.fill: parent
                    enabled: bar.searching
                    onClicked: root.searchScreen = ""
                }

                // Menús de momento sin acción.
                Row {
                    x: Theme.barPadding
                    height: parent.height
                    spacing: 22

                    BarText { text: "Home"; font.weight: Font.Bold }
                    BarText { text: "Apps" }
                    BarText { text: "Music" }
                }

                // Hora al centro: clic para abrir el calendario.
                Item {
                    anchors.centerIn: parent
                    width: time.width
                    height: parent.height
                    enabled: !bar.searching

                    // Sale al abrir el buscador y vuelve cuando la píldora ya se recogió.
                    opacity: bar.searching ? 0 : 1
                    scale: bar.searching ? 0.7 : 1
                    Behavior on opacity {
                        SequentialAnimation {
                            PauseAnimation { duration: bar.searching ? 0 : 140 }
                            NumberAnimation { duration: 160 }
                        }
                    }
                    Behavior on scale {
                        NumberAnimation {
                            duration: 300
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.springCurve
                        }
                    }

                    BarText {
                        id: time
                        font.weight: Font.Bold
                        // La hora en bold; AM/PM con el peso normal de la barra.
                        textFormat: Text.RichText
                        text: clock.date.toLocaleString(Qt.locale("en_US"), "h:mm AP")
                            .replace(/(AM|PM)/, '<span style="font-weight:500">$1</span>')
                        font.features: ({ "tnum": 1 })
                    }

                    MouseArea {
                        anchors.fill: parent
                        anchors.leftMargin: -12
                        anchors.rightMargin: -12
                        cursorShape: Qt.PointingHandCursor
                        onClicked: calendar.toggle()
                    }
                }

                SearchPill {
                    anchors.fill: parent
                    open: bar.searching
                    screenSize: Qt.size(monitor.modelData.width, monitor.modelData.height)
                    onCloseRequested: root.searchScreen = ""
                }

                BarText {
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.barPadding
                    text: clock.date.toLocaleString(Qt.locale("en_US"), "ddd MMM d")
                }
            }

            // Zona transparente bajo la barra: un clic fuera cierra el buscador.
            PanelWindow {
                screen: monitor.modelData
                visible: bar.searching
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.namespace: "quickshell-search-outside"
                margins.top: Theme.barHeight

                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.searchScreen = ""
                }
            }

            CalendarPopup {
                id: calendar
                screen: monitor.modelData
                today: clock.date
            }
        }
    }
}
