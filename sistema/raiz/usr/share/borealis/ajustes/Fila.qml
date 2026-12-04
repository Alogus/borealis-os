/*
 * Fila del panel (ficha § 4): alto 48, píldora radio 24, relleno 0 20. Ratón encima o foco:
 * fondo #26212B + aro del sistema (igual con ratón y teclado). Nombre 16/600, detalle 13/500
 * (blanco 60 %), valor 15/500 (74 %), flecha si abre algo. A la derecha, el control de la fila.
 * El teclado lo maneja Ajustes: izquierda()/derecha() devuelven true si la fila usó la tecla.
 */
import QtQuick
import Borealis.Texto
import "iconos.js" as Iconos

Item {
    id: fila
    readonly property bool esFila: true
    property string titulo: ""
    property string detalle: ""
    property color tintaDetalle: Qt.rgba(1, 1, 1, 0.6)
    property string valor: ""
    property color tintaValor: Qt.rgba(1, 1, 1, 0.74)
    property bool conFlecha: false
    property bool fija: false                 // fila de solo lectura (sin ratón encima ni foco)
    property bool sinFondoConRaton: false     // deslizadores: con ratón, sin fondo ni aro
    property color fondo: "transparent"
    property real margen: 0                   // sangría a los lados (tarjeta de la red conectada)
    property color tintaTitulo: "white"
    property int tamanoTitulo: 16
    property bool tituloFuerte: false
    default property alias control: lado.data
    signal activar()
    function izquierda() { return false }
    function derecha() { return false }

    readonly property bool destello: ajustes.filaDestello === fila
    onDestelloChanged: if (destello) apagarBrillo.restart()
    // El aro: solo el foco del teclado o el ratón encima (al hacer clic con el ratón no queda)
    readonly property bool enfocada: !fija && ajustes.porTeclado && ajustes.filaActual === fila && ajustes.region === "panel"
    readonly property bool encendida: enfocada || (!fija && !sinFondoConRaton && raton.containsMouse)

    width: parent ? parent.width : 0
    height: Math.max(48, textos.implicitHeight + 20) + 6

    Rectangle {
        id: pildora
        x: fila.margen
        y: 3
        width: parent.width - 2 * fila.margen
        height: parent.height - 6
        radius: 24
        color: fila.encendida ? "#26212b" : fila.fondo
        Aro { visible: fila.encendida; radio: 24 }
        // Al llegar desde la búsqueda: un brillo del aro que se apaga en 1,2 s
        Aro {
            id: brillo
            radio: 24
            opacity: 0
            NumberAnimation on opacity { id: apagarBrillo; running: false; from: 1; to: 0; duration: 1200; easing.type: Easing.InQuad }
        }
    }
    MouseArea {
        id: raton
        anchors.fill: pildora
        hoverEnabled: true
        enabled: !fila.fija
        cursorShape: fila.fija ? Qt.ArrowCursor : Qt.PointingHandCursor
        onClicked: {
            ajustes.enfocarFila(fila)
            fila.activar()
        }
    }
    Column {
        id: textos
        x: pildora.x + 20
        anchors.verticalCenter: pildora.verticalCenter
        width: lado.x - x - 14
        spacing: 2
        Text {
            width: parent.width
            text: fila.titulo
            elide: Text.ElideRight
            font.family: "Montserrat"
            font.pixelSize: fila.tamanoTitulo
            font.weight: fila.tituloFuerte ? Grosor.titulo : Grosor.contenido
            color: fila.tintaTitulo
        }
        Text {
            visible: fila.detalle !== ""
            width: parent.width
            text: fila.detalle
            elide: Text.ElideRight
            font.family: "Montserrat"
            font.pixelSize: 13
            font.weight: Grosor.contenido
            color: fila.tintaDetalle
        }
    }
    Row {
        id: lado
        anchors.right: pildora.right
        anchors.rightMargin: 20
        anchors.verticalCenter: pildora.verticalCenter
        spacing: 14
        Text {
            visible: fila.valor !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: fila.valor
            font.family: "Montserrat"
            font.pixelSize: 15
            font.weight: Grosor.contenido
            color: fila.tintaValor
        }
        Icono {
            visible: fila.conFlecha
            anchors.verticalCenter: parent.verticalCenter
            camino: Iconos.flecha
            lado: 18
            trazo: 2
            tinta: Qt.rgba(1, 1, 1, 0.55)
        }
    }
}
