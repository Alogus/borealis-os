// Luna de No molestar: trazo Lily 1.7, 18 × 18
import QtQuick
import QtQuick.Shapes

Shape {
    width: 18
    height: 18
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
        strokeColor: "#b79cfe"
        strokeWidth: 1.7
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
        scale: Qt.size(0.75, 0.75)
        PathSvg { path: "M19.5 14.5A8 8 0 0 1 9.5 4.5a8 8 0 1 0 10 10z" }
    }
}
