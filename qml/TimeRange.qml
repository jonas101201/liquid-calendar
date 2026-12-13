import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "Calendar.js" as Cal
import "Theme.js" as Theme

ColumnLayout {
    id: range
    required property color ink
    required property color muted
    required property color accent
    required property color field
    required property color line
    property alias start: fromField.text
    property alias end: toField.text
    property int lastDuration: 60
    readonly property int first: Cal.clockMinutes(start)
    readonly property int last: Cal.clockMinutes(end)
    readonly property int minutes: first < 0 || last < 0 ? -1 : last - first + (last <= first ? 1440 : 0)
    readonly property string error: minutes < 0 ? "Enter both times in HH:MM format."
        : minutes < 5 ? "Choose an end at least 5 minutes after the start." : ""
    signal pick(bool ending)
    spacing: 4

    function load(time, duration) {
        start = time
        end = Cal.endTime(time, duration)
        lastDuration = duration
    }
    function moveStart(time) {
        start = time
        if (Cal.clockMinutes(time) >= 0) end = Cal.endTime(time, lastDuration)
    }
    function setEnd(time) {
        end = time
        if (minutes >= 5) lastDuration = minutes
    }

    component ClockField: GlassTextField {
        Layout.fillWidth: true
        Layout.preferredWidth: 90
        Layout.minimumWidth: 62
        inkColor: range.ink
        mutedColor: range.muted
        accentColor: range.accent
        fieldColor: range.field
        lineColor: range.line
        maximumLength: 5
        selectByMouse: true
        placeholderText: "HH:MM"
        font.pixelSize: 14
        font.features: ({"tnum":1})
        horizontalAlignment: TextInput.AlignHCenter
        onActiveFocusChanged: if (activeFocus) selectAll()
    }
    component ClockButton: ToolButton {
        required property bool ending
        Accessible.name: ending ? "Choose end time" : "Choose start time"
        implicitWidth: 32
        implicitHeight: 36
        background: Rectangle {
            radius: 8
            color: parent.hovered ? range.field : "transparent"
            border.color: parent.visualFocus ? range.accent : "transparent"
            LyvenIcon {anchors.centerIn:parent; glyph:Theme.paths.clock; ink:range.ink}
        }
        onClicked: range.pick(ending)
    }
    RowLayout {
        spacing: 8
        ColumnLayout {
            Layout.fillWidth: true
            Label {text: "From"; color: range.muted; font.pixelSize:Theme.type.caption}
            RowLayout {
                spacing: 2
                ClockField {id: fromField; Accessible.name: "Start time"; onTextEdited: range.moveStart(text)}
                ClockButton {ending: false}
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            Label {text: range.minutes > 0 && range.last <= range.first ? "To · next day" : "To"; color: range.muted; font.pixelSize:Theme.type.caption}
            RowLayout {
                spacing: 2
                ClockField {id: toField; Accessible.name: "End time"; onTextEdited: range.setEnd(text)}
                ClockButton {ending: true}
            }
        }
    }
}
