/*
 * Borealis OS · Ajustes › Apariencia (os-ajustes § Apariencia; os-parche-color-enfasis § 6).
 * Por ahora solo COLOR › "Color de énfasis": una mezcla (Borealis · Venus · Mars · Earth · Neptune · Moon)
 * que se ve en todo el sistema. La fila muestra un punto con el degradado y el nombre; el clic abre un
 * menú flotante con 5 círculos. Se guarda con la pieza común (Tema) y todo cambia al instante.
 * Fondos, sonidos y efectos llegan con su ficha.
 */
import QtQuick
import Borealis.Texto
import "../iconos.js" as Iconos
import ".."

Item {
    id: ap
    width: parent ? parent.width : 0
    height: principal.height

    Column {
        id: principal
        width: parent.width
        Seccion { titulo: "Color"; tinta: Tema.deSeccion(ajustes.melon, Tema.mezcla); separador: false }
        Fila {
            id: filaMezcla
            titulo: "Color de énfasis"
            detalle: "Todo el sistema"
            Accessible.name: "Color de énfasis, " + Tema.mezcla + ", lista"
            onActivar: ajustes.abrirMenu(filaMezcla, Tema.mezclas.map(m => ({ valor: m.nombre, texto: m.nombre, mezcla: m })),
                                         Tema.mezcla, (v) => Tema.mezcla = v)
            // "● Neptune ⌄" en una pastilla
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: contenido.implicitWidth + 26
                height: 36
                radius: 18
                color: Qt.rgba(1, 1, 1, 0.08)
                Row {
                    id: contenido
                    x: 14
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 14
                        height: 14
                        radius: 7
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: Tema.uno }
                            GradientStop { position: 0.55; color: Tema.medio }
                            GradientStop { position: 1; color: Tema.dos }
                        }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Tema.mezcla
                        font.family: "Montserrat"
                        font.pixelSize: 15
                        font.weight: Grosor.contenido
                        color: "white"
                    }
                    Icono {
                        anchors.verticalCenter: parent.verticalCenter
                        camino: Iconos.abajo
                        lado: 16
                        trazo: 2
                        tinta: Qt.rgba(1, 1, 1, 0.7)
                    }
                }
            }
        }
    }
}
