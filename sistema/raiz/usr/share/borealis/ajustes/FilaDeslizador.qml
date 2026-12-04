/*
 * Fila con deslizador (brillo, volumen) (ficha § 4): con ratón sin fondo ni aro; con teclado,
 * aro y "Izquierda"/"Derecha" de a 5. Pista 240 × 8, relleno con el degradado, perilla 22.
 */
import QtQuick

import Borealis.Texto
Fila {
    id: fd
    property real valor100: 0
    property string icono: ""
    property bool disponible: true
    signal mover(real v)
    sinFondoConRaton: true
    valor: ""
    function izquierda() { mover(Math.max(0, Math.round(valor100) - 5)); return true }
    function derecha() { mover(Math.min(100, Math.round(valor100) + 5)); return true }
    Accessible.role: Accessible.Slider
    Accessible.name: titulo + ", " + Math.round(valor100) + " %"

    Icono {
        visible: fd.icono !== ""
        anchors.verticalCenter: parent.verticalCenter
        camino: fd.icono
        lado: 20
    }
    Item {
        anchors.verticalCenter: parent.verticalCenter
        width: 240
        height: 30
        opacity: fd.disponible ? 1 : 0.4
        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 8; radius: 4; color: Qt.rgba(1, 1, 1, 0.18) }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width * fd.valor100 / 100
            height: 8
            radius: 4
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "#b79cfe" }
                GradientStop { position: 0.55; color: "#e99794" }
                GradientStop { position: 1; color: "#fe9565" }
            }
        }
        Rectangle {
            x: parent.width * fd.valor100 / 100 - 11
            anchors.verticalCenter: parent.verticalCenter
            width: 22
            height: 22
            radius: 11
            color: "white"
        }
        MouseArea {
            anchors.fill: parent
            enabled: fd.disponible
            cursorShape: Qt.PointingHandCursor
            function poner(m) { fd.mover(Math.max(0, Math.min(100, Math.round(m.x / width * 100)))) }
            onPressed: (m) => poner(m)
            onPositionChanged: (m) => { if (pressed) poner(m) }
        }
    }
    Text {
        anchors.verticalCenter: parent.verticalCenter
        width: 48
        horizontalAlignment: Text.AlignRight
        text: fd.disponible ? Math.round(fd.valor100) + " %" : "—"
        font.family: "Montserrat"
        font.pixelSize: 15
        font.weight: Grosor.contenido
        color: Qt.rgba(1, 1, 1, 0.74)
    }
}
