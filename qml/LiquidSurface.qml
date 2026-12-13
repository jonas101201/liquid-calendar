import QtQuick
import "Theme.js" as Theme

Rectangle {
    id: surface
    property bool light: false
    property color tint: "#f4f4f4"
    readonly property var colors: Theme.palette(light, tint)
    property bool motionEnabled: true
    property real highlight: 0
    Behavior on highlight {
        enabled:surface.motionEnabled
        NumberAnimation {duration:120; easing.type:Easing.OutCubic}
    }
    property real glassOpacity: 1
    radius: 10
    readonly property color panelColor: colors.panel
    color: Qt.rgba(panelColor.r, panelColor.g, panelColor.b, glassOpacity)
    border.width: 1
    border.color: colors.line
    Behavior on color {enabled: surface.motionEnabled; ColorAnimation {duration: 160}}
    Rectangle {
        anchors.fill: parent
        radius: surface.radius
        color: surface.light ? "black" : "white"
        opacity: surface.highlight * .05
    }
}
