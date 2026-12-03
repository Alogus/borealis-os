// Un elemento en la lista (ficha os-archivos § 2 y § 3): fila de 44 con radio completo. Tamaño y fechas
// tienen su ancho reservado y entran con fundido (velocidad § 4.6): nada salta, sin "—".
// Ratón encima: borde (aro). Elegido: tinte del énfasis; el elegido con el foco lleva además el borde.
// Clic fuera: nada elegido. Cortado: al 45 %.
import QtQuick
import org.kde.kirigami as Kirigami
import "formato.js" as Formato

Item {
    id: item
    required property int index
    required property string nombre
    required property string ruta
    required property string icono
    required property string iconoRespaldo
    required property string tipo
    required property bool carpeta
    required property bool nuevo
    required property bool elegido
    required property bool tieneDetalles
    required property double tamano
    required property double cambiado
    required property double creado
    property var columnas: ["tamano", "cambiado"]
    property bool conFoco: false
    property bool renombrando: false
    property bool cortado: false
    property bool arrastrable: true
    property bool soltable: true
    property string uris: ""
    property color acento: "#b79cfe"
    signal presion(int modificadores, int boton, real x, real y)
    signal clic(int modificadores)
    signal abrir()
    signal empiezaArrastre()
    signal renombrar(string nuevo)
    signal noRenombrar()
    signal soltaron(var urls, bool copiar)

    height: 50
    readonly property real anchoNombre: width - 24 - 42 - columnas.length * 116 - 40

    Rectangle {
        id: fondo
        anchors.fill: parent
        anchors.topMargin: 3
        anchors.bottomMargin: 3
        radius: 22
        color: soltar.containsDrag ? Qt.tint("#26212b", Qt.rgba(item.acento.r, item.acento.g, item.acento.b, 0.32))
             : item.elegido ? Qt.tint("#26212b", Qt.rgba(item.acento.r, item.acento.g, item.acento.b, 0.22))
             : (zona.containsMouse ? "#26212b" : "transparent")
        Rectangle {
            anchors.fill: parent
            radius: 22
            color: item.acento
            opacity: item.nuevo ? 0.22 : 0
            Behavior on opacity { NumberAnimation { duration: 1200 } }
        }
        Aro {
            visible: !item.renombrando && (zona.containsMouse || (item.conFoco && item.elegido))
            radio: 22
            aire: 2
        }
        Row {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 12
            opacity: item.cortado ? 0.45 : 1
            Item {
                width: 30
                height: 30
                anchors.verticalCenter: parent.verticalCenter
                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: 22
                    height: 22
                    source: item.icono
                    fallback: item.iconoRespaldo
                }
            }
            Item {
                id: celdaNombre
                width: item.anchoNombre
                height: parent.height
                Text {
                    visible: !item.renombrando
                    width: parent.width
                    anchors.verticalCenter: parent.verticalCenter
                    text: item.nombre
                    elide: Text.ElideRight
                    font.family: "Montserrat"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: "white"
                }
                // Cambiar nombre: el campo crece con el texto hasta el ancho de la columna
                Loader {
                    active: item.renombrando
                    x: -10
                    anchors.verticalCenter: parent.verticalCenter
                    sourceComponent: CampoNombre {
                        texto: item.nombre
                        carpeta: item.carpeta
                        acento: item.acento
                        maximo: celdaNombre.width + 10
                        onListo: (nuevo) => item.renombrar(nuevo)
                        onCancelado: item.noRenombrar()
                    }
                }
            }
            Repeater {
                model: item.columnas
                delegate: Text {
                    required property string modelData
                    width: 104
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                    font.family: "Montserrat"
                    font.pixelSize: 13
                    color: Qt.rgba(1, 1, 1, 0.6)
                    text: modelData === "tamano" ? (item.carpeta ? "" : Formato.tamano(item.tamano))
                        : modelData === "cambiado" ? Formato.fecha(item.cambiado)
                        : modelData === "creado" ? Formato.fecha(item.creado)
                        : item.tipo
                    opacity: modelData === "tipo" || item.tieneDetalles ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 120 } }
                }
            }
            Item { width: 28; height: 1 }
        }
    }

    MouseArea {
        id: zona
        anchors.fill: fondo
        enabled: !item.renombrando
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        drag.target: item.arrastrable ? fantasma : null
        drag.threshold: 8
        onPressed: (m) => item.presion(m.modifiers, m.button, m.x, m.y + fondo.y)
        onClicked: (m) => { if (m.button === Qt.LeftButton) item.clic(m.modifiers) }
        onDoubleClicked: (m) => { if (m.button === Qt.LeftButton) item.abrir() }
        onReleased: { fantasma.x = 0; fantasma.y = 0 }
    }
    Item {
        id: fantasma
        width: 1
        height: 1
        Drag.active: zona.drag.active
        Drag.dragType: Drag.Automatic
        Drag.supportedActions: Qt.CopyAction | Qt.MoveAction
        Drag.proposedAction: Qt.MoveAction
        Drag.mimeData: ({ "text/uri-list": item.uris })
        Drag.onActiveChanged: if (Drag.active) item.empiezaArrastre()
    }
    DropArea {
        id: soltar
        anchors.fill: fondo
        enabled: item.carpeta && item.soltable
        onDropped: (d) => {
            item.soltaron(d.urls.map(u => String(u)), (d.modifiers & Qt.ControlModifier) !== 0)
            d.accept(Qt.CopyAction)
        }
    }
}
