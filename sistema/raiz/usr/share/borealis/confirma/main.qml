/*
 * Borealis OS · "Confirma que eres tú" (os-avisos-y-permisos § 5)
 * La misma ventana para todo el sistema cuando algo pide tu contraseña. Va centrada en la pantalla con
 * todo atenuado (Night al 62 %): polkit no dice qué ventana la pidió (anotado para diseño).
 * - Cabecera: icono de la app (44, radio 14) con el candado en el color base, "Confirma que eres tú" 19/700
 * - Qué y quién en palabras, con el nombre en negrita; persona (avatar 30, lista si hay varias)
 * - Campo de 44 ya enfocado, Mostrar/Ocultar; error: se sacude y "Esa no es. Inténtalo otra vez." en Melon
 * - "Detalles ▾" plegado; Cancelar · Confirmar (degradado). Enter confirma, Esc cancela.
 */
import QtQuick
import QtQuick.Window
import Borealis.Texto
import org.kde.kirigami as Kirigami
import "../comun"

Window {
    id: raiz
    visible: raiz.mostrar
    visibility: raiz.mostrar ? Window.FullScreen : Window.Hidden
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    color: "transparent"
    title: "Confirma que eres tú"

    readonly property string candado: "M7.5 10.5h9a2.5 2.5 0 0 1 2.5 2.5v5a2.5 2.5 0 0 1-2.5 2.5h-9A2.5 2.5 0 0 1 5 18v-5a2.5 2.5 0 0 1 2.5-2.5zM8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5"
    readonly property string flechaAbajo: "M6 9.5l6 6 6-6"
    readonly property string ojo: "M2 12s3.6-6.5 10-6.5S22 12 22 12s-3.6 6.5-10 6.5S2 12 2 12zM9.2 12a2.8 2.8 0 1 0 5.6 0a2.8 2.8 0 1 0-5.6 0"
    property bool verClave: false
    property bool verDetalles: false
    property bool verPersonas: false
    property string mensaje: ""
    readonly property var persona: confirma.personas[confirma.persona] || ({ nombre: "", usuario: "", foto: "" })

    // Cada vez que se abre de verdad: limpio, enfocado y con la entrada. (El aviso de cambio llega con
    // cualquier dato, también con el error: por eso se compara con el estado anterior.) Si se cierra y
    // se vuelve a abrir enseguida (polkit termina el pedido tras un fallo y la app pide otra vez), la
    // ventana no desaparece y el error se mantiene.
    property bool mostrar: false
    property bool estabaAbierta: false
    Timer {
        id: ocultar
        interval: 400
        onTriggered: raiz.mostrar = false
    }
    Connections {
        target: confirma
        function onCambio() {
            if (confirma.abierta === raiz.estabaAbierta)
                return
            raiz.estabaAbierta = confirma.abierta
            if (!confirma.abierta) {
                ocultar.restart()
                return
            }
            const seguia = raiz.mostrar && ocultar.running
            ocultar.stop()
            campo.text = ""
            if (!seguia) {
                raiz.verClave = false
                raiz.verDetalles = false
                raiz.verPersonas = false
                raiz.mensaje = confirma.error !== "" ? "Esa no es. Inténtalo otra vez." : ""
                raiz.mostrar = true
                entrada.restart()
            }
            campo.forceActiveFocus()
        }
        function onFallado() {
            raiz.mensaje = "Esa no es. Inténtalo otra vez."
            campo.text = ""
            sacudida.restart()
            campo.forceActiveFocus()
        }
    }

    function confirmar() {
        if (campo.text !== "" && !confirma.trabajando && confirma.espera <= 0)
            confirma.confirmar(campo.text)
    }

    // Todo atenuado: Night al 62 %. Clic fuera no cierra (es una pregunta de seguridad)
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.62)
        MouseArea { anchors.fill: parent }
    }

    // Sombra suave (capas muy tenues; la de la ficha se veía demasiado marcada en la prueba)
    Repeater {
        model: 6
        Rectangle {
            required property int index
            x: tarjeta.x - index * 6 + tarjeta.width * (1 - tarjeta.scale) / 2
            y: tarjeta.y + 24 - index * 6 + tarjeta.height * (1 - tarjeta.scale) / 2
            width: tarjeta.width * tarjeta.scale + index * 12
            height: tarjeta.height * tarjeta.scale + index * 12
            radius: 24 + index * 6
            color: Qt.rgba(0, 0, 0, 0.045)
            opacity: tarjeta.opacity
        }
    }

    Rectangle {
        id: tarjeta
        width: 420
        height: columna.implicitHeight + 56
        anchors.centerIn: parent
        anchors.verticalCenterOffset: desplazamiento
        property real desplazamiento: 0
        radius: 24
        color: "#221f26"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.08)
        Accessible.role: Accessible.Dialog
        Accessible.name: "Confirma que eres tú"

        // Entrada: escala .96 → 1 y 8 px de subida en 320 ms
        ParallelAnimation {
            id: entrada
            NumberAnimation { target: tarjeta; property: "scale"; from: 0.96; to: 1; duration: 320; easing.type: Easing.OutCubic }
            NumberAnimation { target: tarjeta; property: "desplazamiento"; from: 8; to: 0; duration: 320; easing.type: Easing.OutCubic }
            NumberAnimation { target: tarjeta; property: "opacity"; from: 0; to: 1; duration: 320; easing.type: Easing.OutCubic }
        }

        Keys.onEscapePressed: confirma.cancelar()

        Column {
            id: columna
            x: 28
            y: 28
            width: parent.width - 56
            spacing: 18

            // Cabecera: icono de la app con el candado · título
            Row {
                spacing: 14
                Item {
                    width: 44
                    height: 44
                    Rectangle {
                        anchors.fill: parent
                        radius: 14
                        color: Qt.rgba(1, 1, 1, 0.08)
                        clip: true
                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: 36
                            height: 36
                            source: confirma.icono || "borealis-ajustes"
                            fallback: "dialog-password"
                        }
                    }
                    Rectangle {
                        x: parent.width - 22 + 6
                        y: parent.height - 22 + 6
                        width: 22
                        height: 22
                        radius: 11
                        color: Tema.base
                        border.width: 3
                        border.color: "#221f26"
                        Icono {
                            anchors.centerIn: parent
                            lado: 17
                            trazo: 2
                            tinta: "#171519"
                            camino: raiz.candado
                        }
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Confirma que eres tú"
                    font.family: "Montserrat"
                    font.pixelSize: 19
                    font.weight: Grosor.titulo
                    color: "white"
                }
            }

            // Qué y quién, en palabras; el nombre en negrita
            Text {
                width: parent.width
                wrapMode: Text.Wrap
                textFormat: Text.StyledText
                text: {
                    const esc = s => String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
                    const f = esc(confirma.frase)
                    return f.indexOf("%1") !== -1 ? f.replace("%1", "<b>" + esc(confirma.nombre) + "</b>") : f
                }
                font.family: "Montserrat"
                font.pixelSize: 14
                font.weight: Grosor.contenido
                lineHeight: 1.35
                color: Qt.rgba(1, 1, 1, 0.78)
            }

            // Persona y campo en una sola línea: tu foto (30) y el campo (alto 44, ya enfocado, borde del
            // énfasis al 70 % con el foco, Mostrar / Ocultar). Si hay varias cuentas que pueden confirmar,
            // la foto abre la lista.
            Row {
                width: parent.width
                spacing: 12
                Item {
                    width: 30
                    height: 44
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 30
                        height: 30
                        radius: 15
                        clip: true
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: Tema.uno }
                            GradientStop { position: 1; color: Tema.medio }
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: foto.status !== Image.Ready
                            text: raiz.persona.nombre.charAt(0).toUpperCase()
                            font.family: "Montserrat"
                            font.pixelSize: 14
                            font.weight: Grosor.titulo
                            color: "#171519"
                        }
                        Image {
                            id: foto
                            anchors.fill: parent
                            source: raiz.persona.foto || ""
                            fillMode: Image.PreserveAspectCrop
                            visible: status === Image.Ready
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: confirma.personas.length > 1
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: raiz.verPersonas = !raiz.verPersonas
                    }
                }
                Item {
                    id: caja
                    width: parent.width - 42
                    height: 44
                    transform: Translate { id: corrimiento }
                    SequentialAnimation {
                        id: sacudida
                        NumberAnimation { target: corrimiento; property: "x"; to: -12; duration: 45 }
                        NumberAnimation { target: corrimiento; property: "x"; to: 12; duration: 90 }
                        NumberAnimation { target: corrimiento; property: "x"; to: -8; duration: 75 }
                        NumberAnimation { target: corrimiento; property: "x"; to: 6; duration: 60 }
                        NumberAnimation { target: corrimiento; property: "x"; to: -3; duration: 45 }
                        NumberAnimation { target: corrimiento; property: "x"; to: 0; duration: 45 }
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: 14
                        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.7)
                        border.width: campo.activeFocus ? 2 : 1
                        border.color: raiz.mensaje !== "" ? Qt.rgba(254 / 255, 149 / 255, 101 / 255, 0.7)
                                    : campo.activeFocus ? Qt.rgba(Tema.base.r, Tema.base.g, Tema.base.b, 0.7) : Qt.rgba(1, 1, 1, 0.14)
                        opacity: confirma.espera > 0 ? 0.5 : 1
                    }
                    TextInput {
                        id: campo
                        x: 16
                        width: parent.width - x - mostrar.width - 24
                        anchors.verticalCenter: parent.verticalCenter
                        enabled: confirma.espera <= 0 && !confirma.trabajando
                        echoMode: raiz.verClave ? TextInput.Normal : TextInput.Password
                        passwordCharacter: "•"
                        font.family: "Montserrat"
                        font.pixelSize: 15
                        font.weight: Grosor.boton
                        color: "white"
                        clip: true
                        focus: true
                        Accessible.name: "Contraseña de " + raiz.persona.nombre
                        onAccepted: raiz.confirmar()
                        onTextChanged: if (text !== "" && confirma.espera <= 0) raiz.mensaje = ""
                        Keys.onEscapePressed: confirma.cancelar()
                    }
                    Text {
                        visible: campo.text === ""
                        x: campo.x
                        width: campo.width
                        elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                        text: raiz.persona.nombre !== "" ? "Contraseña de " + raiz.persona.nombre : "Contraseña"
                        font.family: "Montserrat"
                        font.pixelSize: 15
                        font.weight: Grosor.contenido
                        color: Qt.rgba(1, 1, 1, 0.45)
                    }
                    Text {
                        id: mostrar
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: raiz.verClave ? "Ocultar" : "Mostrar"
                        font.family: "Montserrat"
                        font.pixelSize: 13
                        font.weight: Grosor.boton
                        color: zonaMostrar.containsMouse ? "white" : Qt.rgba(1, 1, 1, 0.7)
                        MouseArea {
                            id: zonaMostrar
                            anchors.fill: parent
                            anchors.margins: -6
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { raiz.verClave = !raiz.verClave; campo.forceActiveFocus() }
                        }
                    }
                }
            }
            // La lista de cuentas que pueden confirmar
            Column {
                visible: raiz.verPersonas
                width: parent.width
                spacing: 2
                Repeater {
                    model: confirma.personas
                    Rectangle {
                        required property var modelData
                        required property int index
                        width: parent.width
                        height: 36
                        radius: 12
                        color: zonaP.containsMouse || index === confirma.persona ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
                        Text {
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.nombre
                            font.family: "Montserrat"
                            font.pixelSize: 14
                            font.weight: index === confirma.persona ? Grosor.boton : Grosor.contenido
                            color: "white"
                        }
                        MouseArea {
                            id: zonaP
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { confirma.persona = index; raiz.verPersonas = false; campo.forceActiveFocus() }
                        }
                    }
                }
            }
            // Error: igual que el inicio de sesión, en Melon (con la espera, si la hay)
            Text {
                visible: raiz.mensaje !== ""
                width: parent.width
                wrapMode: Text.Wrap
                text: confirma.espera > 0 ? "Esa no es. Espera " + confirma.espera + " s antes de intentarlo de nuevo." : raiz.mensaje
                font.family: "Montserrat"
                font.pixelSize: 13
                font.weight: Grosor.boton
                color: "#fe9565"
            }

            // Detalles ▾ (plegado). La zona del clic cubre el texto y la flecha
            Column {
                width: parent.width
                spacing: 8
                Item {
                    width: filaDetalles.width
                    height: filaDetalles.height
                    Row {
                        id: filaDetalles
                        spacing: 4
                        Text {
                            text: "Detalles"
                            font.family: "Montserrat"
                            font.pixelSize: 13
                            font.weight: Grosor.boton
                            color: zonaDet.containsMouse ? "white" : Qt.rgba(1, 1, 1, 0.6)
                        }
                        Icono {
                            anchors.verticalCenter: parent.verticalCenter
                            lado: 14
                            camino: raiz.flechaAbajo
                            tinta: Qt.rgba(1, 1, 1, 0.6)
                            rotation: raiz.verDetalles ? 180 : 0
                            Behavior on rotation { NumberAnimation { duration: 180 } }
                        }
                    }
                    MouseArea {
                        id: zonaDet
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: raiz.verDetalles = !raiz.verDetalles
                    }
                }
                Text {
                    visible: raiz.verDetalles
                    width: parent.width
                    wrapMode: Text.WrapAnywhere
                    text: confirma.detalles
                    font.family: "Montserrat"
                    font.pixelSize: 12
                    font.weight: Grosor.contenido
                    lineHeight: 1.4
                    color: Qt.rgba(1, 1, 1, 0.55)
                }
            }

            // Cancelar · Confirmar
            Row {
                anchors.right: parent.right
                spacing: 10
                Boton { texto: "Cancelar"; onPulsado: confirma.cancelar() }
                Boton {
                    texto: confirma.trabajando ? "Confirmando…" : "Confirmar"
                    estilo: "p"
                    opacity: campo.text !== "" && confirma.espera <= 0 ? 1 : 0.5
                    onPulsado: raiz.confirmar()
                }
            }
        }
    }
}
