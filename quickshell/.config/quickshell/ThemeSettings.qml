import QtQuick
import qs

Column {
    id: root
    width: parent?.width ?? 0
    spacing: 16
    property string editing: "primary"

    readonly property var roles: [
        { id: "primary", label: "Основной акцент" },
        { id: "accent", label: "Второй акцент" },
        { id: "background", label: "Фон" },
        { id: "surface", label: "Панели и окна" },
        { id: "surfaceHigh", label: "Карточки" },
        { id: "surfaceHighest", label: "Кнопки и выделение" },
        { id: "text", label: "Основной текст" },
        { id: "muted", label: "Вторичный текст" },
        { id: "faint", label: "Приглушённый текст" },
        { id: "border", label: "Границы" },
        { id: "success", label: "Успех" },
        { id: "warning", label: "Предупреждение" },
        { id: "danger", label: "Ошибка" }
    ]
    readonly property var samples: [
        "#d0bcff", "#b7a4d6", "#efb2c7", "#f2b8b5",
        "#a7c9ef", "#91d5e8", "#abd8bd", "#e8c787",
        "#e8e7e9", "#aaa7ae", "#7a777d", "#3f3e41",
        "#181819", "#222223", "#f5f2f5", "#80658f"
    ]

    component Action: Rectangle {
        id: action
        property string label
        property bool active: false
        signal clicked
        width: labelText.implicitWidth + 24
        height: 34
        radius: 17
        color: active ? Theme.primary : mouse.containsMouse ? Theme.strong : Theme.weak
        border { width: 1; color: active ? Theme.primary : "transparent" }
        Behavior on color { ColorAnimation { duration: Theme.dFast } }
        Text {
            id: labelText
            anchors.centerIn: parent
            text: action.label
            color: action.active ? Theme.primaryText : Theme.text
            font { family: Theme.font; pixelSize: 12; weight: Font.Medium }
        }
        MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: action.clicked() }
    }

    Column {
        width: root.width
        spacing: 10
        Text {
            text: "Готовая тема"
            color: Theme.text
            font { family: Theme.font; pixelSize: 14; weight: Font.DemiBold }
        }
        Flow {
            width: root.width
            spacing: 10
            Repeater {
                model: Theme.presets
                Rectangle {
                    id: presetCard
                    required property var modelData
                    readonly property bool selected: Theme.preset === modelData.id
                    width: (root.width - 20) / 3
                    height: 72
                    radius: Theme.radiusMedium
                    color: selected ? Theme.alpha(Theme.primary, 0.12) : presetMouse.containsMouse ? Theme.strong : Theme.weak
                    border { width: 1; color: selected ? Theme.primary : Theme.rimSoft }
                    Behavior on color { ColorAnimation { duration: Theme.dFast } }
                    Row {
                        anchors { left: parent.left; top: parent.top; margins: 12 }
                        spacing: 5
                        Repeater {
                            model: presetCard.modelData.colors
                            Rectangle {
                                required property color modelData
                                width: 16; height: 16; radius: 8
                                color: modelData
                                border { width: 1; color: Theme.rimSoft }
                            }
                        }
                        Text {
                            visible: presetCard.selected
                            anchors.verticalCenter: parent.verticalCenter
                            text: ""
                            color: Theme.primary
                            font { family: Theme.iconFont; pixelSize: 12 }
                        }
                    }
                    Column {
                        anchors { left: parent.left; bottom: parent.bottom; margins: 12 }
                        Text { text: presetCard.modelData.name; color: Theme.text; font { family: Theme.font; pixelSize: 13; weight: Font.DemiBold } }
                        Text { text: presetCard.modelData.note; color: Theme.muted; font { family: Theme.font; pixelSize: 10 } }
                    }
                    MouseArea { id: presetMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Theme.setPreset(presetCard.modelData.id) }
                }
            }
        }
    }

    Column {
        width: root.width
        spacing: 6
        Text {
            text: "Цвета по элементам"
            color: Theme.text
            font { family: Theme.font; pixelSize: 14; weight: Font.DemiBold }
        }
        Text {
            text: "Выбери элемент, затем образец или введи #RRGGBB."
            color: Theme.muted
            font { family: Theme.font; pixelSize: 11 }
        }
        Repeater {
            model: root.roles
            Rectangle {
                id: roleRow
                required property var modelData
                readonly property bool selected: root.editing === modelData.id
                readonly property bool overridden: Theme.overrides[modelData.id] !== undefined
                width: root.width
                height: 38
                radius: Theme.radiusSmall
                color: selected ? Theme.strong : roleMouse.containsMouse ? Theme.weak : "transparent"
                Rectangle {
                    id: swatch
                    anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                    width: 22; height: 22; radius: 11
                    color: Theme[roleRow.modelData.id]
                    border { width: 1; color: Theme.rimSoft }
                }
                Text {
                    anchors { left: swatch.right; leftMargin: 12; verticalCenter: parent.verticalCenter }
                    text: roleRow.modelData.label
                    color: Theme.text
                    font { family: Theme.font; pixelSize: 12; weight: roleRow.selected ? Font.DemiBold : Font.Normal }
                }
                Text {
                    anchors { right: valueText.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    visible: roleRow.overridden
                    text: "изменён"
                    color: Theme.primary
                    font { family: Theme.font; pixelSize: 10 }
                }
                Text {
                    id: valueText
                    anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                    text: Theme.hex(roleRow.modelData.id)
                    color: Theme.muted
                    font { family: Theme.font; pixelSize: 11 }
                }
                MouseArea { id: roleMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.editing = roleRow.modelData.id }
            }
        }
    }

    Rectangle {
        width: root.width
        height: editorColumn.implicitHeight + 24
        radius: Theme.radiusMedium
        color: Theme.weak
        border { width: 1; color: Theme.rimSoft }
        Column {
            id: editorColumn
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
            spacing: 12
            Item {
                width: parent.width
                height: 36
                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.roles.find(role => role.id === root.editing)?.label ?? root.editing
                    color: Theme.text
                    font { family: Theme.font; pixelSize: 13; weight: Font.DemiBold }
                }
                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    Rectangle {
                        width: 128; height: 34; radius: 10
                        color: Theme.surfaceHigh
                        border { width: 1; color: hexInput.activeFocus ? Theme.primary : Theme.rimSoft }
                        TextInput {
                            id: hexInput
                            anchors { fill: parent; margins: 9 }
                            verticalAlignment: TextInput.AlignVCenter
                            text: Theme.hex(root.editing)
                            color: Theme.text
                            selectionColor: Theme.primary
                            selectedTextColor: Theme.primaryText
                            maximumLength: 7
                            inputMethodHints: Qt.ImhNoPredictiveText
                            font { family: "Noto Sans Mono, monospace"; pixelSize: 12 }
                            onEditingFinished: {
                                if (/^#[0-9a-fA-F]{6}$/.test(text)) Theme.setColor(root.editing, text)
                                else text = Theme.hex(root.editing)
                            }
                        }
                        MouseArea { anchors.fill: parent; onClicked: hexInput.forceActiveFocus() }
                    }
                    Action { label: "Сбросить"; onClicked: Theme.resetColor(root.editing) }
                }
            }
            Flow {
                width: parent.width
                spacing: 8
                Repeater {
                    model: root.samples
                    Rectangle {
                        required property color modelData
                        width: 30; height: 30; radius: 10
                        color: modelData
                        border { width: sampleMouse.containsMouse ? 2 : 1; color: sampleMouse.containsMouse ? Theme.text : Theme.rimSoft }
                        MouseArea { id: sampleMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Theme.setColor(root.editing, modelData) }
                    }
                }
            }
            Row {
                spacing: 8
                Action { label: "Сбросить все цвета"; onClicked: Theme.resetColors() }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Синхронно: Quickshell · Mango · Alacritty · GTK · Starship"
                    color: Theme.faint
                    font { family: Theme.font; pixelSize: 10 }
                }
            }
        }
    }
}
