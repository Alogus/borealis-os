// Interruptor 52 × 30: apagado blanco 28 %; encendido degradado Lily → Peach
import QtQuick

Rectangle {
    id: interruptor
    property bool encendido: false
    width: 52
    height: 30
    radius: 15
    color: Qt.rgba(1, 1, 1, 0.28)
    Rectangle {
        anchors.fill: parent
        radius: 15
        opacity: interruptor.encendido ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: bv.ms(200) } }
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: bv.mezclaUno || "#B79CFE" }       // Conoce Borealis: la mezcla
            GradientStop { position: 1; color: bv.mezclaDos || "#E99794" }
        }
    }
    Rectangle {
        y: 3
        x: interruptor.encendido ? 25 : 3
        width: 24
        height: 24
        radius: 12
        color: "white"
        Behavior on x { NumberAnimation { duration: bv.ms(200); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
    }
}
