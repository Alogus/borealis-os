// Un elemento en la lista (ficha os-archivos § 2 y § 3): fila de 44 con radio completo (Detalles).
// v1.2 Contenido: fila de 68 (radio 26) con icono 48 (o miniatura 56 × 48), nombre, "Tipo · EXT" debajo y
// tamaño y fecha a la derecha. Tamaño y fechas
// tienen su ancho reservado y entran con fundido (velocidad § 4.6): nada salta, sin "—".
// Ratón encima: borde (aro). Elegido: tinte del énfasis; el elegido con el foco lleva además el borde.
// Clic fuera: nada elegido. Cortado: al 45 %.
import QtQuick
import Borealis.Texto
import QtQuick.Effects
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
    required property bool restringido
    property bool administra: false          // la cuenta administra el PC: candado; si no, prohibido
    property bool sinEmblemas: false         // en modo administradora no se muestran los candados
    readonly property string emblema: restringido && !sinEmblemas ? (administra ? "candado" : "prohibido") : ""
    readonly property bool atenuado: cortado || emblema === "prohibido"
    required property bool tieneDetalles
    required property bool miniatura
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
    property color acento: Tema.base
    property bool contenido: false          // vista Contenido
    readonly property real radio: contenido ? 26 : 22
    signal presion(int modificadores, int boton, real x, real y)
    signal clic(int modificadores)
    signal abrir()
    signal empiezaArrastre()
    signal llevar(url imagen, real x, real y)
    signal soltaron(var urls, bool copiar)
    signal arrastreSobre(var urls, real x, real y)       // para la píldora "Copiar"/"Mover"
    signal arrastreFuera()

    height: contenido ? 74 : 50
    readonly property real anchoNombre: contenido ? width - 24 - 68 - 116 - 12 - 28
                                                  : width - 24 - 42 - columnas.length * 116 - 40
    // "Documento · PDF" (las carpetas, solo su tipo)
    readonly property string tipoYExtension: {
        const punto = nombre.lastIndexOf(".")
        return carpeta || punto <= 0 ? tipo : tipo + " · " + nombre.slice(punto + 1).toUpperCase()
    }

    Rectangle {
        id: fondo
        anchors.fill: parent
        anchors.topMargin: 3
        anchors.bottomMargin: 3
        radius: item.radio
        color: soltar.resaltada ? Qt.tint("#26212b", Qt.rgba(item.acento.r, item.acento.g, item.acento.b, 0.32))
             : item.elegido ? Qt.tint("#26212b", Qt.rgba(item.acento.r, item.acento.g, item.acento.b, 0.22))
             : (zona.containsMouse ? "#26212b" : "transparent")
        Rectangle {
            anchors.fill: parent
            radius: item.radio
            color: item.acento
            opacity: item.nuevo ? 0.22 : 0
            Behavior on opacity { NumberAnimation { duration: 1200 } }
        }
        Aro {
            visible: !item.renombrando && (zona.containsMouse || (item.conFoco && item.elegido))
            radio: item.radio
            aire: 2
        }
        Row {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 12
            opacity: item.atenuado ? 0.45 : 1
            Item {
                id: iconoFila
                width: item.contenido ? 56 : 30
                height: item.contenido ? 48 : 30
                anchors.verticalCenter: parent.verticalCenter
                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: item.contenido ? 48 : 22
                    height: width
                    opacity: sistema.iconosOcultos ? 0.35 : 1                 // al cambiar la mezcla: se atenúa y vuelve, suave
                    Behavior on opacity { NumberAnimation { duration: sistema.iconosOcultos ? 320 : 480; easing.type: Easing.InOutQuad } }
                    source: sistema.recargandoIconos ? "" : item.icono      // se vuelve a pedir al cambiar el tema
                    fallback: item.iconoRespaldo
                    visible: !foto.visible || foto.status !== Image.Ready
                }
                Image {
                    id: foto
                    anchors.fill: parent
                    visible: item.contenido && item.miniatura && status === Image.Ready
                    source: item.contenido && item.miniatura ? "image://miniatura/" + encodeURIComponent(item.ruta) : ""
                    sourceSize: Qt.size(112, 96)
                    asynchronous: true
                    cache: true
                    fillMode: Image.PreserveAspectCrop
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
            Item {
                id: celdaNombre
                width: item.anchoNombre
                height: parent.height
                Column {
                    visible: !item.renombrando && item.contenido
                    width: parent.width
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3
                    Text {
                        width: parent.width
                        text: item.nombre
                        elide: Text.ElideRight
                        font.family: "Montserrat"
                        font.pixelSize: 14
                        font.weight: Grosor.contenido
                        color: "white"
                    }
                    Text {
                        width: parent.width
                        text: item.tipoYExtension
                        elide: Text.ElideRight
                        font.family: "Montserrat"
                        font.pixelSize: 12
                        font.weight: Grosor.contenido
                        color: Qt.rgba(1, 1, 1, 0.55)
                    }
                }
                Text {
                    visible: !item.renombrando && !item.contenido
                    width: parent.width
                    anchors.verticalCenter: parent.verticalCenter
                    text: item.nombre
                    elide: Text.ElideRight
                    font.family: "Montserrat"
                    font.pixelSize: 13
                    font.weight: Grosor.contenido
                    color: "white"
                }
            }
            // Contenido: tamaño y fecha, uno debajo del otro, a la derecha
            Column {
                visible: item.contenido
                width: 104
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                opacity: item.tieneDetalles ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 120 } }
                Repeater {
                    model: [item.carpeta ? "" : Formato.tamano(item.tamano), Formato.fecha(item.cambiado)]
                    Text {
                        required property string modelData
                        width: 104
                        horizontalAlignment: Text.AlignRight
                        elide: Text.ElideRight
                        text: modelData
                        font.family: "Montserrat"
                        font.pixelSize: 12
                        font.weight: Grosor.contenido
                        color: Qt.rgba(1, 1, 1, 0.6)
                    }
                }
            }
            Repeater {
                model: item.contenido ? [] : item.columnas
                delegate: Text {
                    required property string modelData
                    width: 104
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                    font.family: "Montserrat"
                    font.weight: Grosor.contenido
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
        // Emblema de permisos abajo a la derecha del icono (fuera de la atenuación de la fila)
        Emblema {
            readonly property real icono: item.contenido ? 48 : 22
            readonly property real desborde: item.contenido ? 4 : 5
            tipo: item.emblema
            lado: item.contenido ? 20 : 16
            x: 12 + (iconoFila.width + icono) / 2 + desborde - lado
            y: (parent.height - iconoFila.height) / 2 + (iconoFila.height + icono) / 2 + desborde - lado
            z: 2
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
        onPressed: (m) => {
            item.presion(m.modifiers, m.button, m.x, m.y + fondo.y)
        }
        onClicked: (m) => { if (m.button === Qt.LeftButton) item.clic(m.modifiers) }
        // Con un arrastre en marcha no se abre nada: abrir cambia la carpeta y borra este icono mientras
        // el arrastre lo usa (Archivos se caía al hacer doble clic con un leve movimiento del ratón)
        onDoubleClicked: (m) => { if (m.button === Qt.LeftButton && !zona.drag.active) item.abrir() }
        onReleased: { fantasma.x = 0; fantasma.y = 0 }
        // Pasó el umbral: el arrastre lo lleva la ventana (una pieza que no desaparece si la carpeta
        // cambia mientras tanto; antes lo llevaba este icono y Archivos se caía al borrarse)
        // La foto del icono (pegada al cursor) se toma recién aquí, al empezar a arrastrar: si se tomaba al
        // presionar, un doble clic cambiaba la carpeta antes de terminarla y Archivos se caía
        drag.onActiveChanged: if (drag.active) {
            item.empiezaArrastre()
            const ax = iconoFila.width / 2, ay = iconoFila.height / 2
            if (!iconoFila.grabToImage(r => { if (item) item.llevar(r.url, ax, ay) }))
                item.llevar("", ax, ay)
            fantasma.x = 0
            fantasma.y = 0
        }
    }
    Item {
        id: fantasma
        width: 1
        height: 1
    }
    SoltarAqui {
        id: soltar
        anchors.fill: fondo
        enabled: item.carpeta && item.soltable
        ruta: item.ruta
        onAbrir: item.abrir()
        onSoltaron: (urls) => item.soltaron(urls, false)
        onSobre: (urls, x, y) => item.arrastreSobre(urls, x, y)
        onFuera: item.arrastreFuera()
    }
}
