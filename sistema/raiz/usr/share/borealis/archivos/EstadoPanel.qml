// Estado del panel (avisos y permisos § 4): cuando no se puede ver nada del lugar, el panel entero lo
// explica. Es el mismo molde que "Esta carpeta está vacía" y "Sin resultados". Dibujo de 96 (círculo
// blanco al 4 % y trazo de 4 con el degradado de la mezcla, o gris al 45 % si no hay nada que hacer),
// título 19/700, texto 13,5 (2 líneas, 440 de ancho), botones a 10 (el principal en degradado, solo si
// hay algo que hacer) y una nota opcional de 12. Entra con fundido y 6 px de subida en 360 ms.
import QtQuick
import Borealis.Texto
import "iconos.js" as Iconos

Item {
    id: estado
    property string clave: ""               // al cambiar, vuelve a entrar
    property string glifo: ""
    property string dibujo: ""               // candado · ya-no-esta · prohibido (del kit); vacío = glifo gris
    property string titulo: ""
    property string texto: ""
    property var botones: []                // [{ texto, principal, hacer }]
    property string nota: ""

    width: columna.width
    height: columna.height
    onClaveChanged: if (visible) entrar.restart()
    onVisibleChanged: if (visible) { entrar.restart(); Qt.callLater(enfocar) }
    function enfocar() {
        for (let i = filaBotones.children.length - 1; i >= 0; --i) {
            const b = filaBotones.children[i]
            if (b.visible && b.esPrincipal) { b.forceActiveFocus(); return }
        }
    }
    Accessible.role: Accessible.AlertMessage
    Accessible.name: titulo + ". " + texto

    Column {
        id: columna
        width: 440
        spacing: 0
        Item {
            id: dibujo
            anchors.horizontalCenter: parent.horizontalCenter
            width: 96
            height: 96
            // Los dibujos del kit de carpetas (candado, carpeta punteada y prohibido): ya traen su círculo y
            // el degradado de las carpetas de cada mezcla
            Image {
                visible: estado.dibujo !== ""
                anchors.fill: parent
                sourceSize: Qt.size(192, 192)
                source: estado.dibujo === "" ? ""
                      : estado.dibujo === "prohibido" ? "estados/borealis-estado-prohibido.svg"
                      : "estados/" + Tema.mezcla.toLowerCase() + "/borealis-estado-" + estado.dibujo + ".svg"
            }
            // Los demás estados (vacía, sin resultados, Papelera): círculo al 4 % y el glifo en gris
            Rectangle {
                visible: estado.dibujo === ""
                anchors.fill: parent
                radius: 48
                color: Qt.rgba(1, 1, 1, 0.04)
            }
            Icono {
                visible: estado.dibujo === ""
                anchors.centerIn: parent
                camino: estado.glifo
                lado: 56
                trazo: 1.7
                tinta: Qt.rgba(1, 1, 1, 0.45)
            }
        }
        Item { width: 1; height: 16 }
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: estado.titulo
            font.family: "Montserrat"
            font.pixelSize: 19
            font.weight: Grosor.titulo
            color: "white"
        }
        Item { width: 1; height: 8 }
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            lineHeight: 1.4
            text: estado.texto
            font.family: "Montserrat"
            font.pixelSize: 14
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.75)
        }
        Item { width: 1; height: estado.botones.length ? 20 : 0 }
        Row {
            id: filaBotones
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10
            Repeater {
                model: estado.botones
                delegate: Boton {
                    required property var modelData
                    readonly property bool esPrincipal: !!modelData.principal || estado.botones.length === 1
                    texto: modelData.texto
                    estilo: modelData.principal ? "p" : ""
                    onPulsado: if (modelData.hacer) modelData.hacer()
                }
            }
        }
        Item { width: 1; height: estado.nota !== "" ? 12 : 0 }
        Text {
            visible: estado.nota !== ""
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: estado.nota
            font.family: "Montserrat"
            font.pixelSize: 12
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.55)
        }
    }

    ParallelAnimation {
        id: entrar
        NumberAnimation { target: columna; property: "opacity"; from: 0; to: 1; duration: 360; easing.type: Easing.OutCubic }
        NumberAnimation { target: columna; property: "y"; from: 6; to: 0; duration: 360; easing.type: Easing.OutCubic }
    }
}
