pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string themeCtl: Quickshell.env("HOME") + "/.local/bin/qs-theme"
    readonly property bool dark: palette.dark
    readonly property string preset: palette.preset
    readonly property string presetName: palette.presetName
    readonly property var overrides: settings.custom

    readonly property color background: palette.background
    property color surface: palette.surface
    readonly property color surfaceHigh: palette.surfaceHigh
    readonly property color surfaceHighest: palette.surfaceHighest
    property color primary: palette.primary
    property color accent: palette.accent
    readonly property color primaryText: palette.primaryText
    readonly property color accentText: palette.accentText
    property color text: palette.text
    readonly property color muted: palette.muted
    readonly property color faint: palette.faint
    readonly property color border: palette.border
    readonly property color danger: palette.danger
    readonly property color success: palette.success
    readonly property color warning: palette.warning

    readonly property color glass: alpha(surface, Session.blurOff ? 0.98 : 0.90)
    readonly property color glassStrong: alpha(surface, Session.blurOff ? 0.99 : 0.96)
    readonly property color rim: alpha(border, 0.72)
    readonly property color rimSoft: alpha(border, 0.52)
    readonly property color glint: "transparent"
    readonly property color sheen: "transparent"
    readonly property color base: primaryText
    readonly property color weak: alpha(surfaceHighest, dark ? 0.48 : 0.68)
    readonly property color strong: alpha(surfaceHighest, 0.90)
    readonly property color selected: primary
    readonly property color dim: "transparent"

    readonly property string font: "Noto Sans, sans-serif"
    readonly property string iconFont: "Font Awesome 6 Free, Font Awesome 5 Free, FontAwesome, MedeoMono Nerd Font Mono, monospace"
    readonly property int fontSize: 13
    readonly property int dFast: 120
    readonly property int dBase: 200
    readonly property int dSlow: 320
    readonly property int dExit: 140
    readonly property int radiusSmall: 12
    readonly property int radiusMedium: 16
    readonly property int radius: 20
    readonly property int radiusLarge: 28
    readonly property int barHeight: 40

    readonly property var presets: [
        { id: "graphite", name: "Графит", note: "нейтральный", colors: ["#111115", "#b7a4d6", "#a9d7b6"] },
        { id: "dynamic-dark", name: "Обои", note: "тёмная", colors: ["#17131b", "#d0bcff", "#a9d7b6"] },
        { id: "dynamic-light", name: "Обои", note: "светлая", colors: ["#f7f2fa", "#6750a4", "#27653a"] },
        { id: "sakura", name: "Сакура", note: "розовая", colors: ["#191116", "#efb2c7", "#a9d7b6"] },
        { id: "ocean", name: "Океан", note: "синяя", colors: ["#10161c", "#a7c9ef", "#a9d7b6"] },
        { id: "forest", name: "Лес", note: "зелёная", colors: ["#101713", "#abd8bd", "#e8c787"] },
        { id: "paper", name: "Бумага", note: "светлая", colors: ["#f5f2f5", "#80658f", "#27653a"] }
    ]

    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
    function hex(role) {
        const c = root[role]
        const part = v => Math.round(v * 255).toString(16).padStart(2, "0")
        return "#" + part(c.r) + part(c.g) + part(c.b)
    }
    function run(args) { Quickshell.execDetached([themeCtl].concat(args)) }
    function setPreset(id) { run(["preset", id]) }
    function setColor(role, value) { run(["color", role, value]) }
    function resetColor(role) { run(["reset-color", role]) }
    function resetColors() { run(["reset"]) }
    function updateWallpaper(path) { run(path ? ["wallpaper", path] : ["wallpaper"]) }

    Component.onCompleted: Quickshell.execDetached([themeCtl, "sync"])

    FileView {
        path: Quickshell.env("HOME") + "/.cache/qs-lite/theme.json"
        watchChanges: true
        blockLoading: true
        printErrors: false
        onFileChanged: reload()
        JsonAdapter {
            id: palette
            property bool dark: true
            property string preset: "graphite"
            property string presetName: "Графит"
            property string background: "#111115"
            property string surface: "#17161b"
            property string surfaceHigh: "#201f25"
            property string surfaceHighest: "#2b2930"
            property string primary: "#d2c4e3"
            property string accent: "#b7a4d6"
            property string primaryText: "#211c27"
            property string accentText: "#211c27"
            property string text: "#e7e5e9"
            property string muted: "#aaa7ae"
            property string faint: "#7d7982"
            property string border: "#37343c"
            property string danger: "#ffb4ab"
            property string success: "#a9d7b6"
            property string warning: "#e8c787"
        }
    }

    FileView {
        path: Quickshell.env("HOME") + "/.local/state/qs-lite-theme.json"
        watchChanges: true
        blockLoading: true
        printErrors: false
        onFileChanged: reload()
        JsonAdapter {
            id: settings
            property string preset: "graphite"
            property string seed: "#b7a4d6"
            property var custom: ({})
        }
    }

    Behavior on primary { ColorAnimation { duration: 240 } }
    Behavior on accent { ColorAnimation { duration: 240 } }
    Behavior on surface { ColorAnimation { duration: 240 } }
    Behavior on text { ColorAnimation { duration: 240 } }

    function plural(n, one, few, many) {
        const a = Math.abs(n) % 100, b = a % 10
        return a > 10 && a < 20 ? many : b === 1 ? one : b >= 2 && b <= 4 ? few : many
    }

    readonly property string primaryMonitor: Quickshell.screens[0]?.name ?? "eDP-1"
    function primaryScreen() { return Quickshell.screens.find(s => s.name === primaryMonitor) ?? Quickshell.screens[0] }
}
