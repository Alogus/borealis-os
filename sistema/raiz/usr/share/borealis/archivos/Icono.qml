// Icono de línea (viewBox 24) con el trazo del prototipo
import QtQuick
import QtQuick.Shapes

Shape {
    id: icono
    property string camino: ""
    property color tinta: "white"
    property real trazo: 1.7
    property bool relleno: false
    property bool punteado: false          // trazo en puntos ("ya no está")
    property real lado: 20
    width: lado
    height: lado
    // El punteado va con el trazador simple (el de curvas no siempre lo admite)
    preferredRendererType: punteado ? Shape.GeometryRenderer : Shape.CurveRenderer
    ShapePath {
        scale: Qt.size(icono.lado / 24, icono.lado / 24)
        strokeColor: icono.relleno ? "transparent" : icono.tinta
        strokeWidth: icono.trazo
        fillColor: icono.relleno ? icono.tinta : "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
        strokeStyle: icono.punteado ? ShapePath.DashLine : ShapePath.SolidLine
        dashPattern: [1.6, 1.8]
        PathSvg { path: icono.camino }
    }
}
