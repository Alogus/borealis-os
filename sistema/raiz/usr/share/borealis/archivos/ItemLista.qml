// Un elemento en la lista (ficha os-archivos § 2): fila de 44 con radio completo. Tamaño y fechas
// tienen su ancho reservado y entran con fundido (velocidad § 4.6): nada salta, sin "—".
import QtQuick
import org.kde.kirigami as Kirigami
import "formato.js" as Formato

Item {
    id: item
    required property int index
    required property string nombre
    required property string icono
    required property string iconoRespaldo
    required property string tipo
    required property bool carpeta
    required property bool nuevo
    required property bool tieneDetalles
    required property double tamano
    required property double cambiado
    required property double creado
    property var columnas: ["tamano", "cambiado"]
    property bool elegido: false
    property bool conFoco: false
    property color acento: "#b79cfe"
    signal elegir()
    signal abrir()

    height: 50

    Rectangle {
        id: fondo
        anchors.fill: parent
        anchors.topMargin: 3
        anchors.bottomMargin: 3
        radius: 22
        color: item.elegido ? Qt.tint("#26212b", Qt.rgba(item.acento.r, item.acento.g, item.acento.b, 0.22))
                            : (encima.hovered ? "#26212b" : "transparent")
        Rectangle {
            anchors.fill: parent
            radius: 22
            color: item.acento
            opacity: item.nuevo ? 0.22 : 0
            Behavior on opacity { NumberAnimation { duration: 1200 } }
        }
        Aro {
            visible: item.conFoco
            radio: 22
            aire: 2
        }
        Row {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 12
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
            Text {
                width: parent.width - 42 - item.columnas.length * 116 - 40
                anchors.verticalCenter: parent.verticalCenter
                text: item.nombre
                elide: Text.ElideRight
                font.family: "Montserrat"
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: "white"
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

    HoverHandler { id: encima }
    TapHandler {
        onTapped: item.elegir()
        onDoubleTapped: item.abrir()
    }
}
