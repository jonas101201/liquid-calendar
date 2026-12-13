import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "Theme.js" as Theme

Button {
    id: control
    required property string value
    required property string label
    required property var colors
    property color inheritedColor: colors.muted
    property bool allowReset: false
    property bool animate: true
    signal chosen(string hex)
    implicitWidth: 42
    implicitHeight: 36
    Accessible.name: label
    ToolTip.visible: hovered
    ToolTip.text: label + " · " + (value || "Automatic")
    background: Rectangle {
        radius: 9
        color: control.hovered ? control.colors.lifted : control.colors.field
        border.color: control.visualFocus ? control.colors.ink : control.colors.line
        Rectangle {
            anchors.centerIn: parent
            width: 18; height: 18; radius: 9
            color: control.value || control.inheritedColor
            border.color: control.colors.line
        }
    }
    onClicked: {
        hexField.text = value || String(inheritedColor)
        picker.open()
        hexField.forceActiveFocus()
        hexField.selectAll()
    }
    GlassPopup {
        id: picker
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(320, parent ? parent.width - 16 : 320)
        modal: true; focus: true; padding: 16
        motionEnabled: control.animate
        readonly property string hex: "#" + hexField.text.trim().replace(/^#/, "").toLowerCase()
        readonly property bool valid: /^#[0-9a-f]{6}$/.test(hex)
        function apply(value) {
            close()
            control.chosen(value)
        }
        background: Rectangle { radius: 16; color: control.colors.panel; border.color: control.colors.line }
        component Choice: Button {
            id: choice
            implicitHeight: 36
            contentItem: Text {
                text: choice.text; font.pixelSize: Theme.type.body
                color: control.colors.ink; opacity: choice.enabled ? 1 : .45
                verticalAlignment: Text.AlignVCenter; horizontalAlignment: Text.AlignHCenter
            }
            background: Rectangle {
                radius: 8; color: choice.hovered ? control.colors.lifted : control.colors.field
                border.color: choice.visualFocus ? control.colors.ink : control.colors.line
            }
        }
        contentItem: ColumnLayout {
            spacing: 12
            Label {
                text: control.label; textFormat: Text.PlainText
                Layout.fillWidth: true; elide: Text.ElideRight
                font.pixelSize: Theme.type.title; font.weight: Font.DemiBold; color: control.colors.ink
            }
            GridLayout {
                columns: 6; columnSpacing: 4; rowSpacing: 4
                Layout.fillWidth: true
                Repeater {
                    model: ["#929292","#508ede","#32a681","#da8b35","#db6060","#349eb6",
                            "#ef405f","#887dbb","#bc8967","#e54bd3","#379dcd","#ecc237"]
                    delegate: ToolButton {
                        id: swatch
                        required property string modelData
                        Layout.fillWidth: true; Layout.preferredHeight: 34
                        Accessible.name: modelData
                        onClicked: hexField.text = modelData
                        background: Rectangle {
                            anchors.centerIn: parent; width: 30; height: 30; radius: 15
                            color: swatch.modelData
                            border.color: swatch.visualFocus || swatch.hovered ? control.colors.ink : control.colors.line
                            Text {anchors.centerIn:parent; visible:picker.hex===swatch.modelData; text:"✓"; color:Theme.onColor(parent.color)}
                        }
                    }
                }
            }
            RowLayout {
                Rectangle {
                    width: 30; height: 30; radius: 8; border.color: control.colors.line
                    color: picker.valid ? picker.hex : "transparent"
                }
                GlassTextField {
                    id: hexField
                    objectName: "hexColorInput"
                    Layout.fillWidth: true
                    Accessible.name: "HEX color"
                    placeholderText: "#RRGGBB"
                    font.pixelSize: Theme.type.body
                    inkColor: control.colors.ink; mutedColor: control.colors.muted
                    accentColor: control.colors.ink; fieldColor: control.colors.field; lineColor: control.colors.line
                    onAccepted: if (picker.valid) picker.apply(picker.hex)
                }
            }
            Label {visible:!picker.valid; color:control.colors.muted; text:"Use six hex digits, e.g. #2796BF."}
            RowLayout {
                Choice {text:"Reset"; visible:control.allowReset; onClicked:picker.apply("")}
                Item {Layout.fillWidth:true}
                Choice {text:"Cancel"; onClicked:picker.close()}
                Choice {text:"Apply"; enabled:picker.valid; onClicked:picker.apply(picker.hex)}
            }
        }
    }
}
