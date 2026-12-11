/*
 * Borealis OS · Deslizador del Centro rápido (sonido y brillo).
 * Riel de 8 (blanco 18 %), relleno con el degradado Borealis, perilla blanca de 22.
 * Con el ratón no lleva aro; con el teclado sí. "Izquierda"/"Derecha" cambian de a 5.
 */
import QtQuick

import Borealis.Texto
Item {
    id: desliza
    property string nombre
    property real valor: 0            // 0 a 100
    property bool habilitado: true
    property bool conTeclado: false
    signal cambiar(real nuevo)

    height: 30
    activeFocusOnTab: habilitado
    opacity: habilitado ? 1 : 0.45
    Accessible.role: Accessible.Slider
    Accessible.name: nombre + ", " + Math.round(valor) + " %"

    // El aro sale si el foco llegó con el teclado (flechas o "Tab"), no con el ratón
    onActiveFocusChanged: conTeclado = activeFocus && focusReason !== Qt.MouseFocusReason

    Rectangle {
        id: riel
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: 8
        radius: 4
        color: Qt.rgba(1, 1, 1, 0.18)
    }
    Rectangle {
        anchors.left: riel.left
        anchors.verticalCenter: parent.verticalCenter
        width: riel.width * desliza.valor / 100
        height: 8
        radius: 4
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Tema.uno }
            GradientStop { position: 0.55; color: Tema.medio }
            GradientStop { position: 1; color: Tema.dos }
        }
    }
    Rectangle {
        id: perilla
        x: riel.width * desliza.valor / 100 - 11
        anchors.verticalCenter: parent.verticalCenter
        width: 22
        height: 22
        radius: 11
        color: "white"
        // Con teclado, un halo Lily alrededor de la perilla
        Rectangle {
            visible: desliza.activeFocus && desliza.conTeclado
            anchors.centerIn: parent
            width: 30
            height: 30
            radius: 15
            color: "transparent"
            border.width: 4
            border.color: Qt.rgba(183 / 255, 156 / 255, 254 / 255, 0.5)
        }
    }
    Aro { visible: desliza.activeFocus && desliza.conTeclado; radio: 15 }

    MouseArea {
        anchors.fill: parent
        enabled: desliza.habilitado
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        function poner(x) { desliza.cambiar(Math.round(Math.max(0, Math.min(1, x / width)) * 100)) }
        onPressed: (m) => { desliza.forceActiveFocus(Qt.MouseFocusReason); desliza.conTeclado = false; poner(m.x) }
        onPositionChanged: (m) => { if (pressed) poner(m.x) }
    }
    Keys.onPressed: (e) => {
        if (!desliza.habilitado)
            return
        if (e.key === Qt.Key_Left || e.key === Qt.Key_Right) {
            desliza.conTeclado = true
            desliza.cambiar(Math.max(0, Math.min(100, desliza.valor + (e.key === Qt.Key_Right ? 5 : -5))))
            e.accepted = true
        }
    }
}
