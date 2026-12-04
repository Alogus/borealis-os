// Borealis OS · Fila de resultado en forma de píldora (ficha os-todas-las-apps v2 § 6; prototipo).
// Alto 52, radio completo, relleno 0 24, hasta 720 de ancho. Ratón encima o foco: #26212B + aro
// del sistema (6 por fuera, radio 32).
import QtQuick

import Borealis.Texto
Item {
    id: fila
    property var caminos: []
    property color tinta: "white"
    property string principal
    property string secundario
    property int tamanoPrincipal: 15
    property bool resaltada: false
    readonly property bool encendida: resaltada || area.containsMouse
    signal clic()
    signal pedirMenu()

    width: Math.min(720, parent ? parent.width : 720)
    height: 52
    Accessible.role: Accessible.Button
    Accessible.name: principal + (secundario ? ", " + secundario : "")

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: fila.encendida ? "#26212b" : "transparent"
    }
    Row {
        x: 24
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - 48
        spacing: 14
        Icono {
            visible: fila.caminos.length > 0
            anchors.verticalCenter: parent.verticalCenter
            caminos: fila.caminos
            color: fila.tinta
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, parent.width - 34 - (sec.visible ? Math.min(sec.implicitWidth, 260) + 14 : 0))
            elide: Text.ElideRight
            text: fila.principal
            font.family: "Montserrat"
            font.pixelSize: fila.tamanoPrincipal
            font.weight: Grosor.contenido
            color: "white"
        }
        Text {
            id: sec
            visible: text.length > 0
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 260)
            elide: Text.ElideMiddle
            text: fila.secundario
            font.family: "Montserrat"
            font.pixelSize: 13
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.65)
        }
    }
    Aro { visible: fila.encendida; radio: fila.height / 2 }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (m) => m.button === Qt.RightButton ? fila.pedirMenu() : fila.clic()
    }
}
