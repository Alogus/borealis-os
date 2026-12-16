/*
 * Borealis OS · Ajustes › Apariencia (os-ajustes § 7.1 y § 8; os-parche-color-enfasis § 6; os-fondos-pantalla § 5).
 * FONDOS › "Fondo del escritorio": fila con el nombre del elegido; abre un subpanel con miniaturas
 *   (§ 7.1): tarjetas de 200, la elegida con fondo #3C3448 y un check con el degradado de la mezcla.
 *   "Enfocar = ver": ratón encima o foco de teclado pone ese fondo en el escritorio real (sin guardar);
 *   al salir vuelve el elegido. Clic, "Enter" o "Espacio" lo elige y lo guarda (comando borealis-fondo).
 *   Flechas en las 4 direcciones dentro de la cuadrícula. Hoy van los fondos de fondos.js; el contenido
 *   del subpanel se rediseña, la interacción se queda.
 * COLOR › "Color de énfasis": una mezcla (Borealis · Venus · Mars · Earth · Neptune · Moon) que se ve en
 *   todo el sistema; el clic abre un menú flotante con los círculos. Se guarda con la pieza común (Tema).
 * Fondo de bloqueo, protector, sonidos y efectos llegan con su ficha.
 */
import QtQuick
import QtQuick.Effects
import Borealis.Texto
import "../iconos.js" as Iconos
import "../fondos.js" as Fondos
import ".."

Item {
    id: ap
    width: parent ? parent.width : 0
    height: ajustes.sub === "fondos" ? subFondos.height : principal.height

    // --- Fondos -------------------------------------------------------------------------------
    property string fondo: sistema.leer("borealisrc", "Apariencia", "Fondo", Fondos.predeterminado)
    property string fondoMostrado: fondo
    property string fondoPedido: ""
    readonly property string nombreFondo: {
        const f = Fondos.lista.find(x => x.carpeta === fondo)
        return f ? f.nombre : fondo
    }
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
    function pedirFondo(carpeta) {
        fondoPedido = carpeta
        esperaFondo.restart()
    }
    // Un respiro antes de mostrarlo: pasar el ratón de largo no cambia el escritorio
    Timer {
        id: esperaFondo
        interval: 250
        onTriggered: ap.mostrarFondo(ap.fondoPedido !== "" ? ap.fondoPedido : ap.fondo, false)
    }
    // Al salir del subpanel (o cerrar Ajustes) en plena vista previa, vuelve el elegido
    Connections {
        target: ajustes
        function onSubChanged() {
            if (ajustes.sub !== "fondos") {
                ap.fondoPedido = ""
                esperaFondo.stop()
                ap.mostrarFondo(ap.fondo, false)
            }
        }
    }
    Component.onDestruction: {
        if (fondoMostrado !== fondo)
            sistema.ejecutar("borealis-fondo", [fondo, "vista"])
    }

    Column {
        id: principal
        visible: ajustes.sub === ""
        width: parent.width

        Seccion { titulo: "Fondos"; tinta: Tema.deSeccion(ajustes.lily, Tema.mezcla); separador: false }
        Fila {
            id: filaFondo
            titulo: "Fondo del escritorio"
            valor: ap.nombreFondo
            conFlecha: true
            Accessible.name: "Fondo del escritorio, " + ap.nombreFondo
            onActivar: {
                ajustes.abrirSub("fondos", "Fondo del escritorio", filaFondo)
                // El foco va a la miniatura elegida
                Qt.callLater(() => {
                    const t = cuadricula.tarjeta(Fondos.lista.findIndex(x => x.carpeta === ap.fondo))
                    if (t) ajustes.enfocarFila(t)
                })
            }
        }

        Seccion { titulo: "Color"; tinta: Tema.deSeccion(ajustes.melon, Tema.mezcla) }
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
    }

    // Subpanel: Fondo del escritorio (§ 7.1)
    Column {
        id: subFondos
        visible: ajustes.sub === "fondos"
        width: parent.width
        Text {
            x: 20
            width: parent.width - 40
            topPadding: 4
            bottomPadding: 16
            wrapMode: Text.Wrap
            text: "Pasa el ratón para verlo detrás de Ajustes · clic para elegirlo"
            font.family: "Montserrat"
            font.pixelSize: 15
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.74)
        }
        Flow {
            id: cuadricula
            x: 20
            width: parent.width - 40
            spacing: 16
            bottomPadding: 20
            // 4 por fila que llenan el ancho (pedido de Andrés: sin espacio sobrante a la derecha); si el
            // panel es angosto y no caben de al menos 160, 3 (o menos)
            readonly property int porFila: Math.max(1, Math.min(4, Math.floor((width + spacing) / (160 + spacing))))
            readonly property real anchoTarjeta: Math.floor((width - (porFila - 1) * spacing) / porFila)
            function tarjeta(i) {
                return i >= 0 && i < repetidor.count ? repetidor.itemAt(i) : null
            }
            Repeater {
                id: repetidor
                model: Fondos.lista
                delegate: Item {
                    id: tarjeta
                    required property var modelData
                    required property int index
                    // Para el teclado de Ajustes: es una "fila" del panel
                    readonly property bool esFila: true
                    readonly property bool fija: false
                    readonly property bool elegida: modelData.carpeta === ap.fondo
                    readonly property bool enfocada: ajustes.porTeclado && ajustes.filaActual === tarjeta && ajustes.region === "panel"
                    readonly property bool encima: zona.containsMouse || enfocada
                    signal activar()
                    onActivar: {
                        esperaFondo.stop()
                        ap.fondo = modelData.carpeta
                        ap.mostrarFondo(modelData.carpeta, true)
                    }
                    function ir(i) {
                        const t = cuadricula.tarjeta(i)
                        if (t) ajustes.enfocarFila(t)
                        return !!t
                    }
                    function izquierda() { if (index > 0) ir(index - 1); return true }
                    function derecha() { ir(index + 1); return true }
                    function arriba() { ir(index - cuadricula.porFila); return true }
                    function abajo() { ir(index + cuadricula.porFila); return true }
                    // Enfocar con el teclado también lo muestra en el escritorio
                    onEnfocadaChanged: if (enfocada) ap.pedirFondo(modelData.carpeta)
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.nombre + (elegida ? ", elegido" : "")
                    Accessible.onPressAction: activar()

                    width: cuadricula.anchoTarjeta
                    height: 10 + miniatura.height + 8 + nombre.implicitHeight + 10

                    Rectangle {
                        anchors.fill: parent
                        radius: 18
                        color: tarjeta.elegida ? "#3c3448" : Qt.rgba(1, 1, 1, 0.06)
                        Behavior on color { ColorAnimation { duration: 180 } }
                        Aro { visible: tarjeta.encima; radio: 18 }
                    }
                    Item {
                        id: miniatura
                        x: 10
                        y: 10
                        width: tarjeta.width - 20
                        height: Math.round(width * 9 / 16)
                        Rectangle {
                            anchors.fill: parent
                            radius: 12
                            color: Qt.rgba(1, 1, 1, 0.06)
                        }
                        Image {
                            anchors.fill: parent
                            source: "file:///usr/share/wallpapers/" + tarjeta.modelData.carpeta + "/contents/screenshot.png"
                            sourceSize: Qt.size(480, 270)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            layer.enabled: status === Image.Ready
                            layer.effect: MultiEffect { maskEnabled: true; maskSource: mascara }
                        }
                        Rectangle { id: mascara; anchors.fill: parent; radius: 12; visible: false; layer.enabled: true }
                        // Check de la elegida: círculo de 26 con el degradado de la mezcla, check en Night
                        Rectangle {
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.margins: 7
                            width: 26
                            height: 26
                            radius: 13
                            scale: tarjeta.elegida ? 1 : 0.6
                            opacity: tarjeta.elegida ? 1 : 0
                            Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
                            Behavior on opacity { NumberAnimation { duration: 160 } }
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: Tema.uno }
                                GradientStop { position: 0.55; color: Tema.medio }
                                GradientStop { position: 1; color: Tema.dos }
                            }
                            Icono {
                                anchors.centerIn: parent
                                camino: Iconos.check
                                lado: 14
                                trazo: 2.6
                                tinta: "#171519"
                            }
                        }
                    }
                    Text {
                        id: nombre
                        x: 10
                        anchors.top: miniatura.bottom
                        anchors.topMargin: 8
                        width: tarjeta.width - 20
                        text: tarjeta.modelData.nombre
                        elide: Text.ElideRight
                        font.family: "Montserrat"
                        font.pixelSize: 14
                        font.weight: Grosor.boton
                        color: "white"
                    }
                    MouseArea {
                        id: zona
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onContainsMouseChanged: ap.pedirFondo(containsMouse ? tarjeta.modelData.carpeta : "")
                        onClicked: {
                            ajustes.enfocarFila(tarjeta)
                            tarjeta.activar()
                        }
                    }
                }
            }
        }
    }
}
