// Título de sección del panel: 15/700 en su color (Lily, Peach, Melon); con separador arriba si no es la primera
import QtQuick

import Borealis.Texto
Column {
    id: seccion
    property string titulo: ""
    property color tinta: "#b79cfe"   // el de su ficha; con otra mezcla, el base
    property bool separador: true
    property real tamano: 15
    width: parent ? parent.width : 0
    Item {
        visible: seccion.separador
        width: parent.width
        height: 13
        Rectangle { x: 20; y: 8; width: parent.width - 40; height: 1; color: Qt.rgba(1, 1, 1, 0.14) }
    }
    Item {
        width: parent.width
        height: 40
        Text {
            x: 20
            anchors.verticalCenter: parent.verticalCenter
            text: seccion.titulo
            font.family: "Montserrat"
            font.pixelSize: seccion.tamano
            font.weight: Grosor.titulo
            color: Tema.deSeccion(seccion.tinta, Tema.mezcla)
        }
    }
}
