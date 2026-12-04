// Pastilla 34 de la cabecera del panel: "Esc" · Cerrar / Volver (ficha § 3)
import QtQuick

import Borealis.Texto
Rectangle {
    id: pildora
    property string tecla: ""
    property string texto: ""
    property string icono: ""
    signal activar()
    width: fila.implicitWidth + (icono ? 22 : 28)
    height: 34
    radius: 17
    color: zona.containsMouse ? "#26212b" : Qt.rgba(1, 1, 1, 0.08)
    Accessible.role: Accessible.Button
    Accessible.name: texto
    Aro { visible: zona.containsMouse; radio: 17 }
    Row {
        id: fila
        x: pildora.icono ? 8 : 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: pildora.icono ? 4 : 6
        Icono {
            visible: pildora.icono !== ""
            anchors.verticalCenter: parent.verticalCenter
            camino: pildora.icono
            lado: 18
            trazo: 2
        }
        Text {
            visible: pildora.tecla !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: pildora.tecla
            font.family: "Montserrat"
            font.pixelSize: 13
            font.weight: Grosor.boton
            color: "white"
        }
        Text {
            visible: pildora.tecla !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: "·"
            font.family: "Montserrat"
            font.weight: Grosor.contenido
            font.pixelSize: 13
            color: Qt.rgba(1, 1, 1, 0.74)
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: pildora.texto
            font.family: "Montserrat"
            font.pixelSize: 13
            font.weight: Grosor.boton
            color: pildora.icono ? "white" : Qt.rgba(1, 1, 1, 0.74)
        }
    }
    MouseArea {
        id: zona
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: pildora.activar()
    }
}
