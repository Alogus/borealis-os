// Fila con lista desplegable (ficha § 4): el valor en una pastilla con flecha; "Enter" o clic abre
// el menú con check en la elegida y "Recomendada" donde aplique.
import QtQuick
import Borealis.Texto
import "iconos.js" as Iconos

Fila {
    id: fdd
    property var opciones: []        // [{valor, texto, nota}]
    property string actual: ""
    signal elegir(string valor)
    readonly property string textoActual: {
        const o = opciones.find(x => x.valor === actual)
        return o ? o.texto : actual
    }
    onActivar: ajustes.abrirMenu(fdd, opciones, actual, (v) => fdd.elegir(v))
    Accessible.name: titulo + ", " + textoActual + ", lista"

    Rectangle {
        id: pastilla
        anchors.verticalCenter: parent.verticalCenter
        width: contenido.implicitWidth + 26
        height: 36
        radius: 18
        color: Qt.rgba(1, 1, 1, 0.08)
        Row {
            id: contenido
            x: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: fdd.textoActual
                font.family: "Montserrat"
                font.pixelSize: 15
                font.weight: Grosor.contenido
                color: "white"
            }
            Icono {
                anchors.verticalCenter: parent.verticalCenter
                camino: Iconos.abajo
                lado: 16
                trazo: 2.2
                tinta: Qt.rgba(1, 1, 1, 0.8)
            }
        }
    }
}
