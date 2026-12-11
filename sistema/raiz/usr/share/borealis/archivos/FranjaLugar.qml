// Franja del panel (avisos y permisos § 3): cómo es el lugar donde estás. Alto mínimo 52, radio 18,
// fondo de su color al 15 % y borde al 35 %; icono en un círculo de 32 de su color con el glifo en
// Night; título 14/700 y texto 13; un botón como máximo. No se cierra: se queda mientras estés ahí.
// Entra bajando 6 px en 320 ms (con "Reducir movimiento", solo fundido). El lector la lee al entrar.
import QtQuick
import Borealis.Texto

Item {
    id: franja
    property string clave: ""             // qué franja es (al cambiar, vuelve a entrar)
    property color tinta: "white"
    property string glifo: ""
    property string titulo: ""
    property string texto: ""
    property string boton: ""
    property string respuesta: ""          // si hay: el botón se cambia por este texto al pulsarlo
    property bool reducirMovimiento: false
    signal pulsado()

    readonly property bool hay: clave !== ""
    property bool respondida: false
    onClaveChanged: {
        respondida = false
        if (hay) entrar.restart()
    }

    height: hay ? caja.height : 0
    visible: hay

    Rectangle {
        id: caja
        width: parent.width
        height: Math.max(52, Math.max(textos.implicitHeight, 36) + 16)
        radius: 18
        color: Qt.tint("#1d1a20", Qt.rgba(franja.tinta.r, franja.tinta.g, franja.tinta.b, 0.15))
        border.width: 1
        border.color: Qt.rgba(franja.tinta.r, franja.tinta.g, franja.tinta.b, 0.35)
        Accessible.role: Accessible.AlertMessage
        Accessible.name: franja.titulo + ". " + franja.texto

        Rectangle {
            id: circulo
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 32
            height: 32
            radius: 16
            color: franja.tinta
            Icono {
                anchors.centerIn: parent
                camino: franja.glifo
                lado: 18
                trazo: 2.4
                tinta: "#171519"
            }
        }
        Column {
            id: textos
            x: circulo.x + circulo.width + 12
            width: parent.width - x - (lado.visible ? lado.width + 16 : 12)
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Text {
                width: parent.width
                text: franja.titulo
                wrapMode: Text.Wrap
                font.family: "Montserrat"
                font.pixelSize: 14
                font.weight: Grosor.titulo
                color: "white"
            }
            Text {
                width: parent.width
                text: franja.texto
                wrapMode: Text.Wrap
                font.family: "Montserrat"
                font.pixelSize: 13
                font.weight: Grosor.contenido
                color: Qt.rgba(1, 1, 1, 0.78)
            }
        }
        Item {
            id: lado
            visible: franja.boton !== ""
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: franja.respondida ? Math.min(280, Math.max(160, caja.width * 0.3)) : botonFranja.width
            height: franja.respondida ? respuestaTexto.implicitHeight : botonFranja.height
            Boton {
                id: botonFranja
                visible: !franja.respondida
                texto: franja.boton
                onPulsado: {
                    if (franja.respuesta !== "")
                        franja.respondida = true
                    franja.pulsado()
                }
            }
            Text {
                id: respuestaTexto
                visible: franja.respondida
                width: parent.width
                text: franja.respuesta
                wrapMode: Text.Wrap
                font.family: "Montserrat"
                font.pixelSize: 13
                font.weight: Grosor.contenido
                color: Qt.rgba(1, 1, 1, 0.85)
            }
        }
    }

    ParallelAnimation {
        id: entrar
        NumberAnimation { target: caja; property: "opacity"; from: 0; to: 1; duration: 320; easing.type: Easing.OutCubic }
        NumberAnimation { target: caja; property: "y"; from: franja.reducirMovimiento ? 0 : -6; to: 0; duration: 320; easing.type: Easing.OutCubic }
    }
}
