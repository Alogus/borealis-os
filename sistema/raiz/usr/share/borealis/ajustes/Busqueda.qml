/*
 * "Busca un ajuste" (ficha § 3, Búsqueda): campo de 32 en la barra de título, radio completo,
 * blanco 8 % con borde 1 px blanco 14 %, lupa Lily 18; con foco, el aro degradado.
 * Mientras se escribe, la lista de resultados (nombre + ruta), sin que importen tildes ni mayúsculas.
 * Flechas para moverse, "Enter" abre, "Esc" borra y luego sale del campo.
 */
import QtQuick
import Borealis.Texto
import "indice.js" as Indice

Rectangle {
    id: busqueda
    property alias texto: entrada.text
    property int foco: 0
    readonly property var lista: Indice.buscar(entrada.text, ajustes.tarjetas)
    readonly property bool abierta: entrada.activeFocus && entrada.text.trim() !== ""
    function enfocar(t) {
        entrada.forceActiveFocus()
        if (t)
            entrada.text = entrada.text + t
    }
    function cerrar(limpiar) {
        if (limpiar)
            entrada.text = ""
        if (entrada.activeFocus)
            ajustes.forceActiveFocus()
    }
    onListaChanged: foco = 0

    height: 32
    radius: height / 2
    color: Qt.rgba(1, 1, 1, 0.08)
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, 0.14)
    Accessible.role: Accessible.EditableText
    Accessible.name: "Busca un ajuste"
    Aro { visible: entrada.activeFocus || zona.containsMouse; radio: busqueda.height / 2; aire: 0 }

    Icono {
        id: lupa
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        lado: 18
        trazo: 2
        tinta: "#b79cfe"
        camino: "M10.5 17a6.5 6.5 0 1 0 0-13 6.5 6.5 0 0 0 0 13zM15.3 15.3L20 20"
    }
    Text {
        visible: entrada.text === ""
        x: lupa.x + lupa.width + 8
        anchors.verticalCenter: parent.verticalCenter
        text: "Busca un ajuste"
        font.family: "Montserrat"
        font.pixelSize: 13
        font.weight: Grosor.contenido
        color: Qt.rgba(1, 1, 1, 0.6)
    }
    TextInput {
        id: entrada
        x: lupa.x + lupa.width + 8
        width: parent.width - x - 14
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        font.family: "Montserrat"
        font.pixelSize: 13
        font.weight: Grosor.contenido
        color: "white"
        selectionColor: "#3c3448"
        Keys.onPressed: (e) => {
            if (e.key === Qt.Key_Down) {
                busqueda.foco = Math.min(busqueda.lista.length - 1, busqueda.foco + 1)
            } else if (e.key === Qt.Key_Up) {
                busqueda.foco = Math.max(0, busqueda.foco - 1)
            } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                if (busqueda.lista[busqueda.foco])
                    ajustes.irAResultado(busqueda.lista[busqueda.foco])
            } else if (e.key === Qt.Key_Escape) {
                if (entrada.text !== "")
                    entrada.text = ""
                else
                    busqueda.cerrar()
            } else {
                return
            }
            e.accepted = true
        }
    }
    MouseArea {
        id: zona
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.IBeamCursor
        onClicked: entrada.forceActiveFocus()
    }
}
