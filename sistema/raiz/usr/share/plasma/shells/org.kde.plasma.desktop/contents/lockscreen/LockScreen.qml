/*
 * Borealis OS · Bloqueo (ficha os-entrar-y-salir v1 § 6; el prototipo manda).
 * Reemplaza la pantalla de bloqueo de Plasma (la carga el bloqueo de Plasma, KScreenLocker).
 * - En reposo: el fondo nítido; la hora en Gloock 150 con "a. m." 26/600, la fecha 22/600 y la
 *   pastilla "3 avisos · entra para verlos" (solo cuántos). Abajo: "Pulsa cualquier tecla o haz clic para entrar".
 * - Al tocar una tecla o hacer clic (500 ms, curva de entrada): el fondo se desenfoca, la hora sube y se
 *   encoge (64), la fecha a 15, y aparecen el avatar 96, el nombre en Gloock 30 y el campo (como el Inicio
 *   de sesión). Debajo: "Entrar con otra persona". "Esc" o 20 s sin escribir vuelven a la hora grande.
 * - Esquinas: Accesibilidad y teclado a la izquierda; solo Apagar a la derecha.
 * Basado en la pantalla de bloqueo de Plasma (GPL-2.0-or-later): usa su "authenticator".
 */
import QtQuick
import Borealis.Texto
import QtQuick.Effects
import QtCore

import org.kde.plasma.private.sessions
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator
import org.kde.plasma.workspace.keyboardlayout as Keyboards
import org.kde.plasma.workspace.components as WorkspaceComponents

Item {
    id: root

    // Propiedades y señales que el bloqueo de Plasma espera encontrar
    property bool debug: false
    property string notification
    signal clearPassword()
    signal notificationRepeated()
    property bool viewVisible: false

    implicitWidth: 800
    implicitHeight: 600

    readonly property color melon: "#fe9565"
    readonly property color lily: "#b79cfe"
    readonly property var curvaEntrada: [0.22, 1, 0.36, 1, 1, 1]
    property bool textoGrande: false
    property bool altoContraste: false
    readonly property real k: textoGrande ? 1.25 : 1

    // Despierto: se ve el campo
    property bool despierto: false
    property string mensaje: ""
    property bool comprobando: false

    SessionManagement { id: sesion }
    KeyboardIndicator.KeyState { id: mayusculas; key: Qt.Key_CapsLock }

    // Cuántos avisos hay sin ver (lo anota Aura; solo el número)
    Settings {
        id: compartido
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/borealis-aura.conf"
        category: "Aura"
    }
    property int avisos: 0
    function leerAvisos() { avisos = parseInt(compartido.value("avisosSinVer", 0)) || 0 }
    Component.onCompleted: leerAvisos()

    function despertar() {
        if (!despierto) {
            despierto = true
            leerAvisos()
        }
        dormir.restart()
        authenticator.startAuthenticating()
        campo.forceActiveFocus()
    }
    function volverAReposo() {
        despierto = false
        campo.text = ""
        mensaje = ""
        root.forceActiveFocus()
    }
    // 20 s sin escribir: vuelve a la hora grande
    Timer { id: dormir; interval: 20000; onTriggered: if (campo.text === "") root.volverAReposo() }
    // Mantiene vivo el desbloqueo mientras se ve el campo (como Plasma)
    Timer {
        interval: 1000
        repeat: true
        running: root.despierto && !authenticator.unlocked
        onTriggered: authenticator.startAuthenticating()
    }

    function entrar() {
        if (comprobando || campo.text === "")
            return
        comprobando = true
        mensaje = ""
        if (authenticator.pamTimeout)
            pendiente = campo.text
        else
            authenticator.respond(campo.text)
    }
    property string pendiente: ""
    Connections {
        target: authenticator
        function onFailed(kind) {
            if (kind !== 0)
                return
            root.comprobando = false
            root.mensaje = "Intenta otra vez."
            campo.text = ""
            sacudida.restart()
            authenticator.startAuthenticating()
            campo.forceActiveFocus()
        }
        function onSucceeded() {
            authenticator.stopAuthenticating()
            Qt.quit()
        }
        function onPamTimeoutChanged() {
            if (!authenticator.pamTimeout && root.pendiente.length > 0) {
                authenticator.respond(root.pendiente)
                root.pendiente = ""
            }
        }
        function onErrorMessageChanged() {
            if (authenticator.errorMessage)
                root.mensaje = authenticator.errorMessage
        }
    }

    focus: true
    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Escape) {
            root.volverAReposo()
            e.accepted = true
            return
        }
        root.despertar()
        if (e.text && e.text.trim() !== "" && !(e.modifiers & (Qt.ControlModifier | Qt.AltModifier)))
            campo.text += e.text
        e.accepted = true
    }

    // --- Fondo: nítido en reposo; desenfocado al despertar ----------------------------------------
    Rectangle { anchors.fill: parent; color: "#171519" }
    Image {
        id: fondo
        anchors.fill: parent
        // El fondo predeterminado (Borealis), igual que el inicio de sesión
        source: "file:///usr/share/wallpapers/Borealis/contents/images/" + (root.width > 2600 ? "3840x2160" : root.width > 1920 ? "2560x1440" : "1920x1080") + ".png"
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
        blur: root.despierto ? 22 / 32 : 0
        scale: root.despierto ? 1.04 : 1
        Behavior on blur { NumberAnimation { duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: root.curvaEntrada } }
        Behavior on scale { NumberAnimation { duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: root.curvaEntrada } }
    }
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, root.altoContraste ? 0.85 : root.despierto ? 0.62 : 0.3)
        Behavior on color { ColorAnimation { duration: 500 } }
    }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.ArrowCursor
        onClicked: root.despertar()
    }

    // --- Hora y fecha ------------------------------------------------------------------------------
    property date ahora: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.ahora = new Date() }
    function mayus(t) { return t.replace(/(^|\s)(\S)/g, (m, a, b) => a + b.toUpperCase()) }
    readonly property string hora: (ahora.getHours() % 12 || 12) + ":" + String(ahora.getMinutes()).padStart(2, "0")
    readonly property string ampm: ahora.getHours() < 12 ? "a. m." : "p. m."
    readonly property string fecha: ["Dom", "Lun", "Mar", "Mié", "Jue", "Vie", "Sáb"][ahora.getDay()] + " " + ahora.getDate() + " "
        + ["Ene", "Feb", "Mar", "Abr", "May", "Jun", "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"][ahora.getMonth()]

    Column {
        id: reloj
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.despierto ? centro.y - height - 28 : (root.height - height) / 2
        spacing: root.despierto ? 4 : 8
        Behavior on y { NumberAnimation { duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: root.curvaEntrada } }
        Accessible.role: Accessible.StaticText
        Accessible.name: "Bloqueado. " + root.hora + ". " + (root.avisos > 0 ? root.avisos + (root.avisos === 1 ? " aviso." : " avisos.") : "")
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10
            Text {
                text: root.hora
                font.family: "Gloock"
                font.pixelSize: (root.despierto ? 64 : 150) * root.k
                color: "white"
                Behavior on font.pixelSize { NumberAnimation { duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: root.curvaEntrada } }
            }
            Text {
                anchors.baseline: parent.children[0].baseline
                text: root.ampm
                font.family: "Montserrat"
                font.weight: Grosor.contenido
                font.pixelSize: (root.despierto ? 16 : 26) * root.k
                color: Qt.rgba(1, 1, 1, 0.85)
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.fecha
            font.family: "Montserrat"
            font.weight: Grosor.contenido
            font.pixelSize: (root.despierto ? 15 : 22) * root.k
            color: Qt.rgba(1, 1, 1, 0.9)
        }
        Item { width: 1; height: root.despierto ? 0 : 14 }   // + 8 de espacio = 22 (prototipo)
        // "3 avisos · entra para verlos" (se cuentan, no se leen)
        Rectangle {
            visible: !root.despierto && root.avisos > 0
            anchors.horizontalCenter: parent.horizontalCenter
            width: filaAvisos.implicitWidth + 32
            height: 44
            radius: 22
            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.7)
            Row {
                id: filaAvisos
                anchors.centerIn: parent
                spacing: 8
                Canvas {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 18; height: 18
                    onPaint: {
                        const c = getContext("2d")
                        c.reset(); c.scale(18 / 24, 18 / 24)
                        c.strokeStyle = "white"; c.lineWidth = 1.8; c.lineCap = "round"; c.lineJoin = "round"
                        c.path = "M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15zM10 20.5a2 2 0 0 0 4 0"
                        c.stroke()
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.avisos + (root.avisos === 1 ? " aviso" : " avisos") + " · entra para verlos"
                    font.family: "Montserrat"; font.weight: Grosor.contenido; font.pixelSize: 14 * root.k
                    color: "white"
                }
            }
        }
    }

    // "Pulsa cualquier tecla o haz clic para entrar"
    Text {
        visible: !root.despierto
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 34
        text: "Pulsa cualquier tecla o haz clic para entrar"
        font.family: "Montserrat"; font.weight: Grosor.contenido; font.pixelSize: 15 * root.k
        color: Qt.rgba(1, 1, 1, 0.8)
    }

    // --- Despierto: avatar 96, nombre Gloock 30 y el campo --------------------------------------
    Column {
        id: centro
        anchors.horizontalCenter: parent.horizontalCenter
        // Misma altura que en el Inicio de sesión
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -20
        opacity: root.despierto ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 400 } }
        spacing: 0

        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 96 * root.k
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
                anchors.fill: parent
                anchors.margins: 3
                radius: width / 2
                color: "#26212b"
                Text {
                    visible: !foto.visible
                    anchors.centerIn: parent
                    text: String(kscreenlocker_userName || "?").charAt(0).toUpperCase()
                    font.family: "Montserrat"; font.weight: Grosor.titulo; font.pixelSize: parent.width * 0.42
                    color: "white"
                }
                Image {
                    id: foto
                    anchors.fill: parent
                    source: kscreenlocker_userImage !== "" ? "file://" + kscreenlocker_userImage : ""
                    visible: status === Image.Ready
                    fillMode: Image.PreserveAspectCrop
                    layer.enabled: true
                    layer.effect: MultiEffect { maskEnabled: true; maskSource: mascara }
                }
                Rectangle { id: mascara; anchors.fill: parent; radius: width / 2; visible: false; layer.enabled: true }
            }
        }
        Item { width: 1; height: 14 }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: kscreenlocker_userName
            font.family: "Gloock"; font.pixelSize: 30 * root.k
            color: "white"
        }
        Item { width: 1; height: 20 }

        // El campo (mismo diseño que el Inicio de sesión)
        Item {
            id: caja
            anchors.horizontalCenter: parent.horizontalCenter
            width: 340 * root.k
            height: 52 * root.k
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
            HoverHandler { id: encimaCampo; cursorShape: Qt.IBeamCursor }
            Rectangle {
                anchors.fill: parent
                anchors.margins: -6
                radius: height / 2
                // Igual que el Inicio de sesión (decisión de Andrés): sin aro por tener el foco; basta el hover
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
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, encimaCampo.hovered ? 0.34 : 0.14)
            }
            TextInput {
                id: campo
                x: 22
                width: parent.width - x - boton.width - 16
                anchors.verticalCenter: parent.verticalCenter
                enabled: !root.comprobando
                echoMode: TextInput.Password
                passwordCharacter: "•"
                font.family: "Montserrat"; font.pixelSize: 17 * root.k; font.weight: Grosor.contenido
                color: "white"
                clip: true
                Accessible.name: kscreenlocker_userName + ". Contraseña o PIN."
                onAccepted: root.entrar()
                onTextChanged: { if (text !== "") root.mensaje = ""; dormir.restart() }
                Keys.onEscapePressed: root.volverAReposo()
            }
            Text {
                visible: campo.text === ""
                x: campo.x
                anchors.verticalCenter: parent.verticalCenter
                text: "Contraseña o PIN"
                font.family: "Montserrat"; font.pixelSize: 17 * root.k; font.weight: Grosor.contenido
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
                Accessible.role: Accessible.Button
                Accessible.name: "Entrar"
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
                MouseArea { id: zonaBoton; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.entrar() }
            }
        }

        Item { width: 1; height: 12 }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            height: 22
            text: root.mensaje !== "" ? root.mensaje : mayusculas.locked ? "Mayúsculas activadas" : ""
            font.family: "Montserrat"; font.pixelSize: 14 * root.k; font.weight: Grosor.contenido
            color: root.melon
            Accessible.role: Accessible.StaticText
            Accessible.name: text
        }
        Item { width: 1; height: 8 }
        // "Entrar con otra persona": va al Inicio de sesión; esta sesión sigue abierta y bloqueada
        Text {
            visible: sesion.canSwitchUser
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Entrar con otra persona"
            font.family: "Montserrat"; font.pixelSize: 14 * root.k; font.weight: Grosor.contenido
            font.underline: zonaOtra.containsMouse
            color: Qt.rgba(1, 1, 1, 0.8)
            MouseArea { id: zonaOtra; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: sesion.switchUser() }
        }
    }

    // --- Esquinas: Accesibilidad y teclado a la izquierda; solo Apagar a la derecha ------------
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
                    c.reset(); c.scale(20 / 24, 20 / 24)
                    c.strokeStyle = "white"; c.lineWidth = 1.8; c.lineCap = "round"; c.lineJoin = "round"
                    c.path = p.icono
                    c.stroke()
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: p.texto
                font.family: "Montserrat"; font.pixelSize: 14; font.weight: Grosor.contenido
                color: "white"
            }
        }
        MouseArea { id: zonaP; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: p.pulsar() }
    }
    Row {
        x: 20
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20
        spacing: 10
        Pastilla {
            texto: "Accesibilidad"
            icono: "M12 21.5a9.5 9.5 0 1 0 0-19 9.5 9.5 0 0 0 0 19zM6.6 10c1.8.4 3.6.6 5.4.6s3.6-.2 5.4-.6M12 10.6v2.6M12 13.2l-2.2 4.6M12 13.2l2.2 4.6M12 5.9a1.1 1.1 0 1 1 0 2.2 1.1 1.1 0 0 1 0-2.2z"
            activa: accesibilidad.visible
            onPulsar: { root.despertar(); accesibilidad.visible = !accesibilidad.visible }
        }
        Pastilla {
            WorkspaceComponents.KeyboardLayoutSwitcher { id: distribucion; anchors.fill: parent; acceptedButtons: Qt.NoButton }
            texto: String(distribucion.layoutNames.shortName || "ES").toUpperCase()
            icono: "M4 6h16a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2zM6 10h.01M10 10h.01M14 10h.01M18 10h.01M8 14h8"
            onPulsar: distribucion.keyboardLayout.switchToNextLayout()
        }
    }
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
                    readonly property bool encendida: modelData.id === "grande" ? root.textoGrande
                        : modelData.id === "contraste" ? root.altoContraste : Keyboards.KWinVirtualKeyboard.active
                    width: opciones.width
                    height: 44
                    radius: 22
                    color: zonaO.containsMouse ? "#3c3448" : "transparent"
                    Text { x: 16; anchors.verticalCenter: parent.verticalCenter; text: modelData.texto; font.family: "Montserrat"; font.pixelSize: 15; font.weight: Grosor.contenido; color: "white" }
                    Rectangle {
                        anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                        width: 44; height: 26; radius: 13
                        color: parent.encendida ? root.lily : Qt.rgba(1, 1, 1, 0.28)
                        Rectangle { y: 3; x: parent.parent.encendida ? 21 : 3; width: 20; height: 20; radius: 10; color: "white" }
                    }
                    MouseArea {
                        id: zonaO
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            if (modelData.id === "grande") root.textoGrande = !root.textoGrande
                            else if (modelData.id === "contraste") root.altoContraste = !root.altoContraste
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
    Pastilla {
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20
        visible: sesion.canShutdown
        texto: "Apagar"
        icono: "M12 3v9M6.3 6.3a8 8 0 1 0 11.4 0"
        onPulsar: sesion.requestShutdown(SessionManagement.ConfirmationMode.Skip)
    }
}
