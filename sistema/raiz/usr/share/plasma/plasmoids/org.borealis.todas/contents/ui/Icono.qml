// Icono de trazo de 24 × 24 hecho de caminos SVG (trazo 1.7, puntas redondas), como el prototipo.
// caminos: [{ d: "M…", relleno: false, tenue: false }]  · tenue = trazo al 30 % (ondas del sonido)
import QtQuick
import QtQuick.Shapes

Item {
    id: icono
    property var caminos: []
    property color color: "white"
    property real tamano: 20
    property real grosor: 1.7
    width: tamano
    height: tamano
    Repeater {
        model: icono.caminos
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            opacity: modelData.tenue ? 0.3 : 1
            ShapePath {
                strokeColor: modelData.relleno ? "transparent" : icono.color
                strokeWidth: icono.grosor
                fillColor: modelData.relleno ? icono.color : "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                scale: Qt.size(icono.tamano / 24, icono.tamano / 24)
                PathSvg { path: modelData.d }
            }
        }
    }
}
