/*
 * Borealis OS · Miniatura de un grupo de dos ventanas en la Barra (ficha os-ventanas § 5; prototipo).
 * Las dos ventanas lado a lado (como están en la pantalla), "<app> + <app>" y la etiqueta "Grupo".
 * Clic: vuelven las dos juntas, cada una en su lado.
 */
import QtQuick
import Borealis.Texto
import org.kde.kirigami as Kirigami
import org.kde.pipewire as PipeWire
import org.kde.taskmanager as TaskManager

Item {
    id: grupo

    property var izquierda          // {uuid, titulo, app, icono}
    property var derecha
    property bool conImagen: true
    signal elegido()

    width: 200
    height: 8 + 112 + 8 + textoTitulo.implicitHeight + 8

    Accessible.role: Accessible.Button
    Accessible.name: textoTitulo.text + ", grupo"
    Accessible.onPressAction: elegido()

    HoverHandler { id: encima }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: encima.hovered ? "#26212b" : "transparent"
    }

    // Una mitad: la imagen en vivo de la ventana, o su icono si Plasma no la entrega
    component Mitad: Rectangle {
        id: mitad
        property var ventana
        property bool conImagen: true
        radius: 8
        color: "#171519"
        clip: true
        Loader {
            id: enVivo
            anchors.fill: parent
            active: mitad.conImagen && !!mitad.ventana && mitad.ventana.uuid !== ""
            readonly property bool lista: status === Loader.Ready && item.lista
            sourceComponent: Item {
                readonly property bool lista: imagen.ready
                TaskManager.ScreencastingRequest {
                    id: pedido
                    uuid: mitad.ventana ? mitad.ventana.uuid : ""
                }
                PipeWire.PipeWireSourceItem {
                    id: imagen
                    anchors.fill: parent
                    nodeId: pedido.nodeId
                    visible: ready
                }
                Timer {
                    interval: 1200
                    running: pedido.nodeId > 0 && !imagen.ready && imagen.allowDmaBuf
                    onTriggered: {
                        const nodo = pedido.nodeId
                        imagen.nodeId = 0
                        imagen.allowDmaBuf = false
                        imagen.nodeId = nodo
                    }
                }
            }
        }
        Kirigami.Icon {
            visible: !enVivo.lista
            anchors.centerIn: parent
            width: 36
            height: 36
            source: mitad.ventana ? mitad.ventana.icono : ""
        }
    }

    Row {
        x: 8
        y: 8
        spacing: 4
        Mitad { width: 90; height: 112; ventana: grupo.izquierda; conImagen: grupo.conImagen }
        Mitad { width: 90; height: 112; ventana: grupo.derecha; conImagen: grupo.conImagen }
    }

    Text {
        id: textoTitulo
        x: 8
        y: 8 + 112 + 8
        width: 184 - etiqueta.width - 8
        text: (grupo.izquierda ? grupo.izquierda.app : "") + " + " + (grupo.derecha ? grupo.derecha.app : "")
        elide: Text.ElideRight
        maximumLineCount: 1
        font.family: "Montserrat"
        font.pixelSize: 13
        font.weight: Grosor.contenido
        color: "white"
    }
    Text {
        id: etiqueta
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: textoTitulo.verticalCenter
        text: "Grupo"
        font.family: "Montserrat"
        font.pixelSize: 11
        font.weight: Grosor.contenido
        color: Qt.rgba(1, 1, 1, 0.6)
    }

    MouseArea {
        anchors.fill: parent
        onClicked: grupo.elegido()
    }
}
