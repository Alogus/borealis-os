// Panel izquierdo de Archivos (ficha os-archivos § 1): TUS CARPETAS, DISCOS y la Papelera.
// Filas de 30 con 8 entre ellas; nombres largos con "…"; la carpeta abierta en el color de énfasis.
import QtQuick
import Borealis.Texto
import "iconos.js" as Iconos

Flickable {
    id: lateral
    property string actual: ""             // la carpeta abierta
    property color acento: "#b79cfe"
    signal ir(string ruta)
    // Soltaron algo sobre una fila (mueve, copia a otro disco o manda a la Papelera)
    signal soltaron(var urls, string ruta, bool copiar)

    contentHeight: columna.height + 8
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    // ¿Esta fila es la carpeta abierta (o la contiene)? Inicio y Este PC solo si es justo esa
    function abierta(ruta) {
        if (actual === ruta)
            return true
        if (ruta === lugares.casa || ruta === "equipo")
            return false
        return actual.indexOf(ruta + "/") === 0
    }

    component Titulo: Text {
        leftPadding: 10
        topPadding: 12
        font.family: "Montserrat"
        font.pixelSize: 12
        font.weight: Grosor.titulo
        font.letterSpacing: 12 * 0.08
    }

    component Fila: Item {
        id: fila
        property string nombre: ""
        property string ruta: ""
        property string icono: ""
        property string extra: ""          // a la derecha (número de la Papelera)
        property real usado: -1            // Este PC: barra de espacio ocupado (0 a 1)
        readonly property bool esAbierta: lateral.abierta(ruta)
        width: columna.width
        height: 30
        Accessible.role: Accessible.Button
        Accessible.name: nombre
        activeFocusOnTab: true

        Rectangle {
            anchors.fill: parent
            radius: 15
            color: soltarAqui.containsDrag ? Qt.tint("#26212b", Qt.rgba(lateral.acento.r, lateral.acento.g, lateral.acento.b, 0.32))
                 : fila.esAbierta || encima.hovered ? "#26212b" : "transparent"
        }
        Aro {
            visible: encima.hovered || fila.activeFocus
            radio: 15
            aire: 1
        }
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            Icono {
                anchors.verticalCenter: parent.verticalCenter
                camino: Iconos.lugares[fila.icono] || Iconos.carpeta
                lado: 18
                trazo: 1.8
                tinta: fila.esAbierta ? lateral.acento : "white"
            }
            Text {
                id: texto
                width: parent.width - 28 - (derecha.visible ? derecha.width + 10 : 0)
                anchors.verticalCenter: parent.verticalCenter
                text: fila.nombre
                elide: Text.ElideRight
                font.family: "Montserrat"
                font.pixelSize: 14
                font.weight: Grosor.contenido
                color: fila.esAbierta ? lateral.acento : "white"
            }
            Item {
                id: derecha
                visible: fila.extra !== "" || fila.usado >= 0
                width: fila.usado >= 0 ? 34 : numero.implicitWidth
                height: 20
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    id: numero
                    visible: fila.extra !== ""
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: fila.extra
                    font.family: "Montserrat"
                    font.pixelSize: 12
                    font.weight: Grosor.contenido
                    color: Qt.rgba(1, 1, 1, 0.55)
                }
                Rectangle {
                    visible: fila.usado >= 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 4
                    radius: 2
                    color: Qt.rgba(1, 1, 1, 0.14)
                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, fila.usado))
                        height: parent.height
                        radius: 2
                        color: lateral.acento
                    }
                }
            }
        }
        HoverHandler { id: encima }
        TapHandler { onTapped: lateral.ir(fila.ruta) }
        DropArea {
            id: soltarAqui
            anchors.fill: parent
            enabled: fila.ruta !== "equipo"
            onDropped: (d) => {
                lateral.soltaron(d.urls.map(u => String(u)), fila.ruta, (d.modifiers & Qt.ControlModifier) !== 0)
                d.accept(Qt.CopyAction)
            }
        }
        Keys.onReturnPressed: lateral.ir(fila.ruta)
        Keys.onSpacePressed: lateral.ir(fila.ruta)
    }

    Column {
        id: columna
        x: 12
        width: lateral.width - 24
        spacing: 8

        Titulo { text: "TUS CARPETAS"; color: lateral.acento }      // en el color de énfasis (grosor del texto § 3)
        Repeater {
            model: lugares.carpetas
            delegate: Fila {
                required property var modelData
                nombre: modelData.nombre
                ruta: modelData.ruta
                icono: modelData.icono
            }
        }
        Titulo { text: "DISCOS"; color: lateral.acento }
        Repeater {
            model: lugares.discos
            delegate: Fila {
                required property var modelData
                nombre: modelData.nombre
                ruta: modelData.ruta
                icono: modelData.icono
                usado: modelData.ruta === "equipo" && modelData.total > 0 ? 1 - modelData.libre / modelData.total : -1
            }
        }
        Item {
            width: columna.width
            height: 9
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                x: 10
                width: parent.width - 20
                height: 1
                color: Qt.rgba(1, 1, 1, 0.12)
            }
        }
        Fila {
            nombre: "Papelera"
            ruta: lugares.papelera
            icono: "user-trash"
            extra: lugares.enPapelera > 0 ? String(lugares.enPapelera) : ""
        }
    }
}
