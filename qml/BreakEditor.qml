import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "Calendar.js" as Cal
import "Theme.js" as Theme

ColumnLayout {
    id: breaks
    required property var colors
    required property string startTime
    required property int duration
    readonly property int count: rows.count
    readonly property var nextGap: {
        var values = ranges()
        if (!values) return null
        var start = 0, best = null
        for (var i = 0; i <= values.length; i++) {
            var end = i === values.length ? duration : values[i].offset
            var space = end-start
            if (space >= 3 && (!best || space > best.space))
                best = {start:start, space:space}
            if (i < values.length) start = values[i].offset + values[i].minutes
        }
        return best
    }
    readonly property bool canAdd: nextGap !== null
    spacing: 6
    ListModel { id: rows }

    function load(event) {
        rows.clear()
        if (!event) return
        for (var pause of event.breaks || [])
            appendTimes(event.time, pause.offset, pause.minutes)
    }
    function appendTimes(start, offset, minutes) {
        rows.append({begin: Cal.endTime(start, offset), finish: Cal.endTime(start, offset + minutes)})
    }
    function add() {
        if (!nextGap) return
        var length = Math.min(15, nextGap.space-2)
        appendTimes(startTime, nextGap.start+Math.floor((nextGap.space-length)/2), length)
    }
    function ranges() {
        var start = Cal.clockMinutes(startTime)
        var result = []
        for (var i = 0; i < count; ++i) {
            var row = rows.get(i)
            var first = Cal.clockMinutes(row.begin)
            var last = Cal.clockMinutes(row.finish)
            if (start < 0 || first < 0 || last < 0) return null
            result.push({offset: (first-start+1440)%1440, minutes: (last-first+1440)%1440})
        }
        result.sort(function(a,b) { return a.offset-b.offset })
        return Cal.validBreaks(result,duration) ? result : null
    }
    function writeTo(event) {
        var values = event.allDay || !event.time ? [] : ranges()
        if (values === null) return "Enter valid HH:MM breaks inside the event, without overlaps."
        if (values.length) event.breaks = values
        else delete event.breaks
        return ""
    }
    component ClockInput: GlassTextField {
        Layout.fillWidth: true; Layout.minimumWidth: 62; Layout.preferredWidth: 90
        maximumLength: 5; placeholderText: "HH:MM"
        font.pixelSize: Theme.type.body; font.features: ({"tnum":1})
        horizontalAlignment: TextInput.AlignHCenter
        selectByMouse: true
        onActiveFocusChanged: if (activeFocus) selectAll()
        inkColor: breaks.colors.ink; mutedColor: breaks.colors.muted
        accentColor: breaks.colors.ink; lineColor: breaks.colors.line; fieldColor: breaks.colors.field
    }
    Repeater {
        model: rows
        delegate: RowLayout {
            id: row
            required property int index
            required property string begin
            required property string finish
            Layout.fillWidth: true
            Label {text: "Break"; color: breaks.colors.muted; font.pixelSize: Theme.type.caption}
            ClockInput {
                objectName: "breakStart" + row.index
                text: row.begin
                Accessible.name: "Break " + (row.index + 1) + " start"
                onTextEdited: rows.setProperty(row.index, "begin", text)
            }
            Label {text: "–"; color: breaks.colors.muted}
            ClockInput {
                objectName: "breakEnd" + row.index
                text: row.finish
                Accessible.name: "Break " + (row.index + 1) + " end"
                onTextEdited: rows.setProperty(row.index, "finish", text)
            }
            ToolButton {
                objectName: "removeBreak" + row.index
                text: "×"; font.pixelSize: 20
                Accessible.name: "Remove break " + (row.index + 1)
                implicitWidth:34; implicitHeight:34
                palette.buttonText: hovered ? breaks.colors.ink : breaks.colors.muted
                background: Rectangle {
                    radius:8
                    color:parent.hovered ? breaks.colors.field : "transparent"
                    border.color:parent.visualFocus ? breaks.colors.ink : "transparent"
                }
                onClicked: rows.remove(row.index)
            }
        }
    }
    Label {
        Layout.fillWidth: true; wrapMode: Text.Wrap
        visible: breaks.count > 0 && breaks.ranges() === null
        text: "Breaks must be inside the event and cannot overlap."
        color: breaks.colors.ink; font.pixelSize: Theme.type.caption
    }
}
