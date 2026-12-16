// Un elemento en la cuadrícula (ficha os-archivos § 2 y § 3; v1.2 § 0.1 Vistas): muy grandes celda 196 /
// icono 128 · grandes 136 / 80 · medianos 112 / 56 · pequeños = fila de 40 en columnas de 230, icono 28.
// Fotos y
// videos con su miniatura real (entra con fundido de 120 ms, en la misma celda: nada cambia de tamaño).
// Ratón encima: borde (aro). Elegido: tinte del énfasis; el elegido con el foco lleva además el borde.
// Clic fuera: nada elegido. Cortado: al 45 %.
// Se arrastra (lo elegido) y, si es carpeta, recibe lo que se suelta encima.
import QtQuick
import Borealis.Texto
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
    required property bool restringido
    property bool administra: false          // la cuenta administra el PC: candado; si no, prohibido
    property bool sinEmblemas: false         // en modo administradora no se muestran los candados
    readonly property string emblema: restringido && !sinEmblemas ? (administra ? "candado" : "prohibido") : ""
    readonly property bool atenuado: cortado || emblema === "prohibido"
    property bool conFoco: false
    property bool renombrando: false
    property bool cortado: false
    property bool arrastrable: true
    property bool soltable: true
    property string uris: ""                 // lo que se lleva al arrastrar (lo pone la ventana)
    property color acento: Tema.base
    property string tamano: "md"             // xl · lg · md · sm
    readonly property bool enFila: tamano === "sm"
    readonly property real ladoIcono: tamano === "xl" ? 128 : tamano === "lg" ? 80 : tamano === "sm" ? 28 : 56
    readonly property real anchoDibujo: tamano === "xl" ? 172 : tamano === "lg" ? 112 : tamano === "sm" ? 28 : 72
    signal presion(int modificadores, int boton, real x, real y)
    signal clic(int modificadores)
    signal abrir()
    signal empiezaArrastre()
    signal llevar(url imagen, real x, real y)
    signal soltaron(var urls, bool copiar)
    signal arrastreSobre(var urls, real x, real y)       // para la píldora "Copiar"/"Mover"
    signal arrastreFuera()

    width: tamano === "xl" ? 196 : tamano === "lg" ? 136 : tamano === "sm" ? 230 : 112
    height: enFila ? 40 : 10 + ladoIcono + 8 + 36 + 12      // medianos: 122, como antes
    z: renombrando ? 10 : 0

    Rectangle {
        anchors.fill: parent
        radius: item.enFila ? 20 : 16
        color: soltar.resaltada ? Qt.tint("#26212b", Qt.rgba(item.acento.r, item.acento.g, item.acento.b, 0.32))
             : item.elegido ? Qt.tint("#26212b", Qt.rgba(item.acento.r, item.acento.g, item.acento.b, 0.22))
             : (zona.containsMouse ? "#26212b" : "transparent")
    }
    // Llegó mientras mirabas: tinte suave que se apaga en 1,2 s (velocidad § 4.8)
    Rectangle {
        anchors.fill: parent
        radius: item.enFila ? 20 : 16
        color: item.acento
        opacity: item.nuevo ? 0.22 : 0
        Behavior on opacity { NumberAnimation { duration: 1200 } }
    }
    // El aro solo va en el elemento con el foco
    Aro {
        visible: !item.renombrando && (zona.containsMouse || (item.conFoco && item.elegido))
        radio: item.enFila ? 20 : 16
        aire: 2
    }

    Item {
        id: dibujo
        x: item.enFila ? 12 : (parent.width - width) / 2
        y: item.enFila ? 6 : 10
        width: item.anchoDibujo
        height: item.ladoIcono
        opacity: item.atenuado ? 0.45 : 1
        Kirigami.Icon {
            anchors.centerIn: parent
            width: item.ladoIcono
            height: item.ladoIcono
            opacity: sistema.iconosOcultos ? 0.35 : 1                 // al cambiar la mezcla: se atenúa y vuelve, suave
            Behavior on opacity { NumberAnimation { duration: sistema.iconosOcultos ? 320 : 480; easing.type: Easing.InOutQuad } }
            source: sistema.recargandoIconos ? "" : item.icono      // se vuelve a pedir al cambiar el tema
            fallback: item.iconoRespaldo
            visible: !foto.visible || foto.status !== Image.Ready
        }
        Image {
            id: foto
            anchors.fill: parent
            visible: item.miniatura && status === Image.Ready
            source: item.miniatura ? "image://miniatura/" + encodeURIComponent(item.ruta) : ""
            sourceSize: Qt.size(item.anchoDibujo * 2, item.ladoIcono * 2)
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
            radius: item.enFila ? 6 : 10
            visible: false
            layer.enabled: true
        }
    }

    Text {
        id: nombreTexto
        visible: !item.renombrando
        x: item.enFila ? dibujo.x + dibujo.width + 10 : 6
        y: item.enFila ? (parent.height - height) / 2 : dibujo.y + dibujo.height + 8
        width: item.enFila ? parent.width - x - 12 : parent.width - 12
        horizontalAlignment: item.enFila ? Text.AlignLeft : Text.AlignHCenter
        text: item.nombre
        wrapMode: item.enFila ? Text.NoWrap : Text.Wrap
        maximumLineCount: item.enFila ? 1 : 2
        elide: Text.ElideRight
        lineHeight: 1.3
        font.family: "Montserrat"
        font.pixelSize: item.tamano === "xl" ? 14 : 13
        font.weight: Grosor.contenido
        color: "white"
        opacity: item.atenuado ? 0.45 : 1
    }
    // Emblema de permisos abajo a la derecha del icono (avisos y permisos § 6)
    Emblema {
        readonly property real desborde: item.tamano === "sm" ? 5 : 4
        tipo: item.emblema
        lado: item.tamano === "xl" ? 30 : item.tamano === "lg" ? 24 : item.tamano === "sm" ? 16 : 20
        x: dibujo.x + (dibujo.width + item.ladoIcono) / 2 + desborde - lado
        y: dibujo.y + item.ladoIcono + desborde - lado
        z: 2
    }

    MouseArea {
        id: zona
        anchors.fill: parent
        enabled: !item.renombrando
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        drag.target: item.arrastrable ? fantasma : null
        drag.threshold: 8
        onPressed: (m) => {
            item.presion(m.modifiers, m.button, m.x, m.y)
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
            const ax = dibujo.width / 2, ay = dibujo.height / 2
            if (!dibujo.grabToImage(r => { if (item) item.llevar(r.url, ax, ay) }))
                item.llevar("", ax, ay)
            fantasma.x = 0
            fantasma.y = 0
        }
    }
    // Lo que se arrastra (la ventana del sistema dibuja el arrastre)
    Item {
        id: fantasma
        width: 1
        height: 1
    }
    SoltarAqui {
        id: soltar
        anchors.fill: parent
        enabled: item.carpeta && item.soltable
        ruta: item.ruta
        onAbrir: item.abrir()
        onSoltaron: (urls) => item.soltaron(urls, false)
        onSobre: (urls, x, y) => item.arrastreSobre(urls, x, y)
        onFuera: item.arrastreFuera()
    }

}
