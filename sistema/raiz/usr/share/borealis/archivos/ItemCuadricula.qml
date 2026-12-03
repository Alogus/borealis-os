// Un elemento en la cuadrícula (ficha os-archivos § 2 y § 3): celda de 112, miniatura 72 × 56; fotos y
// videos con su miniatura real (entra con fundido de 120 ms, en la misma celda: nada cambia de tamaño).
// Ratón encima: borde (aro). Elegido: tinte del énfasis; el elegido con el foco lleva además el borde.
// Clic fuera: nada elegido. Cortado: al 45 %.
// Se arrastra (lo elegido) y, si es carpeta, recibe lo que se suelta encima.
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
    required property bool carpeta
    required property bool elegido
    property bool conFoco: false
    property bool renombrando: false
    property bool cortado: false
    property bool arrastrable: true
    property bool soltable: true
    property string uris: ""                 // lo que se lleva al arrastrar (lo pone la ventana)
    property color acento: "#b79cfe"
    signal presion(int modificadores, int boton, real x, real y)
    signal clic(int modificadores)
    signal abrir()
    signal empiezaArrastre()
    signal renombrar(string nuevo)
    signal noRenombrar()
    signal soltaron(var urls, bool copiar)

    width: 112
    height: 122
    z: renombrando ? 10 : 0

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: soltar.containsDrag ? Qt.tint("#26212b", Qt.rgba(item.acento.r, item.acento.g, item.acento.b, 0.32))
             : item.elegido ? Qt.tint("#26212b", Qt.rgba(item.acento.r, item.acento.g, item.acento.b, 0.22))
             : (zona.containsMouse ? "#26212b" : "transparent")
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
        visible: !item.renombrando && (zona.containsMouse || (item.conFoco && item.elegido))
        radio: 16
        aire: 2
    }

    Item {
        id: dibujo
        x: (parent.width - 72) / 2
        y: 10
        width: 72
        height: 56
        opacity: item.cortado ? 0.45 : 1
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
        id: nombreTexto
        visible: !item.renombrando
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
        opacity: item.cortado ? 0.45 : 1
    }

    MouseArea {
        id: zona
        anchors.fill: parent
        enabled: !item.renombrando
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        drag.target: item.arrastrable ? fantasma : null
        drag.threshold: 8
        onPressed: (m) => item.presion(m.modifiers, m.button, m.x, m.y)
        onClicked: (m) => { if (m.button === Qt.LeftButton) item.clic(m.modifiers) }
        onDoubleClicked: (m) => { if (m.button === Qt.LeftButton) item.abrir() }
        onReleased: { fantasma.x = 0; fantasma.y = 0 }
    }
    // Lo que se arrastra (la ventana del sistema dibuja el arrastre)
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
        anchors.fill: parent
        enabled: item.carpeta && item.soltable
        onDropped: (d) => {
            item.soltaron(d.urls.map(u => String(u)), (d.modifiers & Qt.ControlModifier) !== 0)
            d.accept(Qt.CopyAction)
        }
    }

    // Cambiar nombre (F2): campo en el lugar del nombre; crece y se encoge con el texto
    Loader {
        active: item.renombrando
        x: (item.width - width) / 2
        y: nombreTexto.y - 4
        sourceComponent: CampoNombre {
            texto: item.nombre
            carpeta: item.carpeta
            acento: item.acento
            maximo: 200
            centrado: true
            onListo: (nuevo) => item.renombrar(nuevo)
            onCancelado: item.noRenombrar()
        }
    }
}
