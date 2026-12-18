import QtQuick
import Quickshell
import Quickshell.Wayland
import qs

PanelWindow {
    screen: Demo.active ? Demo.targetScreen() : Theme.primaryScreen()
    anchors.top: true
    margins.top: 76
    implicitWidth: 124
    implicitHeight: 54
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "qs-osd-layout"
    WlrLayershell.layer: WlrLayer.Overlay
    mask: Region {}

    Glass {
        id: pill
        anchors.fill: parent
        radius: 18
        color: Theme.glassStrong
        property bool entered: false
        Component.onCompleted: entered = true
        scale: entered && Mango.osdShown ? 1 : 0.96
        opacity: entered && Mango.osdShown ? 1 : 0
        Behavior on scale { NumberAnimation { duration: Mango.osdShown ? Theme.dBase : Theme.dExit; easing.type: Mango.osdShown ? Easing.OutCubic : Easing.InCubic } }
        Behavior on opacity { NumberAnimation { duration: Mango.osdShown ? Theme.dFast : Theme.dExit } }

        Row {
            anchors.centerIn: parent
            spacing: 10
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Mango.layoutShort
                color: Theme.text
                font { family: Theme.font; pixelSize: 24; weight: Font.Bold; letterSpacing: 1 }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Mango.layoutName
                color: Theme.muted
                font { family: Theme.font; pixelSize: 11; weight: Font.Medium }
            }
        }
    }
}
