import QtQuick
import QtQuick.Shapes
import "Theme.js" as Theme

Item {
    id: icon
    required property string glyph
    required property color ink
    implicitWidth: Theme.icon.size
    implicitHeight: Theme.icon.size
    Shape {
        anchors.centerIn: parent
        width: Theme.icon.size; height: Theme.icon.size
        ShapePath {
            strokeColor: icon.ink
            strokeWidth: Theme.icon.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg {path: icon.glyph}
        }
    }
}
