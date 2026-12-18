import QtQuick
import qs

Rectangle {
    default property alias content: row.data
    implicitWidth: row.implicitWidth + 24
    implicitHeight: Theme.barHeight
    radius: Theme.radius
    color: Theme.glass
    border.width: 1
    border.color: Theme.rimSoft
    Behavior on color { ColorAnimation { duration: Theme.dBase } }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 12
    }
}
