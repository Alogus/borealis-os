/*
 * Borealis OS · cabecera Borealis de nuestras apps (os-cabecera-borealis v1.1): alto 48 (Compacto 40),
 * el mismo de la barra de título del sistema. Una sola pieza para todas: así cada app acomoda
 * su contenido con libertad y el sistema se ve consistente. Va con el marco SIN barra de título
 * (sistema/marco/marco.cpp › sinBarra): el marco pone radio, borde, sombra y bordes para estirar.
 *
 * Trae lo que toda ventana necesita:
 *  - la píldora de controles (igual a la del marco) a 10 del borde derecho, con su etiqueta emergente;
 *  - arrastrar el espacio libre mueve la ventana; doble clic maximiza o restaura.
 * Cada app pone lo suyo en tres zonas:
 *  - izquierda: desde 14; termina 10 antes de la zona central (o de la derecha si no hay centro);
 *  - centro: centrado en la VENTANA (ancho lo decide la app con anchoCentro);
 *  - derecha: pegada a la píldora, a 10.
 * Uso:
 *   import "../comun"
 *   Cabecera { ventana: ventana; anchoCentro: …; izquierda: [ … ]; centro: [ … ]; derecha: [ … ] }
 */
import QtQuick

import Borealis.Texto
Item {
    id: cabecera
    required property var ventana
    property real anchoCentro: 0
    property alias izquierda: zonaIzquierda.data
    property alias centro: zonaCentro.data
    property alias derecha: filaDerecha.data
    // Lo que queda libre para la zona izquierda (la app lo usa para cortar la ruta con "…")
    readonly property real anchoIzquierda: zonaIzquierda.width

    // Ajustes › Ventanas › Compacto: lo lee la píldora (igual que el marco del sistema)
    readonly property bool compacto: controles.compacto
    width: parent ? parent.width : 0
    height: controles.altoBarra

    // Espacio libre: mover y maximizar. Va debajo de las zonas: lo que está encima (botones, la
    // búsqueda) recibe sus clics y escribir o elegir texto no mueve la ventana.
    Item {
        anchors.fill: parent
        DragHandler {
            target: null
            onActiveChanged: if (active) cabecera.ventana.startSystemMove()
        }
        TapHandler {
            onDoubleTapped: cabecera.ventana.visibility === Window.Maximized ? cabecera.ventana.showNormal() : cabecera.ventana.showMaximized()
        }
    }

    Item {
        id: zonaIzquierda
        x: 14
        width: Math.max(0, (zonaCentro.width > 0 ? zonaCentro.x : filaDerecha.x) - 10 - x)
        height: parent.height
    }
    Item {
        id: zonaCentro
        width: cabecera.anchoCentro
        height: parent.height
        x: (cabecera.width - width) / 2
    }
    Row {
        id: filaDerecha
        anchors.right: controles.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10
    }
    ControlesVentana {
        id: controles
        ventana: cabecera.ventana
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        onEtiquetaEn: (texto, cx, abajo) => {
            textoEtiqueta.text = texto
            const p = controles.mapToItem(cabecera, cx, abajo)
            etiqueta.x = Math.min(cabecera.width - etiqueta.width - 8, p.x - etiqueta.width / 2)
            etiqueta.y = p.y + 8
            etiqueta.visible = true
        }
        onSinEtiquetaYa: etiqueta.visible = false
    }
    // Etiqueta emergente, como la del marco: píldora #2A2430, borde Lily 65 %, Montserrat 13/600
    Rectangle {
        id: etiqueta
        visible: false
        z: 100
        width: Math.ceil(textoEtiqueta.implicitWidth) + 32
        height: Math.ceil(textoEtiqueta.implicitHeight) + 18
        radius: height / 2
        color: "#2a2430"
        border.color: Qt.rgba(183 / 255, 156 / 255, 254 / 255, 0.65)
        Text {
            id: textoEtiqueta
            anchors.centerIn: parent
            font.family: "Montserrat"
            font.pixelSize: 13
            font.weight: Grosor.boton
            color: "white"
        }
    }
}
