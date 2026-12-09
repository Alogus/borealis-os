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
    // Discos (entrega 3 § 4.3): límite del formato, caracteres que no admite y avisos debajo del campo
    property int limite: 0                 // 0 = sin límite
    property string textoNoAdmite: "Este disco no admite"   // archivos: "Los nombres no pueden llevar"
    property string prohibidos: ""         // estos no se escriben ("Este disco no admite «:»")
    property bool mayusculas: false        // FAT32: "Se verá como «FOTOS 2026»"
    property bool avisarTildes: false      // FAT y exFAT: "En otros equipos podría verse sin tildes"
    property string formato: ""            // "FAT32", "exFAT"… para explicar el límite
    readonly property int quedan: limite > 0 ? limite - entrada.text.length : 99
    width: Math.max(44, Math.min(maximo, medida.advanceWidth + 24))
    height: 26
    radius: 13
    color: "#171519"
    border.width: 2
    border.color: acento

    TextMetrics {
        id: medida
        font: entrada.font
        text: entrada.text + (campo.quedan <= 5 ? "   00" : "")
    }
    TextInput {
        id: entrada
        anchors.fill: parent
        anchors.leftMargin: 10
        verticalAlignment: TextInput.AlignVCenter
        horizontalAlignment: campo.centrado && medida.advanceWidth + 24 <= campo.maximo ? TextInput.AlignHCenter : TextInput.AlignLeft
        anchors.rightMargin: campo.quedan <= 5 ? 30 : 10
        clip: true
        maximumLength: campo.limite > 0 ? campo.limite : 32767
        text: campo.texto
        // Lo que el disco no admite no se escribe
        onTextEdited: {
            if (campo.prohibidos === "")
                return
            let limpio = ""
            let malo = ""
            for (const c of text) {
                if (campo.prohibidos.indexOf(c) >= 0) malo = c
                else limpio += c
            }
            if (malo !== "") {
                const pos = cursorPosition - (text.length - limpio.length)
                text = limpio
                cursorPosition = Math.max(0, pos)
                noAdmite.texto = campo.textoNoAdmite + " «" + malo + "»"
                noAdmite.restart()
            }
        }
        color: "white"
        selectionColor: campo.acento
        selectedTextColor: "#171519"
        font.family: "Montserrat"
        font.pixelSize: 13
        font.weight: Grosor.contenido
        Component.onCompleted: Qt.callLater(campo.enfocar)
        onAccepted: campo.terminar(true)
        // Quiso escribir más de lo que el disco admite: se explica por qué (en Melon, como alerta suave)
        Keys.onPressed: (e) => {
            if (campo.limite > 0 && text.length >= campo.limite && selectedText === "" && e.text !== ""
                    && e.text.charCodeAt(0) >= 32 && !(e.modifiers & Qt.ControlModifier))
                alLimite.restart()
        }
        Keys.onEscapePressed: campo.terminar(false)
        // Perder el foco guarda. En el primer momento no: al abrirse desde un menú, el menú que se
        // cierra o la lista que se rehace pueden quitárselo un instante; se le devuelve.
        onActiveFocusChanged: {
            if (activeFocus)
                return
            if (asentado.running)
                Qt.callLater(campo.enfocar)
            else
                campo.terminar(true)
        }
    }
    // Contador discreto cuando quedan 5 o menos
    Text {
        visible: campo.quedan <= 5
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: String(Math.max(0, campo.quedan))
        font.family: "Montserrat"
        font.pixelSize: 12
        font.weight: Grosor.contenido
        color: Qt.rgba(1, 1, 1, 0.55)
    }
    // Avisos debajo del campo
    // Avisos debajo del campo, en una píldora con fondo propio (no se mezcla con lo que haya debajo)
    Rectangle {
        y: campo.height + 6
        x: 0
        z: 10
        visible: ayuda.text !== ""
        width: ayuda.implicitWidth + 24
        height: 28
        radius: 14
        color: "#2a2430"
        border.color: Qt.rgba(1, 1, 1, 0.14)
        Text {
            id: ayuda
            anchors.centerIn: parent
            text: alLimite.running ? (campo.formato ? "En " + campo.formato + " el nombre admite hasta " : "El nombre admite hasta ")
                                     + campo.limite + " caracteres"
                  : noAdmite.running ? noAdmite.texto
                  : campo.mayusculas && entrada.text.trim() !== "" && entrada.text !== entrada.text.toUpperCase()
                    ? "Se verá como «" + entrada.text.toUpperCase() + "»"
                  : campo.avisarTildes && /[^\x00-\x7f]/.test(entrada.text) ? "En otros equipos podría verse sin tildes" : ""
            font.family: "Montserrat"
            font.pixelSize: 12
            font.weight: Grosor.contenido
            color: noAdmite.running || alLimite.running ? "#fe9565" : "white"
        }
    }
    Timer {
        id: alLimite
        interval: 2600
    }
    Timer {
        id: noAdmite
        property string texto: ""
        interval: 1800
    }
    // Toma el foco con el nombre elegido sin la extensión
    Timer { id: asentado; interval: 400; running: true }
    function enfocar() {
        if (terminado)
            return
        if (entrada.activeFocus)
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
