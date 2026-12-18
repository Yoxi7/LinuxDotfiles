import QtQuick
import Quickshell.Services.Pipewire
import qs

Item {
    id: root
    property bool active: true
    property int count: 5
    property real barWidth: 3
    property real spacing: 3
    property color color: Theme.primary
    property real energy: 0
    property real phase: 0
    implicitWidth: count * barWidth + (count - 1) * spacing
    implicitHeight: 20

    PwNodePeakMonitor {
        id: monitor
        node: Pipewire.defaultAudioSink
        enabled: root.active && Player.playing && Pipewire.defaultAudioSink !== null
    }

    Timer {
        interval: 40
        repeat: true
        running: root.active
        onTriggered: {
            const target = Player.playing ? Math.min(1, Math.sqrt(monitor.peak) * 1.45) : 0
            root.energy += (target - root.energy) * (target > root.energy ? 0.42 : 0.14)
            root.phase += 0.42
        }
    }

    Row {
        anchors.centerIn: parent
        spacing: root.spacing
        Repeater {
            model: root.count
            Rectangle {
                required property int index
                readonly property real wave: (Math.sin(root.phase - index * 0.82) + 1) / 2
                readonly property real level: Math.max(0, Math.min(1, root.energy * (0.5 + wave * 0.7)))
                width: root.barWidth
                height: Math.max(2, root.height * (0.10 + level * 0.90))
                anchors.verticalCenter: parent.verticalCenter
                radius: width / 2
                color: root.color
                opacity: 0.45 + level * 0.55
            }
        }
    }
}
