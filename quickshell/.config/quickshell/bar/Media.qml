import QtQuick
import Quickshell
import qs

Item {
    id: root
    readonly property string label: Player.label.length > 42 ? Player.label.slice(0, 41) + "…" : Player.label
    visible: label !== ""
    anchors.verticalCenter: parent?.verticalCenter
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row
        spacing: 9
        anchors.verticalCenter: parent.verticalCenter
        Cover { size: 24; radius: 8; anchors.verticalCenter: parent.verticalCenter; showPause: true }
        AudioVisualizer {
            width: 17
            height: 16
            count: 4
            barWidth: 2
            spacing: 1
            active: root.visible
            color: Player.playing ? Theme.primary : Theme.faint
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            text: root.label
            color: Player.playing ? Theme.text : Theme.muted
            font { family: Theme.font; pixelSize: 12; weight: Font.Medium }
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: e => {
            if (e.button === Qt.RightButton) Player.next()
            else if (e.button === Qt.MiddleButton) Player.toggle()
            else {
                const p = mapToItem(null, width / 2, 0)
                Modal.toggleAt("player", p.x + 10, QsWindow.window?.screen ?? null)
            }
        }
        onWheel: w => Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/cider-vol", w.angleDelta.y > 0 ? "up" : "down"])
    }
}
