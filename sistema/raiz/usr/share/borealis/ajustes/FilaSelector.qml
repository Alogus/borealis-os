/*
 * Fila con selector de 2–3 opciones (ficha § 4): el espacio del check está reservado, así al
 * elegir solo cambian la selección y el check (nada se mueve ni se recarga).
 * "Izquierda"/"Derecha" cambian la opción con el teclado.
 */
import QtQuick
import Borealis.Texto
import "iconos.js" as Iconos

Fila {
    id: fs
    property var opciones: []        // [{valor, texto}]
    property string actual: ""
    signal elegir(string valor)
    // El ratón pasa por una opción ("" al salir): para la vista previa "enfocar = ver"
    signal asomar(string valor)
    function indiceActual() { return opciones.findIndex(o => o.valor === actual) }
    function izquierda() {
        const i = indiceActual()
        if (i > 0) { elegir(opciones[i - 1].valor); return true }
        return i >= 0
    }
    function derecha() {
        const i = indiceActual()
        if (i < opciones.length - 1) { elegir(opciones[i + 1].valor); return true }
        return true
    }
    onActivar: derecha()
    Accessible.name: titulo + ", " + (opciones[indiceActual()] ? opciones[indiceActual()].texto : "") + ", selector"

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: botones.implicitWidth + 8
        height: 38
        radius: 19
        color: Qt.rgba(1, 1, 1, 0.08)
        Row {
            id: botones
            x: 4
            y: 4
            spacing: 4
            Repeater {
                model: fs.opciones
                delegate: Rectangle {
                    id: opcion
                    required property var modelData
                    readonly property bool elegida: modelData.valor === fs.actual
                    width: fila.implicitWidth + 22
                    height: 30
                    radius: 15
                    color: elegida ? "#3c3448" : "transparent"
                    Behavior on color { ColorAnimation { duration: 180 } }
                    Row {
                        id: fila
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 5
                        Icono {
                            anchors.verticalCenter: parent.verticalCenter
                            camino: Iconos.check
                            lado: 14
                            trazo: 2.6
                            tinta: Tema.base
                            opacity: opcion.elegida ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: 180 } }
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: opcion.modelData.texto
                            font.family: "Montserrat"
                            font.pixelSize: 14
                            font.weight: Grosor.contenido
                            color: opcion.elegida ? "white" : Qt.rgba(1, 1, 1, 0.78)
                        }
                    }
                    HoverHandler {
                        onHoveredChanged: fs.asomar(hovered ? opcion.modelData.valor : "")
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            ajustes.enfocarFila(fs)
                            fs.elegir(opcion.modelData.valor)
                        }
                    }
                }
            }
        }
    }
}
