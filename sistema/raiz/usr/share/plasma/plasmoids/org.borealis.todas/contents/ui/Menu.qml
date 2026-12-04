/*
 * Borealis OS · Menú de una app en Todas las apps (clic derecho, mantener presionado,
 * tecla de menú o "Shift" + "F10"). Como el prototipo: ancho 230, relleno 8, radio 18,
 * fondo rgba(23,21,25,0.95), borde 1 px blanco 14 %; arriba el icono de 48 y el nombre;
 * filas de 40, radio 12, icono de 18.
 */
import QtQuick
import Borealis.Texto
import org.kde.kirigami as Kirigami

Rectangle {
    id: menu
    property var app: null
    property var opciones: []              // [{ accion, texto, icono }]
    property int elegida: 0
    signal elegir(string accion)
    signal cerrar()

    width: 230
    height: columna.height + 16
    radius: 18
    color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.95)
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, 0.14)
    focus: visible

    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Escape) {
            menu.cerrar()
        } else if (e.key === Qt.Key_Down) {
            elegida = (elegida + 1) % opciones.length
        } else if (e.key === Qt.Key_Up) {
            elegida = (elegida - 1 + opciones.length) % opciones.length
        } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
            menu.elegir(opciones[elegida].accion)
        }
        e.accepted = true
    }

    // Un clic fuera del menú lo cierra
    MouseArea { anchors.fill: parent }

    Column {
        id: columna
        x: 8
        y: 8
        width: parent.width - 16
        Row {
            height: 64
            spacing: 10
            leftPadding: 2
            Kirigami.Icon {
                anchors.verticalCenter: parent.verticalCenter
                width: 48
                height: 48
                source: menu.app ? menu.app.icono : ""
                fallback: "application-x-executable"
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: columna.width - 64
                elide: Text.ElideRight
                text: menu.app ? menu.app.nombre : ""
                font.family: "Montserrat"
                font.pixelSize: 14
                font.weight: Grosor.titulo
                color: "white"
            }
        }
        Repeater {
            model: menu.opciones
            Rectangle {
                id: fila
                width: columna.width
                height: 40
                radius: 12
                readonly property bool resaltada: areaFila.containsMouse || index === menu.elegida
                color: resaltada ? "#26212b" : "transparent"
                Accessible.role: Accessible.MenuItem
                Accessible.name: modelData.texto
                Row {
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 12
                    Icono {
                        anchors.verticalCenter: parent.verticalCenter
                        tamano: 18
                        caminos: modelData.icono
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.texto
                        font.family: "Montserrat"
                        font.pixelSize: 14
                        font.weight: Grosor.contenido
                        color: "white"
                    }
                }
                MouseArea {
                    id: areaFila
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: menu.elegida = index
                    onClicked: menu.elegir(modelData.accion)
                }
            }
        }
    }
}
