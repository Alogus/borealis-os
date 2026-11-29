/*
 * Borealis OS · Ajustes v2, entrega 1 (ficha os-ajustes v2; el prototipo manda).
 * App propia a pantalla completa con Enfoque: el fondo se desenfoca (14), escala a 1.04 y se
 * oscurece (Night 74 %) en 380 ms. Va por encima de la Barra y de Aura.
 * Columna de 12 tarjetas a la izquierda + panel a la derecha. "Esc" vuelve; desde la columna, cierra.
 * Entrega 1: estructura, patrones, Conexiones y Pantalla y sonido. Las demás tarjetas muestran
 * "Esta sección llega en una próxima versión…" hasta su entrega.
 */
import QtQuick
import QtQuick.Effects
import org.kde.layershell as LayerShell
import "iconos.js" as Iconos

Window {
    id: ventana
    visible: true
    color: "transparent"
    title: "Ajustes"
    flags: Qt.FramelessWindowHint

    LayerShell.Window.scope: "borealis-ajustes"
    LayerShell.Window.layer: LayerShell.Window.LayerOverlay
    LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorBottom
                               | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight
    LayerShell.Window.exclusionZone: -1
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityExclusive
    LayerShell.Window.activateOnShow: true

    Item {
        id: ajustes
        anchors.fill: parent
        focus: true

        readonly property var curvaEntrada: [0.22, 1, 0.36, 1, 1, 1]
        readonly property var curvaSalida: [0.4, 0, 0.2, 1, 1, 1]
        readonly property color lily: "#b79cfe"
        readonly property color peach: "#e99794"
        readonly property color melon: "#fe9565"

        // Las 12 tarjetas (ficha § 3): título, subtítulo, color de foco y panel
        readonly property var tarjetas: [
            { id: "conexiones", titulo: "Conexiones", sub: "Wifi, Bluetooth y red", tinta: lily, icono: "conexiones", panel: "paneles/Conexiones.qml" },
            { id: "apariencia", titulo: "Apariencia", sub: "Fondos, sonidos y efectos", tinta: peach, icono: "apariencia", panel: "" },
            { id: "escritorio-y-barra", titulo: "Escritorio y Barra", sub: "Barra, Aura, ventanas y widgets", tinta: melon, icono: "escritorio", panel: "" },
            { id: "pantalla-y-sonido", titulo: "Pantalla y sonido", sub: "Brillo, volumen y pantallas", tinta: lily, icono: "pantalla", panel: "paneles/PantallaSonido.qml" },
            { id: "energia", titulo: "Energía", sub: "Batería y suspensión", tinta: peach, icono: "energia", panel: "" },
            { id: "dispositivos", titulo: "Dispositivos", sub: "Teclado, ratón, táctil e impresoras", tinta: melon, icono: "dispositivos", panel: "" },
            { id: "apps", titulo: "Apps", sub: "Instaladas, predeterminadas y avisos", tinta: lily, icono: "apps", panel: "" },
            { id: "cuentas", titulo: "Cuentas", sub: "Personas en este PC e invitado", tinta: peach, icono: "cuentas", panel: "" },
            { id: "privacidad", titulo: "Privacidad y seguridad", sub: "Permisos, bloqueo y cifrado", tinta: melon, icono: "privacidad", panel: "" },
            { id: "accesibilidad", titulo: "Accesibilidad", sub: "Ver, oír y moverse", tinta: lily, icono: "accesibilidad", panel: "" },
            { id: "sistema", titulo: "Sistema", sub: "Idioma, hora y actualizaciones", tinta: peach, icono: "sistema", panel: "" },
            { id: "apoya", titulo: "Apoya a Borealis", sub: "Patrocinar, aportar o donar", tinta: peach, icono: "apoya", panel: "" }
        ]

        property bool abierto: false
        property string seccion: "conexiones"         // la tarjeta elegida (o "perfil")
        property string sub: ""                       // subpanel abierto
        property string tituloSub: ""
        property var filaOrigen: null                 // fila desde la que se abrió el subpanel
        property string region: "columna"             // dónde está el teclado: columna o panel
        property var filaActual: null                 // la fila con el foco del teclado en el panel

        readonly property var tarjetaActual: tarjetas.find(t => t.id === seccion) || null

        // --- Abrir y cerrar ------------------------------------------------------------------------
        Component.onCompleted: {
            if (sistema.panelInicial)
                seleccionar(sistema.panelInicial)
            sistema.preguntar("fondo", "/usr/libexec/borealis-apps", ["fondo"])
            abierto = true
        }
        Connections {
            target: sistema
            function onRespuesta(id, texto) {
                if (id === "fondo" && texto.trim())
                    imagenFondo.source = "file://" + texto.trim()
            }
            function onPedido(panel) {
                if (panel)
                    ajustes.seleccionar(panel)
                ventana.requestActivate()
            }
        }
        function cerrar() {
            abierto = false
            salir.start()
        }
        Timer { id: salir; interval: 270; onTriggered: Qt.quit() }
        // "Abrir herramientas avanzadas": los Ajustes de KDE (Ajustes se cierra para dejarlos ver)
        function herramientasAvanzadas(modulo) {
            sistema.ejecutar("systemsettings", modulo ? [modulo] : [])
            cerrar()
        }

        // --- Elegir tarjeta, subpanel y fila ------------------------------------------------------
        function seleccionar(id) {
            if (id !== "perfil" && !tarjetas.find(t => t.id === id))
                return
            if (seccion === id && sub === "")
                return
            cerrarMenu()
            sub = ""
            filaActual = null
            cambio.siguiente = id
            cambio.restart()
        }
        // Cambio de panel: se apaga 110 ms y vuelve con el nuevo (160 ms)
        Timer {
            id: cambio
            property string siguiente: ""
            interval: 110
            onTriggered: {
                ajustes.seccion = siguiente
                desplazable.contentY = 0
            }
            onRunningChanged: if (running) cuerpo.opacity = 0
        }
        onSeccionChanged: cuerpo.opacity = 1
        function abrirSub(id, titulo, desde) {
            cerrarMenu()
            filaOrigen = desde || filaActual
            tituloSub = titulo
            sub = id
            desplazable.contentY = 0
            entradaSub.restart()
            filaActual = null
            if (region === "panel")
                Qt.callLater(() => { const f = filasDelPanel(); if (f.length) enfocarFila(f[0]) })
        }
        function volverDeSub() {
            const origen = filaOrigen
            sub = ""
            cerrarMenu()
            Qt.callLater(() => { if (origen) enfocarFila(origen) })
        }
        function enfocarFila(f) {
            filaActual = f
            region = "panel"
            asegurarVisible(f)
        }
        function asegurarVisible(f) {
            if (!f)
                return
            const p = f.mapToItem(desplazable.contentItem, 0, 0)
            if (p.y < desplazable.contentY)
                desplazable.contentY = Math.max(0, p.y - 8)
            else if (p.y + f.height > desplazable.contentY + desplazable.height)
                desplazable.contentY = Math.min(desplazable.contentHeight - desplazable.height, p.y + f.height - desplazable.height + 8)
        }
        // Todas las filas visibles del panel, en orden
        function filasDelPanel() {
            const l = []
            const recorrer = (it) => {
                if (!it || !it.visible)
                    return
                if (it.esFila === true && it.fija !== true) {
                    l.push(it)
                    return
                }
                for (let i = 0; i < it.children.length; i++)
                    recorrer(it.children[i])
            }
            recorrer(cuerpo)
            l.sort((a, b) => a.mapToItem(cuerpo, 0, 0).y - b.mapToItem(cuerpo, 0, 0).y || a.mapToItem(cuerpo, 0, 0).x - b.mapToItem(cuerpo, 0, 0).x)
            return l
        }
        function moverEnPanel(paso) {
            const l = filasDelPanel()
            if (!l.length)
                return
            let i = l.indexOf(filaActual)
            i = i < 0 ? 0 : Math.max(0, Math.min(l.length - 1, i + paso))
            enfocarFila(l[i])
        }
        function entrarAlPanel() {
            const l = filasDelPanel()
            if (l.length)
                enfocarFila(l[0])
        }

        // --- Lista desplegable (ficha § 4): menú con check en la elegida --------------------------
        property var menuOpciones: []
        property string menuActual: ""
        property var menuElegir: null
        property int menuFoco: 0
        function abrirMenu(desde, opciones, actual, alElegir) {
            menuOpciones = opciones
            menuActual = actual
            menuElegir = alElegir
            menuFoco = Math.max(0, opciones.findIndex(o => o.valor === actual))
            const p = desde.mapToItem(escenario, desde.width, desde.height)
            menu.x = Math.max(480, p.x - menu.width - 20)
            menu.y = Math.min(escenario.height - menu.height - 16, p.y - 6)
            menu.visible = true
        }
        function cerrarMenu() { menu.visible = false }
        function elegirDelMenu(i) {
            const o = menuOpciones[i]
            cerrarMenu()
            if (o && menuElegir)
                menuElegir(o.valor)
        }

        // --- Teclado (ficha § 7) -------------------------------------------------------------------
        Keys.onPressed: (e) => {
            if (menu.visible) {
                if (e.key === Qt.Key_Escape) cerrarMenu()
                else if (e.key === Qt.Key_Down) menuFoco = Math.min(menuOpciones.length - 1, menuFoco + 1)
                else if (e.key === Qt.Key_Up) menuFoco = Math.max(0, menuFoco - 1)
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) elegirDelMenu(menuFoco)
                e.accepted = true
                return
            }
            if (region === "columna") {
                const ids = ["perfil"].concat(tarjetas.map(t => t.id))
                const i = ids.indexOf(seccion)
                if (e.key === Qt.Key_Down) seleccionar(ids[Math.min(ids.length - 1, i + 1)])
                else if (e.key === Qt.Key_Up) seleccionar(ids[Math.max(0, i - 1)])
                else if (e.key === Qt.Key_Right || e.key === Qt.Key_Return || e.key === Qt.Key_Enter) entrarAlPanel()
                else if (e.key === Qt.Key_Escape) cerrar()
                else return
                e.accepted = true
                return
            }
            // En el panel
            const f = filaActual
            if (e.key === Qt.Key_Down) moverEnPanel(1)
            else if (e.key === Qt.Key_Up) moverEnPanel(-1)
            else if (e.key === Qt.Key_Left) {
                if (!(f && f.izquierda())) {
                    if (sub !== "") volverDeSub()
                    else { region = "columna"; filaActual = null }
                }
            } else if (e.key === Qt.Key_Right) {
                if (f) f.derecha()
            } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                if (f) f.activar()
            } else if (e.key === Qt.Key_Escape) {
                if (sub !== "") volverDeSub()
                else { region = "columna"; filaActual = null }
            } else return
            e.accepted = true
        }

        // --- Enfoque: el fondo desenfocado detrás de Ajustes -------------------------------------
        Rectangle {
            anchors.fill: parent
            color: "#171519"
            opacity: ajustes.abierto ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: ajustes.abierto ? 200 : 260 } }
        }
        Image {
            id: imagenFondo
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: false
        }
        MultiEffect {
            source: imagenFondo
            anchors.fill: parent
            autoPaddingEnabled: false
            blurEnabled: true
            blurMax: 32
            blur: ajustes.abierto ? 14 / 32 : 0
            scale: ajustes.abierto ? 1.04 : 1
            opacity: ajustes.abierto ? 1 : 0
            Behavior on blur { NumberAnimation { duration: ajustes.abierto ? 380 : 260; easing.type: Easing.BezierSpline; easing.bezierCurve: ajustes.abierto ? ajustes.curvaEntrada : ajustes.curvaSalida } }
            Behavior on scale { NumberAnimation { duration: ajustes.abierto ? 380 : 260; easing.type: Easing.BezierSpline; easing.bezierCurve: ajustes.abierto ? ajustes.curvaEntrada : ajustes.curvaSalida } }
            Behavior on opacity { NumberAnimation { duration: ajustes.abierto ? 200 : 260 } }
        }
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.74)
            opacity: ajustes.abierto ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: ajustes.abierto ? 380 : 260 } }
        }
        // Clic fuera de todo: cierra la lista desplegable
        MouseArea { anchors.fill: parent; onClicked: ajustes.cerrarMenu() }

        // --- El lienzo de 1280 × 720: crece con la pantalla conservando sus proporciones
        // (decisión de Andrés: en pantallas grandes se veía pequeño; nunca se achica del diseño)
        readonly property real tamano: Math.max(1, Math.min(width / 1280, height / 720))
        Item {
            id: escenario
            width: 1280
            height: 720
            anchors.centerIn: parent
            opacity: ajustes.abierto ? 1 : 0
            scale: (ajustes.abierto ? 1 : 0.98) * ajustes.tamano
            Behavior on opacity { NumberAnimation { duration: ajustes.abierto ? 300 : 220 } }
            Behavior on scale { NumberAnimation { duration: ajustes.abierto ? 380 : 260; easing.type: Easing.BezierSpline; easing.bezierCurve: ajustes.abierto ? ajustes.curvaEntrada : ajustes.curvaSalida } }

            // Cabecera: "Ajustes" (Gloock 44) y tu avatar + nombre (pastilla 44) → Mi perfil
            Item {
                x: 64
                y: 24
                width: 380
                height: 60
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Ajustes"
                    font.family: "Gloock"
                    font.pixelSize: 44
                    color: "white"
                }
                Rectangle {
                    id: perfil
                    readonly property bool elegido: ajustes.seccion === "perfil"
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: filaPerfil.implicitWidth + 22
                    height: 44
                    radius: 22
                    color: elegido || zonaPerfil.containsMouse ? "#26212b" : Qt.rgba(1, 1, 1, 0.07)
                    Accessible.role: Accessible.Button
                    Accessible.name: "Mi perfil, " + sistema.nombre
                    Aro { visible: perfil.elegido && ajustes.region === "columna"; radio: 22 }
                    Row {
                        id: filaPerfil
                        x: 6
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10
                        Avatar { lado: 32; anchors.verticalCenter: parent.verticalCenter }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: sistema.nombre
                            font.family: "Montserrat"
                            font.pixelSize: 15
                            font.weight: perfil.elegido ? Font.Bold : Font.DemiBold
                            color: perfil.elegido ? ajustes.melon : "white"
                        }
                    }
                    MouseArea {
                        id: zonaPerfil
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { ajustes.region = "columna"; ajustes.seleccionar("perfil") }
                    }
                }
            }

            // Columna de tarjetas (x 64, y 100, ancho 380; 36 de alto, radio 14, 12 entre ellas)
            Column {
                x: 64
                y: 100
                width: 380
                spacing: 12
                Repeater {
                    model: ajustes.tarjetas
                    delegate: Column {
                        id: hueco
                        required property var modelData
                        required property int index
                        width: 380
                        spacing: 12
                        Rectangle {
                            visible: hueco.modelData.id === "apoya"
                            x: 12
                            width: parent.width - 24
                            height: 1
                            color: Qt.rgba(1, 1, 1, 0.14)
                        }
                        Rectangle {
                            id: tarjeta
                            readonly property bool elegida: ajustes.seccion === hueco.modelData.id
                            width: 380
                            height: 36
                            radius: 14
                            color: elegida || zonaTarjeta.containsMouse ? "#26212b" : Qt.rgba(1, 1, 1, 0.07)
                            Accessible.role: Accessible.Button
                            Accessible.name: "Ajustes. " + hueco.modelData.titulo + ", " + (hueco.index + 1) + " de 12."
                            Aro { visible: tarjeta.elegida; radio: 14 }
                            Row {
                                x: 16
                                width: parent.width - 32
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 12
                                Icono {
                                    anchors.verticalCenter: parent.verticalCenter
                                    camino: Iconos.tarjetas[hueco.modelData.icono]
                                    relleno: hueco.modelData.id === "apoya"
                                    tinta: tarjeta.elegida ? hueco.modelData.tinta : "white"
                                }
                                Text {
                                    id: tituloTarjeta
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: hueco.modelData.titulo
                                    font.family: "Montserrat"
                                    font.pixelSize: 15
                                    font.weight: tarjeta.elegida ? Font.Bold : Font.DemiBold
                                    color: tarjeta.elegida ? hueco.modelData.tinta : "white"
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 20 - tituloTarjeta.width - 24
                                    text: hueco.modelData.sub
                                    elide: Text.ElideRight
                                    font.family: "Montserrat"
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: Qt.rgba(1, 1, 1, 0.74)
                                }
                            }
                            MouseArea {
                                id: zonaTarjeta
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: { ajustes.region = "columna"; ajustes.seleccionar(hueco.modelData.id) }
                            }
                        }
                    }
                }
            }

            // Sombra del panel en su propia capa (así el panel se dibuja nítido al crecer con la
            // pantalla). Pedido de Andrés: más difuminada, hacia los lados y sin caer hacia abajo.
            Rectangle {
                x: 480
                y: 28
                width: 736
                height: 664
                radius: 28
                color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.9)
                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: Qt.rgba(0, 0, 0, 0.42)
                    blurMax: 64
                    shadowBlur: 1
                    shadowScale: 1.04
                    shadowVerticalOffset: 0
                    shadowHorizontalOffset: 0
                }
            }

            // Panel (x 480, y 28, 736 × 664, radio 28)
            Rectangle {
                id: panel
                x: 480
                y: 28
                width: 736
                height: 664
                radius: 28
                color: "transparent"
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.14)

                // Cabecera del panel: título Gloock 30 + "Esc · Cerrar"; en un subpanel, "Volver",
                // título 24 centrado y "Esc · Volver"
                Item {
                    id: cabeceraPanel
                    x: 18
                    y: 18
                    width: parent.width - 36
                    height: 54
                    Text {
                        visible: ajustes.sub === ""
                        x: 20
                        anchors.verticalCenter: parent.verticalCenter
                        text: ajustes.seccion === "perfil" ? "Mi perfil" : (ajustes.tarjetaActual && ajustes.seccion !== "apoya" ? ajustes.tarjetaActual.titulo : "")
                        font.family: "Gloock"
                        font.pixelSize: 30
                        color: "white"
                    }
                    Pildora {
                        visible: ajustes.sub !== ""
                        x: 20
                        anchors.verticalCenter: parent.verticalCenter
                        icono: Iconos.atras
                        texto: "Volver"
                        onActivar: ajustes.volverDeSub()
                    }
                    Text {
                        visible: ajustes.sub !== ""
                        anchors.centerIn: parent
                        width: 400
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: ajustes.tituloSub
                        font.family: "Gloock"
                        font.pixelSize: 24
                        color: "white"
                    }
                    Pildora {
                        anchors.right: parent.right
                        anchors.rightMargin: 20
                        anchors.verticalCenter: parent.verticalCenter
                        tecla: "\"Esc\""
                        texto: ajustes.sub !== "" ? "Volver" : "Cerrar"
                        onActivar: ajustes.sub !== "" ? ajustes.volverDeSub() : ajustes.cerrar()
                    }
                }

                Flickable {
                    id: desplazable
                    x: 18
                    y: 18 + 54 + 8
                    width: parent.width - 36
                    height: parent.height - y - 20
                    clip: true
                    contentWidth: width
                    contentHeight: cuerpo.height + 22
                    boundsBehavior: Flickable.StopAtBounds
                    Behavior on contentY { NumberAnimation { duration: 160 } }

                    Item {
                        id: cuerpo
                        x: 8
                        y: 8
                        width: desplazable.width - 16
                        height: contenidoPanel.item ? contenidoPanel.item.height : 0
                        opacity: 1
                        Behavior on opacity { NumberAnimation { duration: 160 } }
                        // Entrada del subpanel: crece desde la fila (320 ms, curva de entrada)
                        transformOrigin: Item.Top
                        NumberAnimation on scale { id: entradaSub; running: false; from: 0.92; to: 1; duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: ajustes.curvaEntrada }

                        Loader {
                            id: contenidoPanel
                            width: parent.width
                            source: ajustes.tarjetaActual && ajustes.tarjetaActual.panel ? ajustes.tarjetaActual.panel : "Pronto.qml"
                        }
                    }
                }
            }

            // Lista desplegable abierta (ficha § 4)
            Rectangle {
                id: menu
                visible: false
                width: 280
                height: Math.min(300, columnaMenu.implicitHeight + 16)
                radius: 22
                color: "#2a2430"
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.14)
                z: 10
                onVisibleChanged: if (visible) { aparecer.restart() }
                NumberAnimation on opacity { id: aparecer; running: false; from: 0; to: 1; duration: 200 }
                Flickable {
                    anchors.fill: parent
                    anchors.margins: 8
                    contentHeight: columnaMenu.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    Column {
                        id: columnaMenu
                        width: parent.width
                        spacing: 2
                        Repeater {
                            model: ajustes.menuOpciones
                            delegate: Rectangle {
                                id: opcionMenu
                                required property var modelData
                                required property int index
                                readonly property bool encendida: zonaOpcion.containsMouse || ajustes.menuFoco === index
                                width: columnaMenu.width
                                height: 42
                                radius: 21
                                color: encendida ? "#3c3448" : "transparent"
                                Row {
                                    x: 16
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 10
                                    Icono {
                                        anchors.verticalCenter: parent.verticalCenter
                                        camino: Iconos.check
                                        lado: 18
                                        trazo: 2.4
                                        tinta: ajustes.lily
                                        opacity: opcionMenu.modelData.valor === ajustes.menuActual ? 1 : 0
                                    }
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: opcionMenu.modelData.texto
                                        font.family: "Montserrat"
                                        font.pixelSize: 15
                                        font.weight: Font.DemiBold
                                        color: "white"
                                    }
                                }
                                Text {
                                    visible: !!opcionMenu.modelData.nota
                                    anchors.right: parent.right
                                    anchors.rightMargin: 16
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: opcionMenu.modelData.nota || ""
                                    font.family: "Montserrat"
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: Qt.rgba(1, 1, 1, 0.6)
                                }
                                MouseArea {
                                    id: zonaOpcion
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: ajustes.elegirDelMenu(opcionMenu.index)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
