import QtQuick
import qs.components

// El calendario dentro del panel de vidrio.
GlassPopup {
    id: root
    property date today: new Date()

    name: "calendar"
    cardWidth: calendar.implicitWidth
    cardHeight: calendar.implicitHeight
    onOpening: calendar.reset()

    content: Calendar {
        id: calendar
        anchors.fill: parent
        today: root.today
        onPicked: root.close()
    }
}
