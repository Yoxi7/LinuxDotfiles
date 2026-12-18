pragma Singleton
import QtQuick
import Quickshell

// Какой оверлей открыт. calendar/system/network — совместимые имена вкладок центра управления.
// Закрытый оверлей не существует вовсе: LazyLoader в shell.qml уничтожает окно.
// toggleAt — открыть под кнопкой бара: x центра кнопки на экране и сам экран.
Singleton {
    id: root
    property string active: ""
    property bool closing: false        // идёт анимация ухода: окно ещё есть, но уже гаснет
    property real anchorX: -1           // -1 — обычное место (по центру / справа)
    property var anchorScreen: null

    function normalize(name: string): string {
        if (name === "calendar") { Session.ccTab = 1; return "control" }
        if (name === "system") { Session.ccTab = 2; return "control" }
        if (name === "network") { Session.ccTab = 0; return "control" }
        return name
    }
    function toggle(name: string): void {
        const target = normalize(name)
        if (active === target && !closing) { close(); return }
        anchorX = -1
        anchorScreen = null
        open(target)
    }
    function toggleAt(name: string, x: real, screen: var): void {
        const target = normalize(name)
        if (active === target && !closing) { close(); return }
        anchorX = x
        anchorScreen = screen
        open(target)
    }
    function open(name: string): void {
        exit.stop()
        closing = false
        active = normalize(name)
    }
    function openOn(name: string, screenName: string): void {
        anchorX = -1
        anchorScreen = Quickshell.screens.find(s => s.name === screenName) ?? null
        open(name)
    }
    // окно плавно уходит, и только потом разгружается
    function close(): void {
        if (active === "" || closing) return
        closing = true
        exit.restart()
    }
    Timer {
        id: exit
        interval: Theme.dExit + 20
        onTriggered: { root.active = ""; root.closing = false }
    }
}
