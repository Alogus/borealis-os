// Aro de enfoque: degradado Borealis de 3 px con aire alrededor de la pieza (ratón encima o teclado).
// Se pone como hijo de la pieza: radio = radio de la pieza. La Bienvenida siempre va en Borealis.
import QtQuick
import QtQuick.Shapes

Shape {
    id: aro
    property real radio: 20
    property real aire: 3
    readonly property real fuera: aire + 3
    x: -fuera
    y: -fuera
    width: parent ? parent.width + 2 * fuera : 0
    height: parent ? parent.height + 2 * fuera : 0
    preferredRendererType: Shape.CurveRenderer

    function rect(x, y, w, h, r) {
        r = Math.min(r, w / 2, h / 2)
        return "M" + (x + r) + " " + y + " H" + (x + w - r)
             + " A" + r + " " + r + " 0 0 1 " + (x + w) + " " + (y + r)
             + " V" + (y + h - r)
             + " A" + r + " " + r + " 0 0 1 " + (x + w - r) + " " + (y + h)
             + " H" + (x + r)
             + " A" + r + " " + r + " 0 0 1 " + x + " " + (y + h - r)
             + " V" + (y + r)
             + " A" + r + " " + r + " 0 0 1 " + (x + r) + " " + y + " Z"
    }
    ShapePath {
        strokeColor: "transparent"
        fillRule: ShapePath.OddEvenFill
        fillGradient: LinearGradient {
            x1: 0; y1: 0
            x2: aro.width; y2: 0
            GradientStop { position: 0; color: bv.mezclaUno || "#B79CFE" }       // Conoce Borealis: la mezcla
            GradientStop { position: 0.55; color: bv.mezclaMedio || "#E99794" }
            GradientStop { position: 1; color: bv.mezclaDos || "#FE9565" }
        }
        PathSvg {
            path: aro.rect(0, 0, aro.width, aro.height, aro.radio + aro.fuera)
                + " " + aro.rect(3, 3, aro.width - 6, aro.height - 6, aro.radio + aro.aire)
        }
    }
}
