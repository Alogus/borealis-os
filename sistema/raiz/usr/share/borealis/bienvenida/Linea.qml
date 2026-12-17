// Icono de línea (trazos SVG en una caja de 24, como los del prototipo), del tamaño que se pida
import QtQuick
import QtQuick.Shapes

Item {
    id: linea
    property string trazo: ""
    property color color: "white"
    property real grosor: 1.7
    property real lado: 20
    property color relleno: "transparent"
    width: lado
    height: lado
    Shape {
        width: 24
        height: 24
        scale: linea.lado / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: linea.color
            strokeWidth: linea.grosor
            fillColor: linea.relleno
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: linea.trazo }
        }
    }
}
