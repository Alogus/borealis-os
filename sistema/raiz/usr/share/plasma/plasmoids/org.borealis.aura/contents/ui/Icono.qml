// Icono de trazo de 24 × 24 dibujado con un camino SVG (trazo 1.7, puntas redondas)
import QtQuick
import QtQuick.Shapes

Shape {
    id: icono
    property string camino
    property color color: "white"
    property bool relleno: false
    property real tamano: 20
    property real grosor: 1.7
    width: tamano
    height: tamano
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
        strokeColor: icono.relleno ? "transparent" : icono.color
        strokeWidth: icono.grosor
        fillColor: icono.relleno ? icono.color : "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
        scale: Qt.size(icono.tamano / 24, icono.tamano / 24)
        PathSvg { path: icono.camino }
    }
}
