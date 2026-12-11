/*
 * Borealis OS · Aro de progreso de Aura (ficha os-aura § 8).
 * Progreso de tareas: el borde se llena con el degradado en el sentido del reloj.
 * Tiempo de un aviso: el borde se vacía desde el inicio (inicio = 1 − restante).
 */
import QtQuick
import Borealis.Texto
import QtQuick.Shapes
import QtQuick.Effects

Item {
    id: aro

    property real progreso: 0       // de 0 a 1: cuánto del borde se pinta
    property real inicio: 0         // de 0 a 1: dónde empieza (para la pasada aurora)
    property real radio: height / 2
    property real grosor: 2
    property color riel: Qt.rgba(1, 1, 1, 0.14)
    property bool conRiel: true
    property color tinta: "transparent"   // un solo color (No molestar); transparente = degradado

    // Rectángulo redondeado por dentro del borde, empezando arriba al centro
    readonly property real w: width - grosor
    readonly property real h: height - grosor
    readonly property real r: Math.min(radio - grosor / 2, h / 2, w / 2)
    readonly property real o: grosor / 2
    readonly property real perimetro: 2 * (w - 2 * r) + 2 * (h - 2 * r) + 2 * Math.PI * r
    // Como en el prototipo: el recorrido empieza arriba a la izquierda, justo después de la
    // curva, y da la vuelta en el sentido del reloj.
    readonly property string camino:
          "M" + (o + r) + " " + o
        + " H" + (o + w - r)
        + " A" + r + " " + r + " 0 0 1 " + (o + w) + " " + (o + r)
        + " V" + (o + h - r)
        + " A" + r + " " + r + " 0 0 1 " + (o + w - r) + " " + (o + h)
        + " H" + (o + r)
        + " A" + r + " " + r + " 0 0 1 " + o + " " + (o + h - r)
        + " V" + (o + r)
        + " A" + r + " " + r + " 0 0 1 " + (o + r) + " " + o

    // Riel
    Rectangle {
        visible: aro.conRiel
        anchors.fill: parent
        radius: aro.radio
        color: "transparent"
        border.width: aro.grosor
        border.color: aro.riel
    }

    // Lo recorrido: el trazo hace de máscara para el degradado
    Shape {
        id: trazo
        anchors.fill: parent
        visible: false
        layer.enabled: true
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "white"
            strokeWidth: aro.grosor
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap
            strokeStyle: ShapePath.DashLine
            // el patrón se mide en grosores de trazo
            dashPattern: [Math.max(0.001, aro.perimetro * Math.min(1, Math.max(0, aro.progreso)) / aro.grosor), 100000]
            dashOffset: -aro.perimetro * aro.inicio / aro.grosor
            PathSvg { path: aro.camino }
        }
    }
    Rectangle {
        id: degradado
        anchors.fill: parent
        visible: false
        layer.enabled: true
        color: aro.tinta
        gradient: aro.tinta.a > 0 ? null : degradadoMarca
    }
    Gradient {
        id: degradadoMarca
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: Tema.uno }
        GradientStop { position: 0.55; color: Tema.medio }
        GradientStop { position: 1; color: Tema.dos }
    }
    MultiEffect {
        anchors.fill: parent
        source: degradado
        maskEnabled: true
        maskSource: trazo
    }
}
