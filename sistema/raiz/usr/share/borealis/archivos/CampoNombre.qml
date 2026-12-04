// Campo para cambiar un nombre (ficha § 3; prototipo .it input): alto 26, radio 13, fondo Night,
// borde 2 del color de énfasis, 600/13.
// Crece y se encoge en vivo con el texto (entre 44 y "maximo"). Al empezar queda elegido el nombre
// sin la extensión. "Enter" guarda, "Esc" cancela; perder el foco guarda.
import QtQuick

import Borealis.Texto
Rectangle {
    id: campo
    property string texto: ""
    property bool carpeta: false
    property real maximo: 200
    property bool centrado: false
    signal listo(string nuevo)
    signal cancelado()
    property bool terminado: false

    property color acento: "#b79cfe"
    width: Math.max(44, Math.min(maximo, medida.advanceWidth + 24))
    height: 26
    radius: 13
    color: "#171519"
    border.width: 2
    border.color: acento

    TextMetrics {
        id: medida
        font: entrada.font
        text: entrada.text
    }
    TextInput {
        id: entrada
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        verticalAlignment: TextInput.AlignVCenter
        horizontalAlignment: campo.centrado && medida.advanceWidth + 24 <= campo.maximo ? TextInput.AlignHCenter : TextInput.AlignLeft
        clip: true
        text: campo.texto
        color: "white"
        selectionColor: campo.acento
        selectedTextColor: "#171519"
        font.family: "Montserrat"
        font.pixelSize: 13
        font.weight: Grosor.contenido
        Component.onCompleted: Qt.callLater(campo.enfocar)
        onAccepted: campo.terminar(true)
        Keys.onEscapePressed: campo.terminar(false)
        onActiveFocusChanged: if (!activeFocus) campo.terminar(true)
    }
    // Toma el foco con el nombre elegido sin la extensión
    function enfocar() {
        if (terminado)
            return
        entrada.forceActiveFocus()
        const punto = entrada.text.lastIndexOf(".")
        if (!carpeta && punto > 0)
            entrada.select(0, punto)
        else
            entrada.selectAll()
    }
    function terminar(guardar) {
        if (terminado)
            return
        terminado = true
        if (guardar)
            listo(entrada.text)
        else
            cancelado()
    }
}
