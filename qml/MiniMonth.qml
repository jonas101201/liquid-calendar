import QtQuick
import QtQuick.Controls
import "Calendar.js" as Cal

Column {
    id: month
    required property string selected
    required property color ink
    required property color muted
    required property color panel
    required property color hoverColor
    required property date today
    required property bool compact
    signal picked(string day)

    property date page: Cal.month(Cal.parse(selected), 0)
    readonly property date first: Cal.monday(page)
    readonly property string weekStart: Cal.key(Cal.monday(Cal.parse(selected)))
    readonly property int cellHeight: compact ? 26 : 32
    onSelectedChanged: page = Cal.month(Cal.parse(selected), 0)
    spacing: 4

    component Arrow: ToolButton {
        required property int step
        width: 32
        height: 32
        enabled: !!Cal.parse(Cal.key(Cal.month(month.page, step)))
        Accessible.name: step < 0 ? "Previous month" : "Next month"
        onClicked: month.page = Cal.month(month.page, step)
        contentItem: Label {
            text: parent.step < 0 ? "‹" : "›"
            font.pixelSize: 22
            color: month.ink
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: 7
            color: parent.hovered ? month.hoverColor : "transparent"
            border.width: parent.visualFocus ? 2 : 0
            border.color: month.ink
        }
    }

    Row {
        Label {
            width: month.width - 64
            height: 32
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: month.width < 200 ? 14 : 16
            font.weight: Font.DemiBold
            color: month.ink
            text: month.page.toLocaleDateString(Qt.locale("en_GB"), month.width < 200 ? "MMM yyyy" : "MMMM yyyy")
        }
        Arrow {step: -1}
        Arrow {step: 1}
    }
    Grid {
        columns: 7
        Repeater {
            model: ["Mo","Tu","We","Th","Fr","Sa","Su"]
            Label {
                required property string modelData
                text: modelData
                width: month.width / 7
                height: month.cellHeight
                color: month.muted
                font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
        Repeater {
            model: 42
            AbstractButton {
                id: cell
                required property int index
                readonly property date day: Cal.add(month.first, index)
                readonly property string keyDate: Cal.key(day)
                readonly property bool chosen: keyDate === month.selected
                readonly property bool current: keyDate === Cal.key(month.today)
                width: month.width / 7
                height: month.cellHeight
                enabled: !!Cal.parse(keyDate)
                Accessible.name: keyDate
                onClicked: month.picked(keyDate)
                background: Rectangle {
                    color: cell.hovered || Cal.key(Cal.monday(cell.day)) === month.weekStart ? month.hoverColor : "transparent"
                    Rectangle {
                        anchors.centerIn: parent
                        width: Math.min(parent.width, parent.height) - 2
                        height: width
                        radius: width / 2
                        color: cell.chosen ? month.ink : "transparent"
                        border.width: cell.visualFocus ? 2 : cell.current ? 1 : 0
                        border.color: cell.chosen ? month.panel : month.ink
                    }
                }
                contentItem: Label {
                    text: cell.enabled ? cell.day.getDate() : ""
                    color: cell.chosen ? month.panel : cell.day.getMonth() === month.page.getMonth() ? month.ink : month.muted
                    font.pixelSize: 14
                    font.bold: cell.chosen
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }
}
