/*
 * Borealis OS · Ajustes v2.1 (ficha os-ajustes v2.1; el prototipo manda).
 * 🆕 v2.1: Ajustes es una ventana más de Borealis (se mueve, se acomoda, se maximiza, se minimiza a la
 * Barra). El marco no le pone barra de título: Ajustes dibuja una igual (44; Compacto 36) con el icono,
 * "Ajustes" en Montserrat 13/600, "Busca un ajuste" al centro y la píldora de controles. Mi perfil es la
 * primera tarjeta; columna 300 + 32 + panel hasta 880 en un bloque centrado (revisión del 2026-11-29).
 * Fondo al 92 % con desenfoque detrás. Columna de 12 tarjetas (se desplaza si no cabe) y panel.
 * Tamaño al abrir: 90 % del ancho libre; mínimo 960 × 560 (si no cabe, abre maximizada); recuerda su tamaño.
 */
import QtQuick
import "iconos.js" as Iconos
import org.kde.kirigami as Kirigami

Window {
    id: ventana
    title: "Ajustes"
    color: "transparent"
    minimumWidth: 960
    minimumHeight: 560

    // Tamaño al abrir: el que tenía, o 90 % del ancho libre con la proporción del prototipo (1152 × 608)
    readonly property int libreAncho: Screen.desktopAvailableWidth
    readonly property int libreAlto: Screen.desktopAvailableHeight
    Component.onCompleted: {
        const w = parseInt(sistema.leer("borealis-ajustesrc", "Ventana", "ancho", "0"))
        const h = parseInt(sistema.leer("borealis-ajustesrc", "Ventana", "alto", "0"))
        const maxi = sistema.leer("borealis-ajustesrc", "Ventana", "maximizada", "false") === "true"
        if (libreAncho < 960 || libreAlto < 560 || maxi) {
            width = Math.max(960, Math.round(libreAncho * 0.9))
            height = Math.max(560, Math.round(libreAlto * 0.8))
            showMaximized()
            return
        }
        width = w >= 960 ? Math.min(w, libreAncho) : Math.max(960, Math.round(libreAncho * 0.9))
        height = h >= 560 ? Math.min(h, libreAlto) : Math.max(560, Math.min(Math.round(libreAlto * 0.86), Math.round(width * 608 / 1152)))
        show()
    }
    // Recuerda su tamaño al cerrar
    onClosing: {
        const maxi = visibility === Window.Maximized
        sistema.escribir("borealis-ajustesrc", "Ventana", "maximizada", maxi ? "true" : "false")
        if (!maxi) {
            sistema.escribir("borealis-ajustesrc", "Ventana", "ancho", String(width))
            sistema.escribir("borealis-ajustesrc", "Ventana", "alto", String(height))
        }
    }

    Item {
        id: ajustes
        anchors.fill: parent
        focus: true

        readonly property var curvaEntrada: [0.22, 1, 0.36, 1, 1, 1]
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

        property string seccion: "conexiones"         // la tarjeta elegida (o "perfil")
        property string sub: ""                       // subpanel abierto
        property string tituloSub: ""
        property var filaOrigen: null                 // fila desde la que se abrió el subpanel
        property string region: "columna"             // dónde está el teclado: columna o panel
        property var filaActual: null                 // la fila con el foco del teclado en el panel

        readonly property var tarjetaActual: tarjetas.find(t => t.id === seccion) || null
        readonly property string subtituloPanel: seccion === "perfil" ? "Tu nombre, tu avatar y cómo entras" : (tarjetaActual ? tarjetaActual.sub : "")
        property bool porTeclado: false               // el último gesto fue del teclado (el aro de la columna)
        property var filaDestello: null               // fila a la que se llegó desde la búsqueda (brillo del aro)

        // Barra de título de 44 (Compacto 36), igual que el marco de las ventanas
        readonly property bool compacto: sistema.leer("borealis-ventanasrc", "Marco", "compacto", "false") === "true"
        readonly property int altoBarra: compacto ? 36 : 44
        // Distribución según el espacio (ficha § 3): columna 300 + 32 + panel hasta 880, en bloque centrado
        readonly property bool ancha: width >= 1400
        readonly property int margen: ancha ? 32 : 24
        readonly property int arriba: altoBarra + (ancha ? 32 : 16)
        readonly property int anchoPanel: Math.max(320, Math.min(880, width - 2 * margen - 300 - 32))
        readonly property int xBloque: Math.max(margen, Math.round((width - (300 + 32 + anchoPanel)) / 2))

        Component.onCompleted: {
            if (sistema.panelInicial)
                seleccionar(sistema.panelInicial)
        }
        Connections {
            target: sistema
            // Abrir Ajustes con la ventana ya abierta: la trae al frente (en el panel pedido)
            function onPedido(panel) {
                if (panel)
                    ajustes.seleccionar(panel)
                if (ventana.visibility === Window.Minimized)
                    ventana.showNormal()
                ventana.raise()
                ventana.requestActivate()
            }
        }
        // "Abrir herramientas avanzadas": los Ajustes de KDE
        function herramientasAvanzadas(modulo) {
            sistema.ejecutar("systemsettings", modulo ? [modulo] : [])
        }

        // --- Elegir tarjeta, subpanel y fila ------------------------------------------------------
        function seleccionar(id) {
            if (id !== "perfil" && !tarjetas.find(t => t.id === id))
                return
            busqueda.cerrar()
            if (seccion === id && sub === "")
                return
            cerrarMenu()
            sub = ""
            filaActual = null
            cambio.siguiente = id
            cambio.restart()
            columna.verTarjeta(id)
        }
        // Cambio de panel: se apaga 110 ms y vuelve con el nuevo (160 ms)
        Timer {
            id: cambio
            property string siguiente: ""
            interval: 110
            onTriggered: {
                ajustes.seccion = siguiente
                desplazable.contentY = 0
                cuerpo.opacity = 1
            }
            onRunningChanged: if (running) cuerpo.opacity = 0
        }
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
            busqueda.cerrar()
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
        // Resultado de la búsqueda: abre la tarjeta, lleva la fila a la vista, le da el foco y un brillo
        function irAResultado(r) {
            busqueda.cerrar(true)
            region = "panel"
            seleccionar(r.seccion)
            if (!r.fila)
                return
            buscarFila.titulo = r.fila
            buscarFila.restart()
        }
        Timer {
            id: buscarFila
            property string titulo: ""
            interval: 260
            onTriggered: {
                const f = ajustes.filasDelPanel().find(x => x.titulo === titulo)
                if (!f)
                    return
                ajustes.enfocarFila(f)
                ajustes.filaDestello = null
                ajustes.filaDestello = f
            }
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
            const p = desde.mapToItem(ajustes, desde.width, desde.height)
            menu.x = Math.max(panel.x + 16, p.x - menu.width - 20)
            menu.y = Math.max(16, Math.min(ajustes.height - menu.height - 16, p.y - 6))
            menu.visible = true
        }
        function cerrarMenu() { menu.visible = false }
        function elegirDelMenu(i) {
            const o = menuOpciones[i]
            cerrarMenu()
            if (o && menuElegir)
                menuElegir(o.valor)
        }

        // --- Teclado (ficha § 7). 🆕 "Esc" en la columna ya no cierra (es una ventana) -------------
        Keys.onPressed: (e) => {
            porTeclado = true
            if (e.key === Qt.Key_F && (e.modifiers & Qt.ControlModifier)) {
                busqueda.enfocar("")
                e.accepted = true
                return
            }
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
                else if (e.text && e.text.trim() !== "" && !(e.modifiers & (Qt.ControlModifier | Qt.AltModifier))) busqueda.enfocar(e.text)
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

        // --- La ventana: fondo al 92 % con desenfoque detrás (lo pone KWin); maximizada, 97 % -----
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, ventana.visibility === Window.Maximized ? 0.97 : 0.92)
        }
        // El ratón vuelve a mandar: el aro de la columna sale solo con el teclado o el ratón encima
        HoverHandler { onPointChanged: ajustes.porTeclado = false }
        // Clic fuera de todo: cierra la lista desplegable y los resultados de búsqueda
        MouseArea { anchors.fill: parent; onClicked: { ajustes.cerrarMenu(); busqueda.cerrar() } }

        // --- Barra de título (44; Compacto 36), igual a la del marco de las ventanas ------------
        // Icono de Ajustes (22) + "Ajustes" Montserrat 13/600 a 14 · búsqueda al centro · píldora a 10.
        // El resto se arrastra para mover la ventana; doble clic maximiza o restaura.
        Item {
            id: barraTitulo
            width: parent.width
            height: ajustes.altoBarra
            DragHandler {
                target: null
                onActiveChanged: if (active) ventana.startSystemMove()
            }
            TapHandler {
                onDoubleTapped: ventana.visibility === Window.Maximized ? ventana.showNormal() : ventana.showMaximized()
            }
            Row {
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10
                opacity: ventana.active ? 1 : 0.5
                Kirigami.Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 22
                    height: 22
                    source: "preferences-system"
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Ajustes"
                    font.family: "Montserrat"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: "white"
                }
            }
            Busqueda {
                id: busqueda
                anchors.centerIn: parent
                width: Math.max(240, Math.min(420, ventana.width * 0.3))
                height: ajustes.compacto ? 28 : 32
                opacity: ventana.active ? 1 : 0.5
            }
            ControlesVentana {
                id: controles
                ventana: ventana
                compacto: ajustes.compacto
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                onEtiqueta: (texto, desde) => {
                    etiquetaControl.texto = texto
                    const p = desde.mapToItem(ajustes, desde.width / 2, desde.height)
                    etiquetaControl.x = Math.min(ajustes.width - etiquetaControl.width - 8, p.x - etiquetaControl.width / 2)
                    etiquetaControl.y = p.y + 8
                    etiquetaControl.visible = true
                }
                onSinEtiqueta: etiquetaControl.visible = false
            }
        }

        // --- Columna (300, con 8 de aire adentro): Mi perfil arriba y las 12 tarjetas ------------
        // Lo elegido: su color al 16 % y texto en su color, sin aro. El aro: ratón encima o teclado.
        Flickable {
            id: columna
            x: ajustes.xBloque - 8
            y: ajustes.arriba - 8
            width: 300 + 16
            height: parent.height - y - ajustes.margen + 8
            contentHeight: listaTarjetas.height + 16
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            NumberAnimation { id: suave; target: columna; property: "contentY"; duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: ajustes.curvaEntrada }
            function irA(y) { suave.stop(); suave.to = Math.max(0, Math.min(contentHeight - height, y)); suave.start() }
            // La tarjeta con el foco siempre queda a la vista
            function verTarjeta(id) {
                for (let i = 0; i < listaTarjetas.children.length; i++) {
                    const h = listaTarjetas.children[i]
                    if (h.idTarjeta !== id)
                        continue
                    const y = h.y + 8
                    const alto = h.height
                    if (y < contentY + 8)
                        irA(y - 16)
                    else if (y + alto + 8 > contentY + height)
                        irA(y + alto + 16 - height)
                    return
                }
            }

            Column {
                id: listaTarjetas
                x: 8
                y: 8
                width: 300
                spacing: 12

                // Mi perfil: tarjeta de 52, radio 18, avatar 36, nombre 15/600 y "Mi perfil" 12/500
                Rectangle {
                    id: perfil
                    readonly property string idTarjeta: "perfil"
                    readonly property bool elegido: ajustes.seccion === "perfil"
                    readonly property bool aro: zonaPerfil.containsMouse || (elegido && ajustes.porTeclado && ajustes.region === "columna")
                    width: 300
                    height: 52
                    radius: 18
                    color: elegido ? Qt.rgba(183 / 255, 156 / 255, 254 / 255, 0.16) : (zonaPerfil.containsMouse ? Qt.rgba(1, 1, 1, 0.06) : "transparent")
                    Accessible.role: Accessible.Button
                    Accessible.name: "Mi perfil, " + sistema.nombre
                    Aro { visible: perfil.aro; radio: 18 }
                    Row {
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 12
                        Avatar { lado: 36; anchors.verticalCenter: parent.verticalCenter }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1
                            Text {
                                text: sistema.nombre
                                font.family: "Montserrat"
                                font.pixelSize: 15
                                font.weight: Font.DemiBold
                                color: perfil.elegido ? ajustes.lily : "white"
                            }
                            Text {
                                text: "Mi perfil"
                                font.family: "Montserrat"
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: Qt.rgba(1, 1, 1, 0.6)
                            }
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

                Repeater {
                    model: ajustes.tarjetas
                    delegate: Column {
                        id: hueco
                        required property var modelData
                        required property int index
                        readonly property string idTarjeta: modelData.id
                        width: 300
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
                            readonly property bool aro: zonaTarjeta.containsMouse || (elegida && ajustes.porTeclado && ajustes.region === "columna")
                            width: 300
                            height: 36
                            radius: 14
                            color: elegida ? Qt.rgba(hueco.modelData.tinta.r, hueco.modelData.tinta.g, hueco.modelData.tinta.b, 0.16)
                                           : (zonaTarjeta.containsMouse ? Qt.rgba(1, 1, 1, 0.06) : "transparent")
                            Accessible.role: Accessible.Button
                            Accessible.name: "Ajustes. " + hueco.modelData.titulo + ", " + (hueco.index + 1) + " de 12."
                            Aro { visible: tarjeta.aro; radio: 14 }
                            Row {
                                x: 16
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 12
                                Icono {
                                    anchors.verticalCenter: parent.verticalCenter
                                    camino: Iconos.tarjetas[hueco.modelData.icono]
                                    relleno: hueco.modelData.id === "apoya"
                                    tinta: tarjeta.elegida ? hueco.modelData.tinta : "white"
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: hueco.modelData.titulo
                                    font.family: "Montserrat"
                                    font.pixelSize: 15
                                    font.weight: tarjeta.elegida ? Font.Bold : Font.DemiBold
                                    color: tarjeta.elegida ? hueco.modelData.tinta : "white"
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
        }
        // Degradados de 28 px: avisan que hay más arriba o abajo (sin barra de desplazamiento)
        Rectangle {
            x: columna.x
            y: columna.y
            width: columna.width
            height: 28
            visible: columna.contentY > 2
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.95) }
                GradientStop { position: 1; color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0) }
            }
        }
        Rectangle {
            x: columna.x
            y: columna.y + columna.height - 28
            width: columna.width
            height: 28
            visible: columna.contentY + columna.height < columna.contentHeight - 2
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0) }
                GradientStop { position: 1; color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.95) }
            }
        }

        // --- Panel: 32 a la derecha de la columna, hasta 880; alto según su contenido (mín. 420),
        // hasta el margen de abajo. Blanco 4 %, sin borde ni sombra.
        Rectangle {
            id: panel
            x: ajustes.xBloque + 300 + 32
            y: ajustes.arriba
            width: ajustes.anchoPanel
            height: Math.max(420, Math.min(parent.height - y - ajustes.margen, desplazable.y + cuerpo.height + 22 + 14))
            radius: 22
            color: Qt.rgba(1, 1, 1, 0.04)

            // Cabecera del panel: título Montserrat 700, 24 + subtítulo 14/500 (blanco 70 %);
            // en un subpanel, "Volver" y el título 700, 19 centrado
            Item {
                id: cabeceraPanel
                x: 18
                y: 14
                width: parent.width - 36
                height: 62
                Column {
                    visible: ajustes.sub === ""
                    x: 20
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    Text {
                        text: ajustes.seccion === "perfil" ? "Mi perfil" : (ajustes.tarjetaActual && ajustes.seccion !== "apoya" ? ajustes.tarjetaActual.titulo : "")
                        font.family: "Montserrat"
                        font.pixelSize: 24
                        font.weight: Font.Bold
                        color: "white"
                    }
                    Text {
                        visible: ajustes.seccion !== "apoya"
                        text: ajustes.subtituloPanel
                        font.family: "Montserrat"
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        color: Qt.rgba(1, 1, 1, 0.7)
                    }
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
                    width: Math.min(400, parent.width - 240)
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: ajustes.tituloSub
                    font.family: "Montserrat"
                    font.pixelSize: 19
                    font.weight: Font.Bold
                    color: "white"
                }
            }

            Flickable {
                id: desplazable
                x: 18
                y: 14 + 62 + 6
                width: parent.width - 36
                height: parent.height - y - 14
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

        // Resultados de "Busca un ajuste" (a 8 del campo; radio 22, #2A2430, hasta 6 en píldoras de 44)
        Rectangle {
            id: resultados
            visible: busqueda.abierta
            z: 15
            // El campo está centrado en la barra de título: la lista también
            x: Math.round((ajustes.width - width) / 2)
            y: barraTitulo.height + 8
            width: Math.max(busqueda.width, 380)
            height: columnaResultados.implicitHeight + 16
            radius: 22
            color: "#2a2430"
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)
            Column {
                id: columnaResultados
                x: 8
                y: 8
                width: parent.width - 16
                spacing: 2
                Text {
                    visible: busqueda.lista.length === 0
                    width: parent.width
                    height: 44
                    leftPadding: 16
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: "No encontramos «" + busqueda.texto + "». Prueba con otra palabra."
                    font.family: "Montserrat"
                    font.pixelSize: 14
                    font.weight: Font.Medium
                    color: Qt.rgba(1, 1, 1, 0.74)
                }
                Repeater {
                    model: busqueda.lista
                    delegate: Rectangle {
                        id: resultado
                        required property var modelData
                        required property int index
                        readonly property bool encendido: zonaResultado.containsMouse || busqueda.foco === index
                        width: columnaResultados.width
                        height: 44
                        radius: 22
                        color: encendido ? "#3c3448" : "transparent"
                        Row {
                            x: 16
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 10
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: resultado.modelData.nombre
                                font.family: "Montserrat"
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                                color: "white"
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: resultado.modelData.ruta
                                font.family: "Montserrat"
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: Qt.rgba(1, 1, 1, 0.6)
                            }
                        }
                        MouseArea {
                            id: zonaResultado
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ajustes.irAResultado(resultado.modelData)
                        }
                    }
                }
            }
        }

        // Clic afuera de la lista desplegable o de los resultados: se cierran (capa invisible detrás)
        MouseArea {
            visible: menu.visible || busqueda.abierta
            anchors.fill: parent
            z: 9
            hoverEnabled: true          // con la lista abierta, el ratón encima solo vale en la lista
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPressed: (m) => {
                // Un clic dentro del propio campo de búsqueda sigue siendo del campo
                const p = busqueda.mapToItem(ajustes, 0, 0)
                if (!menu.visible && m.x >= p.x && m.x <= p.x + busqueda.width && m.y >= p.y && m.y <= p.y + busqueda.height) {
                    m.accepted = false
                    return
                }
                ajustes.cerrarMenu()
                busqueda.cerrar()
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
            onVisibleChanged: if (visible) aparecer.restart()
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

        // Etiqueta emergente Borealis de los controles de la ventana (debajo del botón)
        Rectangle {
            id: etiquetaControl
            property string texto: ""
            visible: false
            z: 20
            width: textoEtiqueta.implicitWidth + 30
            height: textoEtiqueta.implicitHeight + 16
            radius: height / 2
            color: "#2a2430"
            border.width: 1
            border.color: Qt.rgba(183 / 255, 156 / 255, 254 / 255, 0.65)
            Text {
                id: textoEtiqueta
                anchors.centerIn: parent
                text: etiquetaControl.texto
                font.family: "Montserrat"
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: "white"
            }
        }
    }
}
