/*
 * Borealis OS · Miniatura de una ventana en la Barra (ficha os-barra v2 § 5 y § 6).
 * 200 de ancho, imagen en vivo de la ventana, título debajo, "×" al pasar el ratón.
 * La ventana que está al frente lleva un borde Lily.
 */
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.pipewire as PipeWire
import org.kde.taskmanager as TaskManager

Item {
    id: mini

    property string uuid            // identificador de la ventana para pedir su imagen
    property string titulo
    property var icono
    property bool alFrente: false
    property bool conImagen: true
    signal elegida()
    signal cerrar()

    width: 200
    height: 8 + 112 + 8 + textoTitulo.implicitHeight + 8

    Accessible.role: Accessible.Button
    Accessible.name: titulo
    Accessible.onPressAction: elegida()

    HoverHandler { id: encima }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: encima.hovered ? "#26212b" : "transparent"
    }

    // La imagen de la ventana
    Rectangle {
        id: marco
        x: 8
        y: 8
        width: 184
        height: 112
        radius: 10
        color: "#171519"
        clip: true

        // La imagen en vivo se pide solo si hace falta (conImagen) y hay identificador
        Loader {
            id: enVivo
            anchors.fill: parent
            active: mini.conImagen && mini.uuid !== ""
            readonly property bool lista: status === Loader.Ready && item.lista
            sourceComponent: Item {
                readonly property bool lista: imagen.ready
                TaskManager.ScreencastingRequest {
                    id: pedido
                    uuid: mini.uuid
                    onNodeIdChanged: console.warn("BarraBorealis miniaturas: imagen de " + mini.uuid + " nodo=" + nodeId)
                }
                PipeWire.PipeWireSourceItem {
                    id: imagen
                    anchors.fill: parent
                    nodeId: pedido.nodeId
                    visible: ready
                    onReadyChanged: console.warn("BarraBorealis miniaturas: imagen lista=" + ready + " dmabuf=" + usingDmaBuf)
                    onStateChanged: console.warn("BarraBorealis miniaturas: estado=" + state + " error=" + error())
                }
                // Sin tarjeta gráfica (máquina virtual) el camino rápido no entrega nada:
                // si a los 1,2 s no hay imagen, se pide por memoria compartida.
                Timer {
                    interval: 1200
                    running: pedido.nodeId > 0 && !imagen.ready && imagen.allowDmaBuf
                    onTriggered: {
                        console.warn("BarraBorealis miniaturas: sin imagen a los 1,2 s (estado=" + imagen.state
                                     + " error=" + imagen.error() + "); se pide sin dmabuf")
                        const nodo = pedido.nodeId
                        imagen.nodeId = 0
                        imagen.allowDmaBuf = false
                        imagen.nodeId = nodo
                    }
                }
            }
        }
        // Si Plasma no entrega la imagen (ventana minimizada o app que no la da): icono en grande
        Kirigami.Icon {
            visible: !enVivo.lista
            anchors.centerIn: parent
            width: 48
            height: 48
            source: mini.icono
        }
    }
    // Ventana al frente: borde Lily de 2 px
    Rectangle {
        visible: mini.alFrente
        anchors.fill: marco
        anchors.margins: -2
        radius: 12
        color: "transparent"
        border.width: 2
        border.color: "#b79cfe"
    }

    Text {
        id: textoTitulo
        x: 8
        y: 8 + 112 + 8
        width: 184
        text: mini.titulo
        elide: Text.ElideRight
        maximumLineCount: 1
        font.family: "Montserrat"
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: "white"
    }

    MouseArea {
        anchors.fill: parent
        onClicked: mini.elegida()
    }

    // "×": cierra esa ventana
    Rectangle {
        visible: encima.hovered
        x: mini.width - 12 - 24
        y: 12
        width: 24
        height: 24
        radius: 12
        color: zonaCerrar.containsMouse ? "#171519" : Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.75)
        Accessible.role: Accessible.Button
        Accessible.name: "Cerrar ventana"
        Shape {
            anchors.centerIn: parent
            width: 10
            height: 10
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "white"
                strokeWidth: 1.6
                capStyle: ShapePath.RoundCap
                fillColor: "transparent"
                PathSvg { path: "M1 1 L9 9 M9 1 L1 9" }
            }
        }
        MouseArea {
            id: zonaCerrar
            anchors.fill: parent
            hoverEnabled: true
            onClicked: mini.cerrar()
        }
    }
}
