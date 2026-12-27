import QtQuick
import QtQuick.Shapes

// Square icons drawn on a 20x20 grid. "fill" is solid, "line" is stroked.
Item {
    id: root

    property string name
    property color color: Theme.paper
    property real size: 20

    readonly property var glyphs: ({
            volume: { fill: "M2 7h4l5-4v14l-5-4H2z", line: "M14 7v6M17.5 4v12" },
            muted: { fill: "M2 7h4l5-4v14l-5-4H2z", line: "M13.5 7l5 6M18.5 7l-5 6" },
            speaker: { fill: "M8 4h4v3H8zM7 10h6v6H7z", line: "M4 2h12v16H4z" },
            previous: { fill: "M13 3v14L4 10z", line: "" },
            next: { fill: "M7 3v14l9-7z", line: "" },
            headphones: { fill: "M1 11h5v8H1zM14 11h5v8h-5z", line: "M3 12V3h14v9" }
        })
    readonly property var glyph: glyphs[name] ?? { fill: "", line: "" }

    implicitWidth: size
    implicitHeight: size

    Shape {
        width: 20
        height: 20
        scale: root.size / 20
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.color
            strokeWidth: -1
            PathSvg { path: root.glyph.fill }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: root.color
            strokeWidth: 2
            capStyle: ShapePath.FlatCap
            joinStyle: ShapePath.MiterJoin
            PathSvg { path: root.glyph.line }
        }
    }
}
