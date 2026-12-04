// Campo de contraseña (52 de alto, píldora, blanco 12 %): el teclado escribe aquí cuando tiene el foco
import QtQuick

import Borealis.Texto
Column {
    id: campo
    readonly property bool esFila: true
    property string etiqueta: ""
    property alias texto: entrada.text
    signal aceptar()
    function activar() { entrada.forceActiveFocus() }
    function izquierda() { return entrada.text.length > 0 }
    function derecha() { return entrada.text.length > 0 }
    readonly property bool enfocada: ajustes.filaActual === campo && ajustes.region === "panel"
    onEnfocadaChanged: {
        if (enfocada)
            entrada.forceActiveFocus()
        else if (entrada.activeFocus)
            ajustes.forceActiveFocus()
    }
    x: 20
    width: Math.min(520, (parent ? parent.width : 0) - 40)
    spacing: 6
    Text {
        text: campo.etiqueta
        font.family: "Montserrat"
        font.pixelSize: 13
        font.weight: Grosor.contenido
        color: Qt.rgba(1, 1, 1, 0.6)
    }
    Rectangle {
        width: parent.width
        height: 52
        radius: 26
        color: Qt.rgba(1, 1, 1, 0.12)
        Aro { visible: (campo.enfocada && ajustes.porTeclado) || zona.containsMouse; radio: 26 }
        TextInput {
            id: entrada
            x: 20
            width: parent.width - 40
            anchors.verticalCenter: parent.verticalCenter
            echoMode: TextInput.Password
            passwordCharacter: "•"
            font.family: "Montserrat"
            font.weight: Grosor.contenido
            font.pixelSize: 17
            font.letterSpacing: 2
            color: "white"
            clip: true
            onAccepted: campo.aceptar()
            Keys.onEscapePressed: (e) => { e.accepted = false }
        }
        MouseArea {
            id: zona
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.IBeamCursor
            onClicked: { ajustes.enfocarFila(campo); entrada.forceActiveFocus() }
        }
    }
}
