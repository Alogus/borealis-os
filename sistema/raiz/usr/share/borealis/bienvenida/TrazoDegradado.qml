// Un trazo (caja de 48) pintado con el degradado de la marca en diagonal, a 76 px
import QtQuick
import QtQuick.Shapes
import QtQuick.Effects

Item {
    id: t
    property string trazo: ""
    property bool lleno: false
    width: 76
    height: 76
    Item {
        id: molde
        width: 76
        height: 76
        visible: false
        layer.enabled: true
        Shape {
            width: 48
            height: 48
            scale: 76 / 48
            transformOrigin: Item.TopLeft
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "white"
                strokeWidth: t.lleno ? 0 : 3
                fillColor: t.lleno ? "white" : "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: t.trazo }
            }
        }
    }
    Shape {
        anchors.fill: parent
        layer.enabled: true
        layer.effect: MultiEffect { maskEnabled: true; maskSource: molde }
        ShapePath {
            strokeColor: "transparent"
            fillGradient: LinearGradient {
                x1: 6 * 76 / 48; y1: 6 * 76 / 48
                x2: 42 * 76 / 48; y2: 42 * 76 / 48
                GradientStop { position: 0; color: "#B79CFE" }
                GradientStop { position: 0.55; color: "#E99794" }
                GradientStop { position: 1; color: "#FE9565" }
            }
            PathSvg { path: "M0 0H76V76H0Z" }
        }
    }
}
