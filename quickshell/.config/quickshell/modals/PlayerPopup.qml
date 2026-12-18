pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs

ModalWindow {
    id: root
    name: "player"
    dropdown: true
    cardWidth: 420
    cardHeight: col.implicitHeight + 40

    Component.onCompleted: Player.refreshVolume(false)

    function fmt(sec) {
        const s = Math.max(0, Math.floor(sec))
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0")
    }

    onKeyPressed: e => {
        if (e.key === Qt.Key_Space) { Player.toggle(); e.accepted = true }
        else if (e.key === Qt.Key_Right) { Player.next(); e.accepted = true }
        else if (e.key === Qt.Key_Left) { Player.previous(); e.accepted = true }
        else if (e.key === Qt.Key_Up) { Player.setVolume(Player.volume + 0.05); e.accepted = true }
        else if (e.key === Qt.Key_Down) { Player.setVolume(Player.volume - 0.05); e.accepted = true }
        else if (e.key === Qt.Key_L || e.key === Qt.Key_F) { Player.toggleLike(); e.accepted = true }
    }

    Column {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 20 }
        spacing: 18

        Row {
            width: col.width
            spacing: 16
            Cover { size: 104; radius: 20; anchors.verticalCenter: parent.verticalCenter; showPause: true }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: col.width - 120
                spacing: 5
                Text {
                    width: parent.width
                    text: Player.playerName || "Медиаплеер"
                    elide: Text.ElideRight
                    color: Theme.primary
                    font { family: Theme.font; pixelSize: 10; weight: Font.DemiBold; capitalization: Font.AllUppercase; letterSpacing: 1 }
                }
                Text {
                    width: parent.width
                    text: Player.title || "Ничего не играет"
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    color: Theme.text
                    font { family: Theme.font; pixelSize: 20; weight: Font.DemiBold }
                }
                Text {
                    width: parent.width
                    text: Player.artist || "Выбери трек в плеере"
                    elide: Text.ElideRight
                    color: Theme.muted
                    font { family: Theme.font; pixelSize: 13 }
                }
                Text {
                    width: parent.width
                    visible: Player.album !== "" && Player.album !== Player.title
                    text: Player.album
                    elide: Text.ElideRight
                    color: Theme.faint
                    font { family: Theme.font; pixelSize: 11 }
                }
            }
        }

        AudioVisualizer {
            width: col.width
            height: 34
            count: 24
            barWidth: (col.width - 23 * 4) / 24
            spacing: 4
            active: true
            color: Theme.primary
        }

        Column {
            width: col.width
            spacing: 6
            visible: Player.duration > 0
            Item {
                id: seek
                width: parent.width
                height: 20
                property real dragPos: -1
                readonly property real frac: dragPos >= 0 ? dragPos : Math.min(1, Player.livePosition / Math.max(1, Player.duration))
                Rectangle {
                    anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                    height: seekMouse.containsMouse || seekMouse.pressed ? 6 : 4
                    radius: height / 2
                    color: Theme.surfaceHighest
                    Behavior on height { NumberAnimation { duration: Theme.dFast } }
                    Rectangle {
                        width: Math.max(parent.height, parent.width * seek.frac)
                        height: parent.height
                        radius: height / 2
                        color: Theme.primary
                    }
                }
                Rectangle {
                    x: Math.max(0, Math.min(parent.width - width, parent.width * seek.frac - width / 2))
                    anchors.verticalCenter: parent.verticalCenter
                    width: seekMouse.containsMouse || seekMouse.pressed ? 12 : 8
                    height: width
                    radius: width / 2
                    color: Theme.primary
                    Behavior on width { NumberAnimation { duration: Theme.dFast } }
                }
                MouseArea {
                    id: seekMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPressed: e => seek.dragPos = Math.max(0, Math.min(1, e.x / width))
                    onPositionChanged: e => { if (pressed) seek.dragPos = Math.max(0, Math.min(1, e.x / width)) }
                    onReleased: { Player.seek(seek.dragPos * Player.duration); seek.dragPos = -1 }
                }
            }
            Item {
                width: parent.width
                height: 14
                Text { text: root.fmt(seek.frac * Player.duration); color: Theme.muted; font { family: Theme.font; pixelSize: 11; features: ({ "tnum": 1 }) } }
                Text { anchors.right: parent.right; text: "-" + root.fmt(Player.duration * (1 - seek.frac)); color: Theme.muted; font { family: Theme.font; pixelSize: 11; features: ({ "tnum": 1 }) } }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 16
            component Btn: Rectangle {
                id: btn
                property string icon
                property int size: 46
                property bool emphasized: false
                property color iconColor: emphasized ? Theme.primaryText : Theme.text
                signal clicked
                width: size
                height: size
                radius: size / 2
                color: emphasized ? Theme.primary : btnMouse.containsMouse ? Theme.strong : Theme.weak
                scale: btnMouse.pressed ? 0.92 : 1
                Behavior on scale { NumberAnimation { duration: Theme.dFast } }
                Behavior on color { ColorAnimation { duration: Theme.dFast } }
                Text {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: btn.icon === "" ? 2 : 0
                    text: btn.icon
                    color: btn.iconColor
                    font { family: Theme.iconFont; pixelSize: btn.size * 0.36 }
                }
                MouseArea { id: btnMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: btn.clicked() }
            }
            Btn { anchors.verticalCenter: parent.verticalCenter; icon: ""; onClicked: Player.previous() }
            Btn { anchors.verticalCenter: parent.verticalCenter; icon: Player.playing ? "" : ""; size: 60; emphasized: true; onClicked: Player.toggle() }
            Btn { anchors.verticalCenter: parent.verticalCenter; icon: ""; onClicked: Player.next() }
            Btn {
                anchors.verticalCenter: parent.verticalCenter
                icon: Player.liked ? "" : ""
                iconColor: Player.liked ? Theme.danger : Theme.text
                onClicked: Player.toggleLike()
            }
        }

        Item {
            width: col.width
            height: 24
            Text {
                id: volLow
                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                text: ""
                color: Theme.muted
                font { family: Theme.iconFont; pixelSize: 13 }
            }
            Item {
                id: volume
                anchors { left: volLow.right; leftMargin: 12; right: volHigh.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                height: 20
                Rectangle {
                    anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                    height: volMouse.containsMouse || volMouse.pressed ? 6 : 4
                    radius: height / 2
                    color: Theme.surfaceHighest
                    Rectangle {
                        width: Math.max(parent.height, parent.width * Math.min(1, Player.volume))
                        height: parent.height
                        radius: height / 2
                        color: Theme.primary
                    }
                }
                MouseArea {
                    id: volMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPressed: e => Player.setVolume(e.x / width)
                    onPositionChanged: e => { if (pressed) Player.setVolume(e.x / width) }
                    onWheel: w => Player.setVolume(Player.volume + (w.angleDelta.y > 0 ? 0.05 : -0.05))
                }
            }
            Text {
                id: volHigh
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                text: ""
                color: Theme.muted
                font { family: Theme.iconFont; pixelSize: 13 }
            }
        }
    }
}
