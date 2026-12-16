/*
 * Borealis OS · Ajustes › Apariencia (os-ajustes § Apariencia; os-parche-color-enfasis § 6; os-fondos-pantalla § 5).
 * FONDOS › "Fondo del escritorio": cuadrícula con los fondos en el orden de la ficha (fondos.js).
 * "Enfocar = ver": con el ratón un instante encima, el escritorio real lo muestra; al salir vuelve el
 * guardado; el clic lo pone y lo guarda (comando borealis-fondo).
 * COLOR › "Color de énfasis": una mezcla (Borealis · Venus · Mars · Earth · Neptune · Moon)
 * que se ve en todo el sistema. La fila muestra un punto con el degradado y el nombre; el clic abre un
 * menú flotante con 5 círculos. Se guarda con la pieza común (Tema) y todo cambia al instante.
 * Fondos, sonidos y efectos llegan con su ficha.
 */
import QtQuick
import QtQuick.Shapes
import Borealis.Texto
import "../iconos.js" as Iconos
import "../fondos.js" as Fondos
import ".."

Item {
    id: ap
    width: parent ? parent.width : 0
    height: principal.height

    // --- Fondos -------------------------------------------------------------------------------
    property string fondo: sistema.leer("borealisrc", "Apariencia", "Fondo", Fondos.predeterminado)
    property string fondoMostrado: fondo
    property string fondoPedido: ""
    function mostrarFondo(carpeta, guardar) {
        if (carpeta === fondoMostrado && !guardar)
            return
        if (carpeta === fondoMostrado) {
            sistema.escribir("borealisrc", "Apariencia", "Fondo", carpeta)
            return
        }
        fondoMostrado = carpeta
        sistema.ejecutar("borealis-fondo", guardar ? [carpeta] : [carpeta, "vista"])
    }
    Timer {
        id: esperaFondo
        interval: 350
        onTriggered: ap.mostrarFondo(ap.fondoPedido !== "" ? ap.fondoPedido : ap.fondo, false)
    }
    Component.onDestruction: {
        if (fondoMostrado !== fondo)
            sistema.ejecutar("borealis-fondo", [fondo, "vista"])
    }

    Column {
        id: principal
        width: parent.width
        Seccion { titulo: "Color"; tinta: Tema.deSeccion(ajustes.melon, Tema.mezcla); separador: false }
        Fila {
            id: filaMezcla
            titulo: "Color de énfasis"
            detalle: "Todo el sistema"
            Accessible.name: "Color de énfasis, " + Tema.mezcla + ", lista"
            onActivar: ajustes.abrirMenu(filaMezcla, Tema.mezclas.map(m => ({ valor: m.nombre, texto: m.nombre, mezcla: m })),
                                         Tema.mezcla, (v) => Tema.mezcla = v)
            // "● Neptune ⌄" en una pastilla
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: contenido.implicitWidth + 26
                height: 36
                radius: 18
                color: Qt.rgba(1, 1, 1, 0.08)
                Row {
                    id: contenido
                    x: 14
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 14
                        height: 14
                        radius: 7
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: Tema.uno }
                            GradientStop { position: 0.55; color: Tema.medio }
                            GradientStop { position: 1; color: Tema.dos }
                        }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Tema.mezcla
                        font.family: "Montserrat"
                        font.pixelSize: 15
                        font.weight: Grosor.contenido
                        color: "white"
                    }
                    Icono {
                        anchors.verticalCenter: parent.verticalCenter
                        camino: Iconos.abajo
                        lado: 16
                        trazo: 2
                        tinta: Qt.rgba(1, 1, 1, 0.7)
                    }
                }
            }
        }

        Seccion { titulo: "Fondos"; tinta: Tema.deSeccion(ajustes.lily, Tema.mezcla) }
        Text {
            x: 20
            width: parent.width - 40
            text: "Fondo del escritorio"
            font.family: "Montserrat"
            font.pixelSize: 15
            font.weight: Grosor.contenido
            color: "white"
            bottomPadding: 12
        }
        // Cuadrícula: 4 por fila (3 si el panel es angosto), miniaturas 16:9 de radio 14
        Grid {
            id: cuadricula
            x: 20
            width: parent.width - 40
            columns: width >= 620 ? 4 : 3
            columnSpacing: 14
            rowSpacing: 14
            bottomPadding: 18
            readonly property real ancho: Math.floor((width - (columns - 1) * columnSpacing) / columns)
            Repeater {
                model: Fondos.lista
                delegate: Item {
                    id: tarjeta
                    required property var modelData
                    required property int index
                    readonly property bool elegido: modelData.carpeta === ap.fondo
                    readonly property bool encima: zona.containsMouse || activeFocus
                    width: cuadricula.ancho
                    height: miniatura.height + 8 + nombre.implicitHeight
                    activeFocusOnTab: true
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.nombre + (elegido ? ", elegido" : "")
                    Accessible.onPressAction: elegir()
                    function elegir() {
                        esperaFondo.stop()
                        ap.fondo = modelData.carpeta
                        ap.mostrarFondo(modelData.carpeta, true)
                    }
                    Keys.onReturnPressed: elegir()
                    Keys.onSpacePressed: elegir()
                    onActiveFocusChanged: {
                        ap.fondoPedido = activeFocus ? modelData.carpeta : ""
                        esperaFondo.restart()
                    }

                    Item {
                        id: miniatura
                        width: parent.width
                        height: Math.round(width * 9 / 16)
                        // La miniatura con esquinas redondas: la imagen rellena la forma (sin máscaras)
                        Image {
                            id: imagen
                            width: miniatura.width
                            height: miniatura.height
                            visible: false
                            source: "file:///usr/share/wallpapers/" + tarjeta.modelData.carpeta + "/contents/screenshot.png"
                            sourceSize.width: 320
                            asynchronous: true
                        }
                        Shape {
                            anchors.fill: parent
                            preferredRendererType: Shape.CurveRenderer
                            ShapePath {
                                strokeColor: "transparent"
                                fillColor: Qt.rgba(1, 1, 1, 0.06)
                                fillItem: imagen.status === Image.Ready ? imagen : null
                                // La imagen llega a su tamaño propio: se escala al del marco (antes se recortaba)
                                fillTransform: PlanarTransform.fromScale(miniatura.width / Math.max(1, imagen.implicitWidth),
                                                                         miniatura.height / Math.max(1, imagen.implicitHeight))
                                PathRectangle {
                                    width: miniatura.width
                                    height: miniatura.height
                                    radius: 14
                                }
                            }
                        }
                        // Elegido: borde de 2 en el color base del énfasis
                        Rectangle {
                            anchors.fill: parent
                            radius: 14
                            color: "transparent"
                            visible: tarjeta.elegido
                            border.width: 2
                            border.color: Tema.base
                        }
                        // Check del elegido, arriba a la derecha
                        Rectangle {
                            visible: tarjeta.elegido
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.margins: 8
                            width: 22
                            height: 22
                            radius: 11
                            color: Tema.base
                            Icono {
                                anchors.centerIn: parent
                                camino: Iconos.check
                                lado: 13
                                trazo: 2.6
                                tinta: "#171519"
                            }
                        }
                        Aro { visible: tarjeta.encima; radio: 14 }
                        MouseArea {
                            id: zona
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onContainsMouseChanged: {
                                ap.fondoPedido = containsMouse ? tarjeta.modelData.carpeta : ""
                                esperaFondo.restart()
                            }
                            onClicked: tarjeta.elegir()
                        }
                    }
                    Text {
                        id: nombre
                        anchors.top: miniatura.bottom
                        anchors.topMargin: 8
                        width: parent.width
                        text: tarjeta.modelData.nombre
                        elide: Text.ElideRight
                        font.family: "Montserrat"
                        font.pixelSize: 13
                        font.weight: Grosor.contenido
                        color: tarjeta.elegido ? Tema.deSeccion(Tema.base, Tema.mezcla) : Qt.rgba(1, 1, 1, 0.78)
                    }
                }
            }
        }
    }
}
