import QtQuick
import qs

Item {
    id: root
    property string icon
    property color color: Theme.text
    signal clicked
    signal rightClicked
    implicitWidth: 30
    implicitHeight: 30
    anchors.verticalCenter: parent?.verticalCenter

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: mouse.pressed ? Theme.strong : mouse.containsMouse ? Theme.weak : "transparent"
        scale: mouse.pressed ? 0.92 : 1
        Behavior on color { ColorAnimation { duration: Theme.dFast } }
        Behavior on scale { NumberAnimation { duration: Theme.dFast } }
        Text {
            anchors.centerIn: parent
            text: root.icon
            color: root.color
            font { family: Theme.iconFont; pixelSize: 16 }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => e.button === Qt.RightButton ? root.rightClicked() : root.clicked()
    }
}
