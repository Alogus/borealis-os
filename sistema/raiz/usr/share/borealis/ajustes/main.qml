/*
 * Borealis OS · Ajustes v2.1 (ficha os-ajustes v2.1; el prototipo manda).
 * 🆕 v2.1: Ajustes es una ventana más de Borealis (se mueve, se acomoda, se maximiza, se minimiza a la
 * Barra). v3.1: cabecera Borealis compartida (48) con "Busca un ajuste" al centro. Ficha v3: "Busca un
 * ajuste" arriba de la columna, encima de Mi perfil; el panel empieza a su altura. Mi perfil es la
 * primera tarjeta; columna 300 + 32 + panel hasta 880 en un bloque centrado (revisión del 2026-11-29).
 * Fondo al 92 % con desenfoque detrás. Columna de 12 tarjetas (se desplaza si no cabe) y panel.
 * Tamaño al abrir: 90 % del ancho libre; mínimo 960 × 560 (si no cabe, abre maximizada); recuerda su tamaño.
 */
import QtQuick
import QtQuick.Controls.Basic as C
import Borealis.Texto
import org.kde.kirigami as Kirigami
import "iconos.js" as Iconos
import "../comun"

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
            { id: "conexiones", titulo: "Conexiones", sub: "Wi-Fi, Bluetooth y red", tinta: lily, icono: "conexiones", panel: "paneles/Conexiones.qml" },
            { id: "apariencia", titulo: "Apariencia", sub: "Fondos, sonidos y efectos", tinta: peach, icono: "apariencia", panel: "paneles/Apariencia.qml" },
            { id: "escritorio-y-barra", titulo: "Escritorio y Barra", sub: "Barra, Aura, ventanas y widgets", tinta: melon, icono: "escritorio", panel: "paneles/EscritorioBarra.qml" },
            { id: "pantalla-y-sonido", titulo: "Pantalla y sonido", sub: "Brillo, volumen y pantallas", tinta: lily, icono: "pantalla", panel: "paneles/PantallaSonido.qml" },
            { id: "energia", titulo: "Energía", sub: "Batería y suspensión", tinta: peach, icono: "energia", panel: "" },
            { id: "dispositivos", titulo: "Dispositivos", sub: "Teclado, ratón, táctil e impresoras", tinta: melon, icono: "dispositivos", panel: "" },
            { id: "apps", titulo: "Apps", sub: "Instaladas, predeterminadas y avisos", tinta: lily, icono: "apps", panel: "" },
            { id: "cuentas", titulo: "Cuentas", sub: "Personas en este PC e invitado", tinta: peach, icono: "cuentas", panel: "" },
            { id: "privacidad", titulo: "Privacidad y seguridad", sub: "Permisos, bloqueo y cifrado", tinta: melon, icono: "privacidad", panel: "" },
            { id: "accesibilidad", titulo: "Accesibilidad", sub: "Ver, oír y moverse", tinta: lily, icono: "accesibilidad", panel: "paneles/Accesibilidad.qml" },
            { id: "sistema", titulo: "Sistema", sub: "Idioma, hora y actualizaciones", tinta: peach, icono: "sistema", panel: "paneles/Sistema.qml" },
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

        // Distribución según el espacio (ficha § 3): columna 300 + 32 + panel hasta 880, en bloque centrado
        readonly property bool ancha: width >= 1400
        readonly property int margen: ancha ? 32 : 24
        // El bloque empieza a 16 (ventana de menos de 1400) o 32 de la cabecera Borealis (v3.1 § 0.1)
        readonly property int arriba: cabecera.height + (ancha ? 32 : 16)
        readonly property int anchoPanel: Math.max(320, Math.min(880, width - 2 * margen - 300 - 32))
        readonly property int xBloque: Math.max(margen, Math.round((width - (300 + 32 + anchoPanel)) / 2))

        // "fondo:<ruta>" (desde Archivos, botón Ajustar de Aura): Apariencia con la vista previa de esa imagen
        property string pedidoFondo: ""
        function pedir(panel) {
            if (panel.startsWith("fondo:")) {
                pedidoFondo = ""
                pedidoFondo = panel.substring(6)
                seleccionar("apariencia")
            } else {
                seleccionar(panel)
            }
        }
        Component.onCompleted: {
            if (sistema.panelInicial)
                pedir(sistema.panelInicial)
        }
        Connections {
            target: sistema
            // Abrir Ajustes con la ventana ya abierta: la trae al frente (en el panel pedido)
            function onPedido(panel) {
                if (panel)
                    ajustes.pedir(panel)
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
            volverA = null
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
        // Un subpanel dentro de otro (la vista previa de "Tu imagen" dentro de los fondos) pone aquí a
        // dónde vuelve "Volver"/"Esc"
        property var volverA: null
        function volverDeSub() {
            if (volverA) {
                const v = volverA
                volverA = null
                v()
                return
            }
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
            menuDesde = desde
            // Anclado al botón: si la ventana cambia de tamaño o el panel se desplaza, el menú lo sigue
            menu.x = Qt.binding(() => posicionMenu().x)
            menu.y = Qt.binding(() => posicionMenu().y)
            menu.visible = true
        }
        function cerrarMenu() { menu.visible = false }
        property Item menuDesde: null
        // Dónde va el menú. Lee el tamaño de la ventana, la posición del panel y el desplazamiento para
        // recalcularse cuando cambian. El ancho de las mezclas se calcula (los círculos todavía no existen
        // al abrir): 36 cada uno, 12 entre ellos y 16 a cada lado. Siempre dentro del panel.
        function posicionMenu() {
            const d = menuDesde
            if (!d)
                return { x: 0, y: 0 }
            void (ajustes.width + ajustes.height + panel.x + panel.y + panel.width + d.width + d.height + d.x + d.y)
            void (desplazable.contentY)
            const p = d.mapToItem(ajustes, d.width, d.height)
            const n = menuOpciones.length
            const ancho = menuMezclas ? n * 36 + (n - 1) * 12 + 32 : 280
            const minX = panel.x + 16
            const maxX = Math.min(panel.x + panel.width, ajustes.width) - ancho - 16
            // Mezclas: debajo del botón, con su borde derecho alineado al del botón; listas: a su izquierda
            return { x: Math.max(minX, Math.min(maxX, menuMezclas ? p.x - ancho : p.x - ancho - 20)),
                     y: Math.max(16, Math.min(ajustes.height - menu.height - 16, p.y - 6 + (menuMezclas ? 12 : 0))) }
        }
        // Menú de mezclas (color de énfasis): 6 círculos en fila en vez de una lista
        readonly property bool menuMezclas: menuOpciones.length > 0 && !!menuOpciones[0].mezcla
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
                else if (e.key === Qt.Key_Down || (menuMezclas && e.key === Qt.Key_Right)) menuFoco = Math.min(menuOpciones.length - 1, menuFoco + 1)
                else if (e.key === Qt.Key_Up || (menuMezclas && e.key === Qt.Key_Left)) menuFoco = Math.max(0, menuFoco - 1)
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
            // Las cuadrículas (miniaturas de un subpanel) mueven "Arriba"/"Abajo" por columna
            if (e.key === Qt.Key_Down) { if (!(f && f.abajo && f.abajo())) moverEnPanel(1) }
            else if (e.key === Qt.Key_Up) { if (!(f && f.arriba && f.arriba())) moverEnPanel(-1) }
            else if (e.key === Qt.Key_Left) {
                if (!(f && f.izquierda())) {
                    if (sub !== "") volverDeSub()
                    else { region = "columna"; filaActual = null }
                }
            } else if (e.key === Qt.Key_Right) {
                if (f) f.derecha()
            } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                if (f) f.activar()
            } else if (e.key === Qt.Key_Delete) {
                if (f && f.suprimir) f.suprimir()
            } else if (e.key === Qt.Key_Escape) {
                if (sub !== "") volverDeSub()
                else { region = "columna"; filaActual = null }
            } else return
            e.accepted = true
        }

        // --- El fondo de la ventana (ficha v3 § 3) ---------------------------------------------------
        Rectangle {
            anchors.fill: parent
            // Con desenfoque 92 %; maximizada 97 %; sin desenfoque 100 % (nunca se ve nada detrás)
            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, !sistema.hayDesenfoque ? 1 : ventana.visibility === Window.Maximized ? 0.97 : 0.92)
        }
        // El ratón vuelve a mandar: el aro de la columna sale solo con el teclado o el ratón encima
        HoverHandler { onPointChanged: ajustes.porTeclado = false }
        // Clic fuera de todo: cierra la lista desplegable y los resultados de búsqueda
        MouseArea { anchors.fill: parent; onClicked: { ajustes.cerrarMenu(); busqueda.cerrar() } }

        // --- Cabecera Borealis (48, Compacto 40; os-cabecera-borealis v1.1, Ajustes v3.1 § 0.1) -------
        // Izquierda: icono (22) + "Ajustes" en Montserrat 13/600. Centro de la ventana: "Busca un ajuste"
        // (30 %, entre 240 y 420; alto 36, Compacto 32). Derecha: la píldora.
        Cabecera {
            id: cabecera
            z: 10
            ventana: ventana
            onPedirMenu: (lista, x, y) => { const p = menuVentana.parent.mapFromItem(null, x, y); menuVentana.abrir(lista, p.x, p.y) }
            anchoCentro: Math.max(240, Math.min(420, Math.round(ventana.width * 0.3)))
            izquierda: [
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10
                    Kirigami.Icon {
                        width: 22
                        height: 22
                        anchors.verticalCenter: parent.verticalCenter
                        source: "borealis-ajustes"
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Ajustes"
                        font.family: "Montserrat"
                        font.pixelSize: 13
                        font.weight: Grosor.boton
                        color: "white"
                    }
                }
            ]
            centro: [
                Busqueda {
                    id: busqueda
                    width: parent.width
                    height: cabecera.compacto ? 32 : 36
                    anchors.verticalCenter: parent.verticalCenter
                }
            ]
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
                    readonly property color tinta: Tema.deSeccion(ajustes.lily, Tema.mezcla)
                    color: elegido ? Qt.rgba(tinta.r, tinta.g, tinta.b, 0.16) : (zonaPerfil.containsMouse ? Qt.rgba(1, 1, 1, 0.06) : "transparent")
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
                                font.weight: Grosor.contenido
                                color: perfil.elegido ? perfil.tinta : "white"
                            }
                            Text {
                                text: "Mi perfil"
                                font.family: "Montserrat"
                                font.pixelSize: 12
                                font.weight: Grosor.contenido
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
                            color: elegida ? Qt.rgba(Tema.deSeccion(hueco.modelData.tinta, Tema.mezcla).r, Tema.deSeccion(hueco.modelData.tinta, Tema.mezcla).g, Tema.deSeccion(hueco.modelData.tinta, Tema.mezcla).b, 0.16)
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
                                    tinta: tarjeta.elegida ? Tema.deSeccion(hueco.modelData.tinta, Tema.mezcla) : "white"
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: hueco.modelData.titulo
                                    font.family: "Montserrat"
                                    font.pixelSize: 15
                                    font.weight: Grosor.contenido
                                    color: tarjeta.elegida ? Tema.deSeccion(hueco.modelData.tinta, Tema.mezcla) : "white"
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
                        font.weight: Grosor.titulo
                        color: "white"
                    }
                    Text {
                        visible: ajustes.seccion !== "apoya"
                        text: ajustes.subtituloPanel
                        font.family: "Montserrat"
                        font.pixelSize: 14
                        font.weight: Grosor.contenido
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
                    font.weight: Grosor.titulo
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
                // Barra de desplazamiento (pedido de Andrés: que se entienda que hay más abajo), en el
                // margen derecho del panel, fuera del contenido
                C.ScrollBar.vertical: Desplazador {
                    parent: desplazable.parent
                    x: desplazable.x + desplazable.width + 3
                    y: desplazable.y
                    height: desplazable.height
                }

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
            // A 8 debajo del campo (en la cabecera, centrado en la ventana) y de su ancho
            x: Math.round((ajustes.width - busqueda.width) / 2)
            y: Math.round((cabecera.height + busqueda.height) / 2) + 8
            width: busqueda.width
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
                    font.weight: Grosor.contenido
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
                                font.weight: Grosor.contenido
                                color: "white"
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: resultado.modelData.ruta
                                font.family: "Montserrat"
                                font.pixelSize: 12
                                font.weight: Grosor.contenido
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
            width: ajustes.menuMezclas ? ajustes.menuOpciones.length * 36 + (ajustes.menuOpciones.length - 1) * 12 + 32 : 280
            height: ajustes.menuMezclas ? 36 + 32 : Math.min(300, columnaMenu.implicitHeight + 16)
            radius: 22
            color: "#2a2430"
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)
            z: 10
            onVisibleChanged: if (visible) aparecer.restart()
            NumberAnimation on opacity { id: aparecer; running: false; from: 0; to: 1; duration: 200 }
            // Mezclas (parche de color de énfasis § 6): círculos de 36 con su degradado a 135°, check en Night
            // en la elegida; al pasar el ratón o con el foco, el aro y una etiqueta con el nombre (borde en
            // el color base de esa mezcla)
            Row {
                id: filaMezclas
                visible: ajustes.menuMezclas
                anchors.centerIn: parent
                spacing: 12
                Repeater {
                    model: ajustes.menuMezclas ? ajustes.menuOpciones : []
                    delegate: Item {
                        id: circulo
                        required property var modelData
                        required property int index
                        readonly property var m: modelData.mezcla
                        readonly property bool encendido: zonaCirculo.containsMouse || ajustes.menuFoco === index
                        width: 36
                        height: 36
                        Accessible.role: Accessible.RadioButton
                        Accessible.name: m.nombre
                        Rectangle {
                            anchors.centerIn: parent
                            width: 36
                            height: 36
                            radius: 18
                            rotation: 45                          // degradado a 135°
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: circulo.m.uno }
                                GradientStop { position: 0.55; color: circulo.m.medio }
                                GradientStop { position: 1; color: circulo.m.dos }
                            }
                        }
                        Icono {
                            anchors.centerIn: parent
                            visible: circulo.modelData.valor === ajustes.menuActual
                            camino: Iconos.check
                            lado: 18
                            trazo: 2.6
                            tinta: "#171519"
                        }
                        // Aro de hover y foco alrededor del círculo
                        Rectangle {
                            visible: circulo.encendido
                            anchors.centerIn: parent
                            width: 44
                            height: 44
                            radius: 22
                            color: "transparent"
                            border.width: 2
                            border.color: "white"
                        }
                        // Etiqueta con el nombre: solo con el ratón encima (o al moverse con el teclado)
                        Rectangle {
                            visible: zonaCirculo.containsMouse || (ajustes.porTeclado && ajustes.menuFoco === circulo.index)
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: -height - 14
                            width: nombreMezcla.implicitWidth + 24
                            height: 28
                            radius: 14
                            color: "#2a2430"
                            border.width: 1
                            border.color: Qt.rgba(circulo.m.base.r, circulo.m.base.g, circulo.m.base.b, 0.65)
                            Text {
                                id: nombreMezcla
                                anchors.centerIn: parent
                                text: circulo.m.nombre
                                font.family: "Montserrat"
                                font.pixelSize: 13
                                font.weight: Grosor.boton
                                color: "white"
                            }
                        }
                        MouseArea {
                            id: zonaCirculo
                            anchors.fill: parent
                            anchors.margins: -4
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ajustes.elegirDelMenu(circulo.index)
                        }
                    }
                }
            }
            Flickable {
                visible: !ajustes.menuMezclas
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
                                    tinta: Tema.base
                                    opacity: opcionMenu.modelData.valor === ajustes.menuActual ? 1 : 0
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: opcionMenu.modelData.texto
                                    font.family: "Montserrat"
                                    font.pixelSize: 15
                                    font.weight: Grosor.contenido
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
                                font.weight: Grosor.contenido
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

    // Menú de la ventana (clic derecho en la cabecera): el mismo menú de Archivos
    Menu {
        id: menuVentana
    }
}
