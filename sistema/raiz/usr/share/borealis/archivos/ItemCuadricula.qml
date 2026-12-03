// Un elemento en la cuadrícula (ficha os-archivos § 2): celda de 112, miniatura 72 × 56; fotos y
// videos con su miniatura real (entra con fundido de 120 ms, en la misma celda: nada cambia de tamaño).
import QtQuick
import QtQuick.Effects
import org.kde.kirigami as Kirigami

Item {
    id: item
    required property int index
    required property string nombre
    required property string ruta
    required property string icono
    required property string iconoRespaldo
    required property bool miniatura
    required property bool nuevo
    property bool elegido: false
    property bool conFoco: false
    property color acento: "#b79cfe"
    signal elegir()
    signal abrir()

    width: 112
    height: 122

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: item.elegido ? Qt.tint("#26212b", Qt.rgba(item.acento.r, item.acento.g, item.acento.b, 0.22))
                            : (encima.hovered ? "#26212b" : "transparent")
    }
    // Llegó mientras mirabas: tinte suave que se apaga en 1,2 s (velocidad § 4.8)
    Rectangle {
        anchors.fill: parent
        radius: 16
        color: item.acento
        opacity: item.nuevo ? 0.22 : 0
        Behavior on opacity { NumberAnimation { duration: 1200 } }
    }
    // El aro solo va en el elemento con el foco
    Aro {
        visible: item.conFoco
        radio: 16
        aire: 2
    }

    Item {
        id: dibujo
        x: (parent.width - 72) / 2
        y: 10
        width: 72
        height: 56
        Kirigami.Icon {
            anchors.centerIn: parent
            width: 56
            height: 56
            source: item.icono
            fallback: item.iconoRespaldo
            visible: !foto.visible || foto.status !== Image.Ready
        }
        Image {
            id: foto
            anchors.fill: parent
            visible: item.miniatura && status === Image.Ready
            source: item.miniatura ? "image://miniatura/" + encodeURIComponent(item.ruta) : ""
            sourceSize: Qt.size(144, 112)
            asynchronous: true
            cache: true
            fillMode: Image.PreserveAspectCrop
            opacity: status === Image.Ready ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 120 } }
            layer.enabled: visible
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: mascara
            }
        }
        Rectangle {
            id: mascara
            anchors.fill: parent
            radius: 10
            visible: false
            layer.enabled: true
        }
    }

    Text {
        x: 6
        y: dibujo.y + dibujo.height + 8
        width: parent.width - 12
        horizontalAlignment: Text.AlignHCenter
        text: item.nombre
        wrapMode: Text.Wrap
        maximumLineCount: 2
        elide: Text.ElideRight
        lineHeight: 1.3
        font.family: "Montserrat"
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: "white"
    }

    HoverHandler { id: encima }
    TapHandler {
        onTapped: item.elegir()
        onDoubleTapped: item.abrir()
    }
}
