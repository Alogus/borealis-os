// Borealis OS · Botón redondo del Centro rápido: engrane (40), altavoz (40) y fila de apagado (44).
// Con "etiqueta", su nombre aparece encima al pasar el ratón.
import QtQuick

import Borealis.Texto
Item {
    id: redondo
    property int lado: 40
    property var caminos: []
    property string nombre
    property bool etiqueta: false
    property bool soloIcono: false          // el sol del brillo: sin fondo y sin clic
    readonly property bool resaltado: !soloIcono && (area.containsMouse || activeFocus)
    signal clic()

    width: lado
    height: lado
    activeFocusOnTab: !soloIcono
    Accessible.role: soloIcono ? Accessible.Graphic : Accessible.Button
    Accessible.name: nombre
    Accessible.onPressAction: clic()

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        visible: !redondo.soloIcono
        color: redondo.resaltado ? "#26212b" : Qt.rgba(1, 1, 1, 0.08)
    }
    Icono {
        anchors.centerIn: parent
        caminos: redondo.caminos
    }
    Aro { visible: redondo.resaltado; radio: redondo.lado / 2 }

    // Nombre encima (fila de apagado)
    Rectangle {
        visible: redondo.etiqueta
        opacity: area.containsMouse ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.top
        anchors.bottomMargin: 8
        width: textoEtiqueta.implicitWidth + 20
        height: 24
        radius: 12
        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.9)
        Text {
            id: textoEtiqueta
            anchors.centerIn: parent
            text: redondo.nombre
            font.family: "Montserrat"
            font.pixelSize: 12
            font.weight: Grosor.contenido
            color: "white"
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: !redondo.soloIcono
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: redondo.clic()
    }
    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
            redondo.clic()
            e.accepted = true
        }
    }
}
