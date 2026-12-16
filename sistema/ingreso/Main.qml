/*
 * Borealis OS · Inicio de sesión (ficha os-entrar-y-salir v1 § 5; el prototipo manda).
 * Reemplaza la pantalla del gestor de inicio de sesión de Plasma (Plasma Login Manager): se compila
 * dentro de su programa (plasma-login-greeter) al construir la imagen. La lógica (personas, sesión,
 * entrar) es la de Plasma (GreeterState); aquí va solo nuestra pantalla.
 * - Fondo: Borealis (el predeterminado) desenfocado (22), oscurecido al 62 % y a 1.04.
 * - Arriba: hora y fecha. Centro: avatar 120 con aro, nombre en Gloock 40 y el campo "Contraseña o PIN"
 *   ya enfocado. Debajo, las otras personas. Esquinas: Accesibilidad y teclado · Suspender, Reiniciar, Apagar.
 * - Errores: el campo se sacude, "Esa no es. Inténtalo otra vez.", "Mayúsculas activadas" y espera
 *   creciente (3 intentos = 30 s · 5 = 5 min · 6 = 10 min · luego el doble).
 * Basado en el Main.qml de Plasma Login Manager (LGPL-2.0-or-later).
 */
import QtQuick
import QtQuick.Effects

import org.kde.plasma.private.keyboardindicator as KeyboardIndicator
import org.kde.plasma.workspace.keyboardlayout as Keyboards
import org.kde.plasma.workspace.components as WorkspaceComponents

import org.kde.plasma.login as PlasmaLogin

Item {
    id: raiz
    anchors.fill: parent

    readonly property color night: "#171519"
    readonly property color lily: "#b79cfe"
    readonly property color melon: "#fe9565"
    readonly property var curvaEntrada: [0.22, 1, 0.36, 1, 1, 1]

    // Texto grande (Accesibilidad): todo un 25 % más grande
    property bool textoGrande: false
    property bool altoContraste: false
    readonly property real k: textoGrande ? 1.25 : 1

    KeyboardIndicator.KeyState { id: mayusculas; key: Qt.Key_CapsLock }

    // Despertar con una tecla o el ratón (la lógica de Plasma)
    PlasmaLogin.GreeterEventFilter {
        window: raiz.Window.window
        onKeyPressed: Qt.callLater(() => PlasmaLogin.GreeterState.activateWindow(raiz.Window.window))
        onEscapeKeyPressed: {
            if (Keyboards.KWinVirtualKeyboard.visible)
                Keyboards.KWinVirtualKeyboard.active = false
        }
    }
    Component.onCompleted: {
        PlasmaLogin.GreeterState.activateWindow(raiz.Window.window)
        campo.forceActiveFocus()
    }

    // --- Fondo ------------------------------------------------------------------------------
    Rectangle { anchors.fill: parent; color: raiz.night }
    Image {
        id: fondo
        anchors.fill: parent
        // El fondo predeterminado (Borealis), igual que la pantalla de bloqueo
        source: "file:///usr/share/wallpapers/Borealis/contents/images/" + (raiz.width > 2600 ? "3840x2160" : raiz.width > 1920 ? "2560x1440" : "1920x1080") + ".png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
    }
    MultiEffect {
        source: fondo
        anchors.fill: parent
        autoPaddingEnabled: false
        blurEnabled: true
        blurMax: 32
        blur: 22 / 32
        scale: 1.04
    }
    Rectangle { anchors.fill: parent; color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, raiz.altoContraste ? 0.85 : 0.62) }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onPressed: PlasmaLogin.GreeterState.activateWindow(raiz.Window.window)
        onPositionChanged: PlasmaLogin.GreeterState.activateWindow(raiz.Window.window)
    }

    // --- Hora y fecha (arriba al centro, y 26) ------------------------------------------------
    property date ahora: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: raiz.ahora = new Date() }
    function mayus(t) { return t.replace(/(^|\s)(\S)/g, (m, a, b) => a + b.toUpperCase()) }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 26
        text: Qt.locale("es_CO").toString(raiz.ahora, "h:mm ap").toLowerCase().replace("a.m.", "a. m.").replace("p.m.", "p. m.")
              + " · " + raiz.mayus(Qt.locale("es_CO").toString(raiz.ahora, "ddd d MMM").replace(/\./g, ""))
        font.family: "Montserrat"
        font.pixelSize: 16 * raiz.k
        font.weight: Font.DemiBold
        color: Qt.rgba(1, 1, 1, 0.85)
    }

    // --- La persona elegida -------------------------------------------------------------------
    readonly property int indice: PlasmaLogin.GreeterState.userListIndex
    function dato(i, rol) {
        return PlasmaLogin.UserModel.data(PlasmaLogin.UserModel.index(i, 0), rol)
    }
    readonly property string usuario: dato(indice, PlasmaLogin.UserModel.NameRole) || ""
    readonly property string nombre: dato(indice, PlasmaLogin.UserModel.RealNameRole) || usuario
    readonly property string foto: String(dato(indice, PlasmaLogin.UserModel.IconRole) || "")
    readonly property bool pideClave: dato(indice, PlasmaLogin.UserModel.NeedsPasswordRole) !== false

    // Espera creciente: 3 intentos = 30 s · 5 = 5 min · 6 = 10 min · luego el doble cada vez
    property int fallos: 0
    property int esperaRestante: 0
    function esperaPara(n) {
        if (n >= 6)
            return 600 * Math.pow(2, n - 6)
        if (n === 5)
            return 300
        if (n === 3)
            return 30
        return 0
    }
    function textoEspera(s) {
        if (s >= 60) {
            const m = Math.ceil(s / 60)
            return m + (m === 1 ? " minuto" : " minutos")
        }
        return s + " s"
    }
    Timer {
        id: reloj
        interval: 1000
        repeat: true
        onTriggered: {
            raiz.esperaRestante--
            if (raiz.esperaRestante <= 0) {
                stop()
                raiz.mensaje = ""
                campo.forceActiveFocus()
            }
        }
    }
    property string mensaje: ""
    property bool entrando: false

    function entrar() {
        if (esperaRestante > 0 || entrando)
            return
        if (pideClave && campo.text === "")
            return
        mensaje = ""
        entrando = true
        PlasmaLogin.GreeterState.handleLoginRequest(usuario, campo.text)
    }
    Connections {
        target: PlasmaLogin.Authenticator
        function onLoginFailed() {
            raiz.entrando = false
            raiz.fallos++
            campo.text = ""
            sacudida.restart()
            const espera = raiz.esperaPara(raiz.fallos)
            if (espera > 0) {
                raiz.esperaRestante = espera
                reloj.restart()
            } else {
                raiz.mensaje = "Intenta otra vez."
            }
            campo.forceActiveFocus()
        }
        function onLoginSucceeded() {
            centro.opacity = 0
            esquinas.opacity = 0
        }
    }

    Column {
        id: centro
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -20
        spacing: 0
        Behavior on opacity { NumberAnimation { duration: 260 } }

        // Avatar 120 con aro degradado de 3 px
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 120 * raiz.k
            height: width
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#b79cfe" }
                    GradientStop { position: 0.55; color: "#e99794" }
                    GradientStop { position: 1; color: "#fe9565" }
                }
            }
            Rectangle {
                id: dentro
                anchors.fill: parent
                anchors.margins: 3
                radius: width / 2
                color: "#26212b"
                Text {
                    visible: !foto.visible
                    anchors.centerIn: parent
                    text: (raiz.nombre || "?").charAt(0).toUpperCase()
                    font.family: "Montserrat"
                    font.weight: Font.Bold
                    font.pixelSize: parent.width * 0.42
                    color: "white"
                }
                Image {
                    id: foto
                    anchors.fill: parent
                    source: raiz.foto.indexOf("qrc:") === 0 ? "" : raiz.foto
                    visible: status === Image.Ready
                    fillMode: Image.PreserveAspectCrop
                    layer.enabled: true
                    layer.effect: MultiEffect { maskEnabled: true; maskSource: mascara }
                }
                Rectangle { id: mascara; anchors.fill: parent; radius: width / 2; visible: false; layer.enabled: true }
            }
        }
        Item { width: 1; height: 18 }
        // Nombre en Gloock 40
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: raiz.nombre
            font.family: "Gloock"
            font.pixelSize: 40 * raiz.k
            color: "white"
        }
        Item { width: 1; height: 22 }

        // El campo: 340 × 52, Night 78 %, borde blanco 14 %, botón circular con la flecha
        Item {
            id: caja
            anchors.horizontalCenter: parent.horizontalCenter
            width: 340 * raiz.k
            height: 52 * raiz.k
            visible: raiz.pideClave
            // Contraseña errada: el campo se sacude (360 ms)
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
            // Ratón encima: el borde se aclara
            HoverHandler { id: encimaCampo; cursorShape: Qt.IBeamCursor }
            Rectangle {
                anchors.fill: parent
                anchors.margins: -6
                radius: height / 2
                // Decisión de Andrés: sin aro por tener el foco (el campo siempre lo tiene); basta el hover
                visible: false
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#b79cfe" }
                    GradientStop { position: 0.55; color: "#e99794" }
                    GradientStop { position: 1; color: "#fe9565" }
                }
                Rectangle { anchors.fill: parent; anchors.margins: 3; radius: height / 2; color: "#1c1920" }
            }
            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.78)
                border.width: (raiz.altoContraste ? 2 : 1)
                border.color: Qt.rgba(1, 1, 1, raiz.altoContraste ? 0.6 : encimaCampo.hovered ? 0.34 : 0.14)
                opacity: raiz.esperaRestante > 0 ? 0.5 : 1
            }
            TextInput {
                id: campo
                x: 22
                width: parent.width - x - boton.width - 16
                anchors.verticalCenter: parent.verticalCenter
                enabled: raiz.esperaRestante <= 0 && !raiz.entrando
                echoMode: TextInput.Password
                passwordCharacter: "•"
                font.family: "Montserrat"
                font.pixelSize: 17 * raiz.k
                font.weight: Font.DemiBold
                color: "white"
                clip: true
                focus: true
                Accessible.name: "Inicio de sesión. " + raiz.nombre + ". Contraseña o PIN."
                onAccepted: raiz.entrar()
                onTextChanged: { if (text !== "") raiz.mensaje = ""; PlasmaLogin.GreeterState.userListPassword = text }
                Keys.onEscapePressed: text = ""
            }
            Text {
                visible: campo.text === ""
                x: campo.x
                anchors.verticalCenter: parent.verticalCenter
                text: "Contraseña o PIN"
                font.family: "Montserrat"
                font.pixelSize: 17 * raiz.k
                font.weight: Font.Medium
                color: Qt.rgba(1, 1, 1, 0.55)
            }
            Rectangle {
                id: boton
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                width: parent.height - 12
                height: width
                radius: width / 2
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#b79cfe" }
                    GradientStop { position: 0.55; color: "#e99794" }
                    GradientStop { position: 1; color: "#fe9565" }
                }
                // Ratón encima: el aro del sistema (degradado de 3 px con aire)
                Rectangle {
                    visible: zonaBoton.containsMouse
                    anchors.fill: parent
                    anchors.margins: -6
                    radius: width / 2
                    z: -1
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: "#b79cfe" }
                        GradientStop { position: 0.55; color: "#e99794" }
                        GradientStop { position: 1; color: "#fe9565" }
                    }
                    Rectangle { anchors.fill: parent; anchors.margins: 3; radius: width / 2; color: "#1c1920" }
                }
                Accessible.role: Accessible.Button
                Accessible.name: "Entrar"
                Canvas {
                    anchors.centerIn: parent
                    width: 20; height: 20
                    onPaint: {
                        const c = getContext("2d")
                        c.reset(); c.scale(20 / 24, 20 / 24)
                        c.strokeStyle = "#171519"; c.lineWidth = 2.4; c.lineCap = "round"; c.lineJoin = "round"
                        c.path = "M5 12h14M13 6l6 6-6 6"
                        c.stroke()
                    }
                }
                MouseArea { id: zonaBoton; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: raiz.entrar() }
            }
        }
        // Persona sin contraseña: botón "Entrar"
        Rectangle {
            visible: !raiz.pideClave
            anchors.horizontalCenter: parent.horizontalCenter
            width: 200; height: 52; radius: 26
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "#b79cfe" }
                GradientStop { position: 0.55; color: "#e99794" }
                GradientStop { position: 1; color: "#fe9565" }
            }
            Text { anchors.centerIn: parent; text: "Entrar"; font.family: "Montserrat"; font.pixelSize: 17; font.weight: Font.Bold; color: "#171519" }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: raiz.entrar() }
        }

        // Mensajes en Melon: error, espera, mayúsculas
        Item { width: 1; height: 12 }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            height: 22
            text: raiz.esperaRestante > 0 ? "Demasiados intentos. Espera " + raiz.textoEspera(raiz.esperaRestante) + "."
                : raiz.mensaje !== "" ? raiz.mensaje
                : mayusculas.locked ? "Mayúsculas activadas" : ""
            font.family: "Montserrat"
            font.pixelSize: 14 * raiz.k
            font.weight: Font.DemiBold
            color: raiz.melon
            Accessible.role: Accessible.StaticText
            Accessible.name: text
        }

        // Las otras personas del PC (avatar 48 + nombre 13/600)
        Item { width: 1; height: 10 }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 24
            Repeater {
                model: PlasmaLogin.UserModel
                delegate: Item {
                    required property int index
                    required property string name
                    required property string realName
                    required property string icon
                    visible: index !== raiz.indice
                    width: 84
                    height: 48 + 8 + 18
                    Accessible.role: Accessible.Button
                    Accessible.name: realName || name
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 48; height: 48; radius: 24
                        color: zonaPersona.containsMouse ? "#3c3448" : "#26212b"
                        border.width: 1
                        border.color: Qt.rgba(1, 1, 1, 0.2)
                        Text {
                            anchors.centerIn: parent
                            text: (realName || name).charAt(0).toUpperCase()
                            font.family: "Montserrat"; font.weight: Font.Bold; font.pixelSize: 20
                            color: "white"
                        }
                    }
                    Text {
                        y: 56
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: realName || name
                        font.family: "Montserrat"; font.pixelSize: 13; font.weight: Font.DemiBold
                        color: "white"
                    }
                    MouseArea {
                        id: zonaPersona
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            PlasmaLogin.GreeterState.userListIndex = index
                            campo.text = ""
                            raiz.mensaje = ""
                            campo.forceActiveFocus()
                        }
                    }
                }
            }
        }
    }

    // --- Esquinas de abajo (a 20; pastillas de 44, Night 70 %, 14/600 con icono de 20) ----------
    component Pastilla: Rectangle {
        id: p
        property string texto: ""
        property string icono: ""
        property bool activa: false
        signal pulsar()
        width: filaP.implicitWidth + 32
        height: 44
        radius: 22
        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.7)
        Rectangle {
            visible: zonaP.containsMouse || p.activeFocus || p.activa
            anchors.fill: parent
            anchors.margins: -6
            radius: height / 2
            z: -1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "#b79cfe" }
                GradientStop { position: 0.55; color: "#e99794" }
                GradientStop { position: 1; color: "#fe9565" }
            }
            Rectangle { anchors.fill: parent; anchors.margins: 3; radius: height / 2; color: "#1c1920" }
        }
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: texto
        Keys.onReturnPressed: pulsar()
        Keys.onSpacePressed: pulsar()
        Row {
            id: filaP
            anchors.centerIn: parent
            spacing: 8
            Canvas {
                visible: p.icono !== ""
                anchors.verticalCenter: parent.verticalCenter
                width: 20; height: 20
                onPaint: {
                    const c = getContext("2d")
                    c.reset()
                    c.scale(20 / 24, 20 / 24)
                    c.strokeStyle = "white"; c.lineWidth = 1.8; c.lineCap = "round"; c.lineJoin = "round"
                    c.path = p.icono
                    c.stroke()
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: p.texto
                font.family: "Montserrat"; font.pixelSize: 14; font.weight: Font.DemiBold
                color: "white"
            }
        }
        MouseArea { id: zonaP; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: p.pulsar() }
    }

    Item {
        id: esquinas
        anchors.fill: parent
        Behavior on opacity { NumberAnimation { duration: 260 } }

        // Izquierda: Accesibilidad y teclado
        Row {
            x: 20
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 20
            spacing: 12
            Pastilla {
                texto: "Accesibilidad"
                icono: "M12 21.5a9.5 9.5 0 1 0 0-19 9.5 9.5 0 0 0 0 19zM6.6 10c1.8.4 3.6.6 5.4.6s3.6-.2 5.4-.6M12 10.6v2.6M12 13.2l-2.2 4.6M12 13.2l2.2 4.6M12 5.9a1.1 1.1 0 1 1 0 2.2 1.1 1.1 0 0 1 0-2.2z"
                activa: accesibilidad.visible
                onPulsar: accesibilidad.visible = !accesibilidad.visible
            }
            Pastilla {
                id: teclado
                WorkspaceComponents.KeyboardLayoutSwitcher { id: distribucion; anchors.fill: parent; acceptedButtons: Qt.NoButton }
                    texto: String(distribucion.layoutNames.shortName || "ES").toUpperCase()
                icono: "M4 6h16a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2zM6 10h.01M10 10h.01M14 10h.01M18 10h.01M8 14h8"
                onPulsar: distribucion.keyboardLayout.switchToNextLayout()
            }
        }
        // Accesibilidad: texto grande, alto contraste, teclado en pantalla
        Rectangle {
            id: accesibilidad
            visible: false
            x: 20
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 20 + 44 + 10
            width: 300
            height: opciones.implicitHeight + 16
            radius: 22
            color: "#2a2430"
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)
            Column {
                id: opciones
                x: 8; y: 8
                width: parent.width - 16
                Repeater {
                    model: [
                        { id: "grande", texto: "Texto grande" },
                        { id: "contraste", texto: "Alto contraste" },
                        { id: "teclado", texto: "Teclado en pantalla" }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool encendida: modelData.id === "grande" ? raiz.textoGrande
                            : modelData.id === "contraste" ? raiz.altoContraste : Keyboards.KWinVirtualKeyboard.active
                        width: opciones.width
                        height: 44
                        radius: 22
                        color: zonaO.containsMouse ? "#3c3448" : "transparent"
                        Text { x: 16; anchors.verticalCenter: parent.verticalCenter; text: modelData.texto; font.family: "Montserrat"; font.pixelSize: 15; font.weight: Font.DemiBold; color: "white" }
                        Rectangle {
                            anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                            width: 44; height: 26; radius: 13
                            color: parent.encendida ? raiz.lily : Qt.rgba(1, 1, 1, 0.28)
                            Rectangle { y: 3; x: parent.parent.encendida ? 21 : 3; width: 20; height: 20; radius: 10; color: "white" }
                        }
                        MouseArea {
                            id: zonaO
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                if (modelData.id === "grande") raiz.textoGrande = !raiz.textoGrande
                                else if (modelData.id === "contraste") raiz.altoContraste = !raiz.altoContraste
                                else {
                                    Keyboards.KWinVirtualKeyboard.enabled = true
                                    Keyboards.KWinVirtualKeyboard.active = !Keyboards.KWinVirtualKeyboard.active
                                }
                            }
                        }
                    }
                }
            }
        }

        // Derecha: Suspender · Reiniciar · Apagar (directos: aquí no hay apps abiertas que cuidar)
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 20
            spacing: 12
            Pastilla {
                visible: PlasmaLogin.SessionManagement.canSuspend
                texto: "Suspender"
                icono: "M20 14.5A8 8 0 0 1 9.5 4a8 8 0 1 0 10.5 10.5z"
                onPulsar: PlasmaLogin.SessionManagement.suspend()
            }
            Pastilla {
                visible: PlasmaLogin.SessionManagement.canReboot
                texto: "Reiniciar"
                icono: "M20 12a8 8 0 1 1-2.3-5.6M20 4v4h-4"
                onPulsar: PlasmaLogin.SessionManagement.requestReboot(PlasmaLogin.SessionManagement.ConfirmationMode.Skip)
            }
            Pastilla {
                visible: PlasmaLogin.SessionManagement.canShutdown
                texto: "Apagar"
                icono: "M12 3v9M6.3 6.3a8 8 0 1 0 11.4 0"
                onPulsar: PlasmaLogin.SessionManagement.requestShutdown(PlasmaLogin.SessionManagement.ConfirmationMode.Skip)
            }
        }
    }
}
