/*
 * Borealis OS · Al entrar (ficha os-entrar-y-salir v1 § 5 "Al entrar").
 * Mientras el escritorio carga: el mismo fondo del Inicio de sesión (desenfocado y oscurecido) que se
 * va enfocando hasta quedar igual al fondo del escritorio. Sin logo ni textos: el paso es continuo,
 * sin negro. Reemplaza la pantalla de carga de Plasma (la que traía el aniversario de KDE).
 */
import QtQuick
import QtQuick.Effects
import "file:///usr/share/borealis/comun"

Rectangle {
    id: root
    color: "#171519"
    // ksplash avisa el avance (1 a 6); con cada paso se enfoca un poco más
    property int stage
    readonly property real avance: Math.min(1, Math.max(0, (stage - 1) / 4))

    // Tu fondo (el que elegiste en Ajustes), no uno fijo
    FondoTuyo {
        id: fondo
        anchors.fill: parent
        asynchronous: false
        // Siempre visible: sin aceleración gráfica (máquina virtual) el desenfoque no se dibuja
        // y entonces queda el fondo nítido con el oscurecido, nunca negro
    }
    MultiEffect {
        source: fondo
        anchors.fill: parent
        autoPaddingEnabled: false
        blurEnabled: true
        blurMax: 32
        blur: (1 - root.avance) * 22 / 32
        scale: 1 + (1 - root.avance) * 0.04
        Behavior on blur { NumberAnimation { duration: 600; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
        Behavior on scale { NumberAnimation { duration: 600; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
    }
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, (1 - root.avance) * 0.62)
        Behavior on color { ColorAnimation { duration: 600 } }
    }
}
