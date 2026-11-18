/*
 * Borealis OS · Borde de toda la pantalla (ficha os-aura v2 § 13).
 * Para lo que pide atención (personas, alarmas, lo crítico): una sola pasada del degradado por
 * el borde de la pantalla, 1,2 s. Marco de 4 px; el degradado corre de lado a lado mientras
 * aparece (hasta 95 % al primer cuarto) y se apaga. Con "Reducir movimiento": un brillo quieto.
 */
import QtQuick
import QtQuick.Effects

Item {
    id: bordePantalla

    property bool sinMovimiento: false
    signal termino()

    function pasar() {
        animacion.stop()
        quieto.stop()
        if (sinMovimiento)
            quieto.start()
        else
            animacion.start()
    }

    opacity: 0

    // El degradado, tres veces más ancho que la pantalla, corre hacia la izquierda
    Item {
        id: fuente
        anchors.fill: parent
        visible: false
        clip: true
        layer.enabled: true
        Rectangle {
            id: tira
            width: parent.width * 3
            height: parent.height
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "#b79cfe" }
                GradientStop { position: 0.25; color: "#e99794" }
                GradientStop { position: 0.5; color: "#fe9565" }
                GradientStop { position: 0.75; color: "#e99794" }
                GradientStop { position: 1; color: "#b79cfe" }
            }
        }
    }
    // El marco de 4 px hace de máscara
    Rectangle {
        id: marco
        anchors.fill: parent
        visible: false
        layer.enabled: true
        color: "transparent"
        border.width: 4
        border.color: "white"
    }
    MultiEffect {
        anchors.fill: parent
        source: fuente
        maskEnabled: true
        maskSource: marco
    }

    ParallelAnimation {
        id: animacion
        NumberAnimation { target: tira; property: "x"; from: 0; to: -bordePantalla.width * 2; duration: 1200; easing.type: Easing.OutQuad }
        SequentialAnimation {
            NumberAnimation { target: bordePantalla; property: "opacity"; from: 0; to: 0.95; duration: 300; easing.type: Easing.OutQuad }
            NumberAnimation { target: bordePantalla; property: "opacity"; to: 0; duration: 900; easing.type: Easing.OutQuad }
        }
        onFinished: bordePantalla.termino()
    }
    SequentialAnimation {
        id: quieto
        NumberAnimation { target: bordePantalla; property: "opacity"; from: 0; to: 0.7; duration: 480 }
        NumberAnimation { target: bordePantalla; property: "opacity"; to: 0; duration: 720 }
        onFinished: bordePantalla.termino()
    }
}
