/*
 * Borealis OS · Todas las apps, entrega 1 (docs/fichas/os-todas-las-apps.md v2; el prototipo
 * docs/prototipos/todas/prototipo.html manda si algo no cuadra).
 * Enfoque: el fondo se desenfoca (14), crece a 1.04 y se oscurece (velo rgba(23,21,25,0.66)) en
 * 380 ms; el contenido sube 12 px (247 ms, 133 ms después). Se cierra en 260 ms.
 * Cabecera (y 28): título, búsqueda, "Apps ocultas", "Esc" · Cerrar. Cuadrícula de la A a la Z (y 104).
 */
import QtQuick
import Borealis.Texto
import QtQuick.Layouts
import QtQuick.Effects

Item {
    id: vista
    property var centro
    property bool abierto: false
    property string modo: "todas"             // "todas" · "ocultas" · "fijar" ("Tus apps a la mano")
    readonly property bool fijando: modo === "fijar"
    property bool teclado: false              // la pastilla "Esc" solo con el teclado
    readonly property string busqueda: modo !== "ocultas" ? campo.text.trim() : ""
    signal cerrada()

    // Búsqueda: archivos (índice local) mientras se escribe; "<n> resultados" al parar 500 ms
    onBusquedaChanged: {
        centro.buscarArchivos(busqueda)
        anunciar.restart()
    }
    Timer {
        id: anunciar
        interval: 500
        onTriggered: if (vista.busqueda) vista.centro.decir(resultados.lista.length + " resultados")
    }

    readonly property int columnas: centro.distribucion.columnas
    readonly property int ficha: centro.distribucion.ficha
    readonly property bool circular: centro.circular
    readonly property var curvaEntrada: [0.22, 1, 0.36, 1, 1, 1]
    readonly property var curvaSalida: [0.4, 0, 0.2, 1, 1, 1]

    function abrir(modoInicial) {
        fin.stop()
        modo = modoInicial || "todas"
        campo.text = ""
        teclado = false
        menu.visible = false
        abierto = true
        rejilla.currentIndex = 0
        rejilla.positionViewAtBeginning()
        rejilla.forceActiveFocus()
        centro.decir(fijando ? "Tus apps a la mano. Elige las apps que quieres tener en la Barra."
                             : "Todas las apps. Escribe para buscar.")
    }
    function cerrar() {
        if (!abierto)
            return
        abierto = false
        menu.visible = false
        fin.restart()
    }
    Timer { id: fin; interval: 260; onTriggered: vista.cerrada() }

    // --- Lo que se ve en la cuadrícula ---------------------------------------------------
    function sinTildes(t) { return t.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase() }
    readonly property var lista: {
        const ocultas = centro.ocultas
        if (modo === "ocultas")
            return centro.apps.filter(a => ocultas.includes(a.id))
        return centro.apps.filter(a => !ocultas.includes(a.id)).concat([{ tv: true, id: "modo-tv" }])
    }

    // --- Teclado ----------------------------------------------------------------------------
    Keys.onPressed: (e) => vista.tecla(e)
    function tecla(e) {
        teclado = true
        if (e.key === Qt.Key_Escape) {
            if (menu.visible)
                menu.visible = false
            else if (campo.text)
                campo.text = ""                 // primer "Esc": borra la búsqueda
            else if (modo !== "todas")
                modo = "todas"                  // "Esc" en apps ocultas o en el modo fijar: volver
            else
                cerrar()
            e.accepted = true
            return
        }
        // Escribir en cualquier momento va directo a la búsqueda (sin perder la primera letra)
        if (modo !== "ocultas" && e.text && e.text.length === 1 && e.text >= " " && !(e.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
            campo.text += e.text
            campo.forceActiveFocus()
            campo.cursorPosition = campo.text.length
            e.accepted = true
        }
    }

    // --- Menú de una app ------------------------------------------------------------------
    readonly property var dibujos: ({
        fijar: "M10 3h4a2 2 0 0 1 2 2v4a2 2 0 0 1-2 2h-4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zM12 13.5v4.2M9.8 15.6l2.2 2.2 2.2-2.2M5 21h14",
        quitar: "M10 3h4a2 2 0 0 1 2 2v4a2 2 0 0 1-2 2h-4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zM12 18v-4.4M9.8 15.8l2.2-2.2 2.2 2.2M5 21h14",
        ocultar: "M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12zM15 12a3 3 0 1 1-6 0 3 3 0 0 1 6 0zM4 4l16 16",
        mostrar: "M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12zM15 12a3 3 0 1 1-6 0 3 3 0 0 1 6 0z",
        permisos: "M12 3l7 2.8v5.4c0 4.4-2.9 8.1-7 9.8-4.1-1.7-7-5.4-7-9.8V5.8zM9 12.2l2.1 2.1 4-4",
        desinstalar: "M7 4h10a3 3 0 0 1 3 3v10a3 3 0 0 1-3 3H7a3 3 0 0 1-3-3V7a3 3 0 0 1 3-3zM8.5 12h7"
    })
    function abrirMenu(app, celda) {
        if (!app || app.tv)
            return
        const o = []
        if (modo === "ocultas") {
            o.push({ accion: "mostrar", texto: "Mostrar", icono: [{ d: dibujos.mostrar }] })
        } else {
            const fijada = centro.estaFijada(app)
            o.push(fijada ? { accion: "quitar", texto: "Quitar de la Barra", icono: [{ d: dibujos.quitar }] }
                          : { accion: "fijar", texto: "Fijar en la Barra", icono: [{ d: dibujos.fijar }] })
            o.push({ accion: "ocultar", texto: "Ocultar", icono: [{ d: dibujos.ocultar }] })
            // Por ahora solo las apps Flatpak tienen permisos que ver y se pueden desinstalar
            if (app.flatpak) {
                o.push({ accion: "permisos", texto: "Ver permisos", icono: [{ d: dibujos.permisos }] })
                o.push({ accion: "desinstalar", texto: "Desinstalar", icono: [{ d: dibujos.desinstalar }] })
            }
        }
        menu.app = app
        menu.opciones = o
        menu.elegida = 0
        const p = celda.mapToItem(vista, celda.width / 2 + vista.ficha / 2 + 6, 6)
        menu.x = Math.min(p.x, vista.width - menu.width - 16)
        menu.y = Math.min(p.y, vista.height - menu.height - 16)
        menu.visible = true
        menu.forceActiveFocus()
    }

    function menuArchivo(ruta, fila) {
        menu.app = { nombre: ruta.substring(ruta.lastIndexOf("/") + 1), icono: "text-x-generic", ruta: ruta }
        menu.opciones = [{ accion: "carpeta", texto: "Abrir la carpeta",
                           icono: [{ d: "M3.5 7a2 2 0 0 1 2-2h3.8l2 2h7.2a2 2 0 0 1 2 2v8.5a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2zM3.5 10h17" }] }]
        menu.elegida = 0
        const p = fila.mapToItem(vista, 60, fila.height)
        menu.x = Math.min(p.x, vista.width - menu.width - 16)
        menu.y = Math.min(p.y, vista.height - menu.height - 16)
        menu.visible = true
        menu.forceActiveFocus()
    }

    // --- Fondo en Enfoque ------------------------------------------------------------------
    Item {
        id: escena
        anchors.fill: parent
        // Clic en un espacio vacío: cerrar
        MouseArea { anchors.fill: parent; onClicked: vista.cerrar() }

        Image {
            id: imagenFondo
            x: 0
            y: 0
            width: centro.pantalla.width
            height: centro.pantalla.height
            source: centro.fondo ? "file://" + centro.fondo : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: false
        }
        MultiEffect {
            source: imagenFondo
            x: imagenFondo.x
            y: imagenFondo.y
            width: imagenFondo.width
            height: imagenFondo.height
            autoPaddingEnabled: false
            blurEnabled: true
            blurMax: 32
            blur: vista.abierto ? 14 / 32 : 0
            scale: vista.abierto ? 1.04 : 1
            opacity: vista.abierto ? 1 : 0
            Behavior on blur { NumberAnimation { duration: vista.abierto ? 380 : 260; easing.type: Easing.BezierSpline; easing.bezierCurve: vista.abierto ? vista.curvaEntrada : vista.curvaSalida } }
            Behavior on scale { NumberAnimation { duration: vista.abierto ? 380 : 260; easing.type: Easing.BezierSpline; easing.bezierCurve: vista.abierto ? vista.curvaEntrada : vista.curvaSalida } }
            Behavior on opacity { NumberAnimation { duration: vista.abierto ? 200 : 260 } }
        }
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.66)
            opacity: vista.abierto ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: vista.abierto ? 380 : 260; easing.type: Easing.BezierSpline; easing.bezierCurve: vista.abierto ? vista.curvaEntrada : vista.curvaSalida } }
        }
    }

    // --- Contenido ---------------------------------------------------------------------------
    Item {
        id: contenido
        anchors.fill: parent
        opacity: vista.abierto ? 1 : 0
        transform: Translate { id: subir; y: vista.abierto ? 0 : 12
            Behavior on y { SequentialAnimation { PauseAnimation { duration: vista.abierto ? 133 : 0 } NumberAnimation { duration: vista.abierto ? 247 : 260; easing.type: Easing.BezierSpline; easing.bezierCurve: vista.abierto ? vista.curvaEntrada : vista.curvaSalida } } } }
        Behavior on opacity { SequentialAnimation { PauseAnimation { duration: vista.abierto ? 133 : 0 } NumberAnimation { duration: vista.abierto ? 247 : 200 } } }

        // Cabecera
        RowLayout {
            id: cabecera
            x: 64
            y: 28
            width: parent.width - 128
            height: 52
            spacing: 22

            Text {
                text: vista.modo === "ocultas" ? "Apps ocultas" : vista.fijando ? "Tus apps a la mano" : "Todas las apps"
                // Tipografía (2026-11-29): Montserrat 700, 28 (antes Gloock 34)
                font.family: "Montserrat"
                font.weight: Grosor.titulo
                font.pixelSize: 28
                color: "white"
            }
            // Campo de búsqueda: alto 52, hasta 560, radio total; con foco, borde de 2 px con el degradado
            Item {
                visible: vista.modo !== "ocultas"
                Layout.fillWidth: true
                Layout.maximumWidth: 560
                Layout.preferredHeight: 52
                Rectangle {
                    anchors.fill: parent
                    radius: 26
                    visible: !campo.activeFocus
                    color: Qt.rgba(1, 1, 1, 0.12)
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.14)
                }
                Rectangle {
                    anchors.fill: parent
                    radius: 26
                    visible: campo.activeFocus
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Tema.uno }
                        GradientStop { position: 0.55; color: Tema.medio }
                        GradientStop { position: 1; color: Tema.dos }
                    }
                    Rectangle { anchors.fill: parent; anchors.margins: 2; radius: 24; color: "#2e2934" }
                }
                Icono {
                    x: 20
                    anchors.verticalCenter: parent.verticalCenter
                    caminos: [{ d: "M10.5 17a6.5 6.5 0 1 0 0-13 6.5 6.5 0 0 0 0 13zM15.3 15.3L20 20" }]
                    color: Tema.base
                }
                TextInput {
                    id: campo
                    x: 52
                    width: parent.width - 72
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: "Montserrat"
                    font.pixelSize: 16
                    font.weight: Grosor.contenido
                    color: "white"
                    selectionColor: Qt.rgba(183 / 255, 156 / 255, 254 / 255, 0.4)
                    clip: true
                    Accessible.role: Accessible.EditableText
                    Accessible.name: vista.fijando ? "Busca apps" : "Busca apps, archivos y ajustes"
                    Text {
                        visible: !campo.text
                        anchors.verticalCenter: parent.verticalCenter
                        text: vista.fijando ? "Busca apps" : "Busca apps, archivos y ajustes"
                        font: campo.font
                        color: Qt.rgba(1, 1, 1, 0.45)
                    }
                    Keys.onPressed: (e) => {
                        vista.teclado = true
                        if (vista.busqueda) {
                            // Con resultados: flechas entre resultados, "Enter" abre el que tiene el foco
                            if (e.key === Qt.Key_Down || e.key === Qt.Key_Up
                                || ((e.key === Qt.Key_Left || e.key === Qt.Key_Right) && resultados.lista[resultados.foco] && resultados.lista[resultados.foco].tipo === "app")) {
                                resultados.mover(e.key)
                                e.accepted = true
                                return
                            }
                            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                                resultados.activar()
                                e.accepted = true
                                return
                            }
                        }
                        if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) {
                            rejilla.forceActiveFocus()
                            e.accepted = true
                        } else if (e.key === Qt.Key_Escape) {
                            vista.tecla(e)
                        }
                    }
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.IBeamCursor; onClicked: campo.forceActiveFocus(); z: -1 }
            }
            Text {
                visible: vista.fijando
                Layout.maximumWidth: 320
                wrapMode: Text.WordWrap
                lineHeight: 1.3
                text: "Haz clic en una app para fijarla en la Barra. Las que tienen check ya están fijadas."
                font.family: "Montserrat"
                font.weight: Grosor.contenido
                font.pixelSize: 15
                color: Qt.rgba(1, 1, 1, 0.74)
            }
            Text {
                visible: vista.modo === "ocultas"
                text: "Clic derecho en una para volver a mostrarla."
                font.family: "Montserrat"
                font.weight: Grosor.contenido
                font.pixelSize: 15
                color: Qt.rgba(1, 1, 1, 0.74)
            }
            Item { Layout.fillWidth: true }
            // "Apps ocultas" · "‹ Todas las apps"
            Item {
                id: enlace
                visible: !vista.fijando
                Layout.preferredWidth: textoEnlace.implicitWidth + 16
                Layout.preferredHeight: 34
                activeFocusOnTab: true
                Accessible.role: Accessible.Link
                Accessible.name: textoEnlace.text
                readonly property bool resaltado: areaEnlace.containsMouse || activeFocus
                Text {
                    id: textoEnlace
                    anchors.centerIn: parent
                    text: vista.modo === "ocultas" ? "‹ Todas las apps" : "Apps ocultas"
                    font.family: "Montserrat"
                    font.pixelSize: 15
                    font.weight: Grosor.contenido
                    color: enlace.resaltado ? "white" : Qt.rgba(1, 1, 1, 0.74)
                }
                Aro { visible: enlace.activeFocus; radio: 10 }
                MouseArea { id: areaEnlace; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: enlace.usar() }
                Keys.onPressed: (e) => {
                    if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                        enlace.usar()
                        e.accepted = true
                    } else if (e.key === Qt.Key_Escape) {
                        vista.tecla(e)
                    }
                }
                function usar() {
                    vista.modo = vista.modo === "ocultas" ? "todas" : "ocultas"
                    campo.text = ""
                    rejilla.currentIndex = 0
                    rejilla.forceActiveFocus()
                    vista.centro.decir(vista.modo === "ocultas" ? "Apps ocultas" : "Todas las apps")
                }
            }
            // "Listo" (modo fijar): degradado, texto oscuro; todo ya quedó guardado
            Item {
                id: listo
                visible: vista.fijando
                Layout.preferredWidth: textoListo.implicitWidth + 44
                Layout.preferredHeight: 42
                activeFocusOnTab: visible
                Accessible.role: Accessible.Button
                Accessible.name: "Listo"
                readonly property bool resaltado: areaListo.containsMouse || activeFocus
                Rectangle {
                    anchors.fill: parent
                    radius: 21
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Tema.uno }
                        GradientStop { position: 0.55; color: Tema.medio }
                        GradientStop { position: 1; color: Tema.dos }
                    }
                }
                Text {
                    id: textoListo
                    anchors.centerIn: parent
                    text: "Listo"
                    font.family: "Montserrat"
                    font.pixelSize: 15
                    font.weight: Grosor.boton
                    color: "#171519"
                }
                Aro { visible: listo.resaltado; radio: 21 }
                MouseArea { id: areaListo; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: listo.usar() }
                Keys.onPressed: (e) => {
                    if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                        listo.usar()
                        e.accepted = true
                    } else if (e.key === Qt.Key_Escape) {
                        vista.tecla(e)
                    }
                }
                function usar() {
                    vista.modo = "todas"
                    campo.text = ""
                    rejilla.forceActiveFocus()
                    vista.centro.decir("Listo. Todas las apps")
                }
            }
            // "Esc" · Cerrar: solo cuando se usa el teclado
            Rectangle {
                visible: vista.teclado && !vista.fijando
                Layout.preferredWidth: filaEsc.implicitWidth + 28
                Layout.preferredHeight: 38
                radius: 19
                color: Qt.rgba(1, 1, 1, 0.08)
                Row {
                    id: filaEsc
                    anchors.centerIn: parent
                    spacing: 6
                    Text { text: "\"Esc\""; font.family: "Montserrat"; font.pixelSize: 14; font.weight: Grosor.boton; color: "white" }
                    Text { text: "· " + (vista.modo === "ocultas" ? "Volver" : "Cerrar"); font.family: "Montserrat"; font.weight: Grosor.contenido; font.pixelSize: 14; color: Qt.rgba(1, 1, 1, 0.74) }
                }
            }
        }

        // Sección: TODAS · DE LA A A LA Z (13/700, Peach)
        Text {
            id: seccion
            visible: !vista.busqueda
            x: 64
            y: 104
            height: 24
            verticalAlignment: Text.AlignVCenter
            text: (vista.modo === "ocultas" ? "Apps ocultas" : "Todas · de la A a la Z").toUpperCase()
            font.family: "Montserrat"
            font.pixelSize: 13
            font.weight: Grosor.titulo
            font.letterSpacing: 13 * 0.08
            color: Tema.deSeccion("#e99794", Tema.mezcla)
        }
        Text {
            visible: vista.modo === "ocultas" && vista.lista.length === 0
            x: 64
            y: seccion.y + 40
            text: "No tienes apps ocultas."
            font.family: "Montserrat"
            font.weight: Grosor.contenido
            font.pixelSize: 15
            color: Qt.rgba(1, 1, 1, 0.6)
        }

        // La cuadrícula: celdas de 1152 / 8 = 144 de ancho, alto = ficha + 38
        GridView {
            id: rejilla
            visible: !vista.busqueda
            x: 64 - 8
            y: seccion.y + seccion.height + 4
            width: parent.width - 128 + 16
            height: parent.height - y - 6
            leftMargin: 8
            rightMargin: 8
            topMargin: 8
            cellWidth: (width - 16) / vista.columnas
            cellHeight: vista.ficha + 38
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            keyNavigationEnabled: true
            highlightFollowsCurrentItem: false
            model: vista.lista
            Accessible.role: Accessible.List
            Accessible.name: vista.modo === "ocultas" ? "Apps ocultas" : "Todas las apps"

            delegate: Celda {
                id: celdaDelegado
                width: rejilla.cellWidth
                height: rejilla.cellHeight
                app: modelData
                ficha: vista.ficha
                circular: vista.circular
                // Modo fijar: las ya fijadas al 55 % con check
                conCheck: vista.fijando && vista.centro.fijadas.length >= 0 && vista.centro.estaFijada(modelData)
                arrastrable: !vista.fijando
                atenuada: vista.modo === "ocultas" || conCheck
                resaltada: GridView.isCurrentItem && rejilla.activeFocus && vista.teclado
                Accessible.name: modelData.tv ? "Modo TV, pronto"
                               : modelData.nombre + (vista.centro.estaFijada(modelData) ? ", en la Barra" : "")
                                 + (vista.modo === "ocultas" ? ", oculta" : "")
                onAbrir: {
                    if (vista.modo === "ocultas")
                        return
                    if (vista.fijando)
                        vista.centro.alternarFijada(modelData)
                    else
                        vista.centro.abrirApp(modelData)
                }
                onPedirMenu: { rejilla.currentIndex = index; vista.abrirMenu(modelData, celdaDelegado) }
            }

            Keys.onPressed: (e) => {
                vista.teclado = true
                const item = currentItem
                if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                    if (item && !item.app.tv && vista.modo === "todas")
                        vista.centro.abrirApp(item.app)
                    else if (item && !item.app.tv && vista.fijando)
                        vista.centro.alternarFijada(item.app)
                    e.accepted = true
                } else if (e.key === Qt.Key_Menu || (e.key === Qt.Key_F10 && (e.modifiers & Qt.ShiftModifier))) {
                    if (item)
                        vista.abrirMenu(item.app, item)
                    e.accepted = true
                } else if (e.key === Qt.Key_PageDown || e.key === Qt.Key_PageUp) {
                    const filas = Math.max(1, Math.floor(height / cellHeight))
                    const paso = filas * vista.columnas * (e.key === Qt.Key_PageDown ? 1 : -1)
                    currentIndex = Math.max(0, Math.min(count - 1, currentIndex + paso))
                    e.accepted = true
                } else if (e.key === Qt.Key_Up && currentIndex < vista.columnas && vista.modo !== "ocultas") {
                    campo.forceActiveFocus()          // de la primera fila, arriba va a la búsqueda
                    e.accepted = true
                } else {
                    vista.tecla(e)
                }
            }
        }
    }

    // Resultados de la búsqueda (reemplazan la cuadrícula al instante, con fundido de 150 ms)
    Resultados {
        id: resultados
        x: 64 - 8
        y: 104 - 8
        width: parent.width - 128 + 16
        height: parent.height - y - 6
        vista: vista
        centro: vista.centro
        q: vista.busqueda
        columnas: vista.columnas
        ficha: vista.ficha
        circular: vista.circular
        soloApps: vista.fijando
    }

    // Arrastrar una app: dentro de Todas las apps no hay símbolo de prohibido; si se suelta aquí,
    // no pasa nada (la app sigue en su lugar). En la Barra, se fija ahí.
    DropArea {
        anchors.fill: parent
        onEntered: (arrastre) => arrastre.accept(Qt.CopyAction)
        onDropped: (arrastre) => arrastre.accept(Qt.IgnoreAction)
    }

    // Menú de una app (con un velo invisible que lo cierra al hacer clic fuera)
    MouseArea {
        anchors.fill: parent
        visible: menu.visible
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: menu.visible = false
    }
    Menu {
        id: menu
        visible: false
        onCerrar: { visible = false; rejilla.forceActiveFocus() }
        onElegir: (accion) => {
            visible = false
            vista.centro.accion(accion, app)
            rejilla.forceActiveFocus()
        }
    }

    // Moverse con el ratón quita la pastilla "Esc"
    HoverHandler { onPointChanged: if (vista.teclado && point.velocity.length() > 0) vista.teclado = false }
}
