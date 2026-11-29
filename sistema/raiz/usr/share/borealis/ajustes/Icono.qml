// Icono de línea (viewBox 24) con el trazo del prototipo
import QtQuick
import QtQuick.Shapes

Shape {
    id: icono
    property string camino: ""
    property color tinta: "white"
    property real trazo: 1.7
    property bool relleno: false
    property real lado: 20
    width: lado
    height: lado
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
        scale: Qt.size(icono.lado / 24, icono.lado / 24)
        strokeColor: icono.relleno ? "transparent" : icono.tinta
        strokeWidth: icono.trazo
        fillColor: icono.relleno ? icono.tinta : "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
        PathSvg { path: icono.camino }
    }
}
