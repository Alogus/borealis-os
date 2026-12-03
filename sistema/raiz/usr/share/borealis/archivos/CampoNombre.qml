// Campo para cambiar un nombre (ficha § 3; prototipo .rnw): alto 28, radio 14, blanco 12 %, 600/13.
// Crece y se encoge en vivo con el texto (entre 44 y "maximo"). Al empezar queda elegido el nombre
// sin la extensión. "Enter" guarda, "Esc" cancela; perder el foco guarda.
import QtQuick

Rectangle {
    id: campo
    property string texto: ""
    property bool carpeta: false
    property real maximo: 200
    property bool centrado: false
    signal listo(string nuevo)
    signal cancelado()
    property bool terminado: false

    width: Math.max(44, Math.min(maximo, medida.advanceWidth + 24))
    height: 28
    radius: 14
    color: Qt.rgba(1, 1, 1, 0.12)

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
        selectionColor: "#b79cfe"
        selectedTextColor: "#171519"
        font.family: "Montserrat"
        font.pixelSize: 13
        font.weight: Font.DemiBold
        Component.onCompleted: {
            forceActiveFocus()
            const punto = text.lastIndexOf(".")
            if (!campo.carpeta && punto > 0)
                select(0, punto)
            else
                selectAll()
        }
        Keys.onPressed: (e) => {
            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                campo.terminar(true)
                e.accepted = true
            } else if (e.key === Qt.Key_Escape) {
                campo.terminar(false)
                e.accepted = true
            }
        }
        onActiveFocusChanged: if (!activeFocus) campo.terminar(true)
    }
    Aro {
        radio: 14
        aire: 2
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
