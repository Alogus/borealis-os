/*
 * Borealis OS · Archivos v1, entrega 1: ver y moverse rápido (fichas os-archivos y
 * os-archivos-velocidad; el prototipo manda). Ventana de Borealis: la barra de título es la del
 * marco (decisión del 2026-11-29: el sistema es consistente); debajo, la barra de Archivos (58):
 * Atrás · Adelante · ruta en pastillas · Buscar aquí · Cuadrícula o lista.
 * Panel izquierdo (206, ajustable de 170 a 360) · barra de estado (40) · archivos.
 * Fondo al 92 % con desenfoque (maximizada 97 %; sin desenfoque 100 %), como Ajustes.
 */
import QtQuick
import Borealis.Archivos
import "iconos.js" as Iconos
import "formato.js" as Formato
import "../comun"

Window {
    id: ventana
    title: lugares.nombreDe(carpeta.ruta)
    color: "transparent"
    minimumWidth: 720
    minimumHeight: 440

    Component.onCompleted: {
        const w = parseInt(sistema.leer("Ventana", "ancho", "0"))
        const h = parseInt(sistema.leer("Ventana", "alto", "0"))
        const libreW = Screen.desktopAvailableWidth
        const libreH = Screen.desktopAvailableHeight
        width = w >= 720 ? Math.min(w, libreW) : Math.min(1060, Math.round(libreW * 0.86))
        height = h >= 440 ? Math.min(h, libreH) : Math.min(640, Math.round(libreH * 0.8))
        if (sistema.leer("Ventana", "maximizada", "false") === "true")
            showMaximized()
        else
            show()
        if (sistema.medir)
            sistema.empiezaCarpeta()
        app.ir(sistema.rutaInicial)
        vistaActual().forceActiveFocus()
    }
    onClosing: {
        const maxi = visibility === Window.Maximized
        sistema.escribir("Ventana", "maximizada", maxi ? "true" : "false")
        if (!maxi) {
            sistema.escribir("Ventana", "ancho", String(width))
            sistema.escribir("Ventana", "alto", String(height))
        }
    }

    function vistaActual() {
        return app.vista === "lista" ? lista : cuadricula
    }

    ModeloCarpeta {
        id: carpeta
        // Ancla: el elemento elegido (o el de arriba) se queda en su lugar en pantalla al reordenar
        property string anclaNombre: ""
        property real anclaY: 0
        onModelAboutToBeReset: {
            const v = ventana.vistaActual()
            const i = v.currentIndex >= 0 ? v.currentIndex : (v.contentY > -v.topMargin ? v.indexAt(8, v.contentY + 8) : -1)
            if (i >= 0 && listo === false) {
                const it = v.itemAtIndex(i)
                anclaNombre = it ? it.nombre : ""
                anclaY = it ? it.y - v.contentY : 0
            } else {
                anclaNombre = ""
            }
        }
        onOrdenado: (tarde) => {
            const v = ventana.vistaActual()
            if (app.volviendo) {
                // "Atrás": la misma posición y lo mismo elegido
                v.contentY = app.volviendo.y
                v.currentIndex = app.volviendo.nombre ? filaDe(app.volviendo.nombre) : -1
                app.volviendo = null
            } else if (anclaNombre) {
                const fila = filaDe(anclaNombre)
                if (fila >= 0) {
                    v.positionViewAtIndex(fila, ListView.Beginning)
                    const it = v.itemAtIndex(fila)
                    if (it)
                        v.contentY = Math.max(-v.topMargin, it.y - anclaY)
                    if (v.currentIndex >= 0)
                        v.currentIndex = fila
                }
                anclaNombre = ""
            } else {
                v.positionViewAtBeginning()
                v.currentIndex = -1
            }
            if (tarde)
                fundido.restart()
            if (sistema.medir)
                medida.esperando = true
            app.avisarVisibles()
        }
        // Lo nuevo que entra arriba de lo que se ve no empuja (en la lista se compensa la altura)
        onLlegaron: (primera, cantidad) => {
            if (app.vista === "lista" && primera < lista.indexAt(8, lista.contentY + 8))
                lista.contentY += 50 * cantidad
        }
    }
    // Medición: la carpeta quedó pintada en el siguiente cuadro
    Connections {
        id: medida
        property bool esperando: false
        target: ventana
        function onFrameSwapped() {
            if (medida.esperando) {
                medida.esperando = false
                sistema.carpetaPintada(carpeta.total)
            }
        }
    }

    Item {
        id: app
        anchors.fill: parent

        readonly property color acento: "#b79cfe"       // énfasis de Ajustes › Apariencia (Lily por defecto)
        property string vista: sistema.leer("Vista", "tipo", "cuadricula")
        property var columnas: JSON.parse(sistema.leer("Vista", "columnas", '["tamano","cambiado"]'))
        property int anchoLateral: parseInt(sistema.leer("Vista", "lateral", "206"))
        property var historial: []
        property int posicion: -1
        property var volviendo: null
        readonly property bool enPapelera: carpeta.ruta === lugares.papelera
        readonly property bool enEquipo: carpeta.ruta === "equipo"

        // --- Moverse -------------------------------------------------------------------------
        function recordarPosicion() {
            if (posicion < 0)
                return
            const v = ventana.vistaActual()
            const it = v.currentIndex >= 0 ? v.itemAtIndex(v.currentIndex) : null
            historial[posicion] = { ruta: carpeta.ruta, y: v.contentY, nombre: it ? it.nombre : "" }
        }
        function ir(ruta) {
            if (!ruta || ruta === carpeta.ruta)
                return
            recordarPosicion()
            historial = historial.slice(0, posicion + 1).concat([{ ruta: ruta, y: 0, nombre: "" }])
            posicion = historial.length - 1
            buscar.texto = ""
            carpeta.abrir(ruta)
        }
        function atras() {
            if (carpeta.lenta)
                carpeta.cancelar()
            if (posicion <= 0)
                return
            recordarPosicion()
            posicion--
            volviendo = historial[posicion]
            buscar.texto = ""
            carpeta.abrir(historial[posicion].ruta)
        }
        function adelante() {
            if (posicion >= historial.length - 1)
                return
            recordarPosicion()
            posicion++
            volviendo = historial[posicion]
            buscar.texto = ""
            carpeta.abrir(historial[posicion].ruta)
        }
        // "Retroceso" sube un nivel
        function subir() {
            const r = carpeta.ruta
            if (r === "equipo" || r === "/" || r === lugares.papelera)
                return
            for (const d of lugares.discos) {
                if (d.extraible && d.ruta === r) {
                    ir("equipo")
                    return
                }
            }
            ir(r.substring(0, r.lastIndexOf("/")) || "/")
        }
        function abrirFila(i) {
            if (i < 0)
                return
            const r = carpeta.rutaDe(i)
            if (enEquipo || sistema.esCarpeta(r))
                ir(r)
            else
                sistema.abrir(r)
        }
        function cambiarVista(v) {
            vista = v
            sistema.escribir("Vista", "tipo", v)
            ventana.vistaActual().forceActiveFocus()
        }
        function avisarVisibles() {
            const v = ventana.vistaActual()
            carpeta.visibles(Math.max(0, v.indexAt(8, v.contentY + 8)), 0)
        }

        // Escribir para saltar a un nombre (también mientras carga)
        property string tecleado: ""
        Timer { id: olvidarTecleado; interval: 900; onTriggered: app.tecleado = "" }
        function teclear(e) {
            if (!e.text || e.text.length !== 1 || e.text < " " || (e.modifiers & (Qt.ControlModifier | Qt.AltModifier)))
                return false
            const v = ventana.vistaActual()
            const repetir = tecleado === e.text
            tecleado = repetir ? tecleado : tecleado + e.text
            const desde = repetir ? v.currentIndex + 1 : Math.max(0, v.currentIndex)
            const fila = carpeta.buscarPrefijo(tecleado, desde)
            if (fila >= 0) {
                v.currentIndex = fila
                v.positionViewAtIndex(fila, ListView.Contain)
            }
            olvidarTecleado.restart()
            return true
        }
        function teclas(e) {
            const v = ventana.vistaActual()
            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                abrirFila(v.currentIndex)
            } else if (e.key === Qt.Key_Backspace || (e.key === Qt.Key_Up && (e.modifiers & Qt.AltModifier))) {
                subir()
            } else if (e.key === Qt.Key_Left && (e.modifiers & Qt.AltModifier)) {
                atras()
            } else if (e.key === Qt.Key_Right && (e.modifiers & Qt.AltModifier)) {
                adelante()
            } else if (e.key === Qt.Key_F && (e.modifiers & Qt.ControlModifier)) {
                buscar.enfocar()
            } else if (e.key === Qt.Key_Escape) {
                v.currentIndex = -1
            } else if (!teclear(e)) {
                return
            }
            e.accepted = true
        }

        // --- El fondo ---------------------------------------------------------------------------
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, !sistema.hayDesenfoque ? 1 : ventana.visibility === Window.Maximized ? 0.97 : 0.92)
        }
        // Botones de atrás y adelante del ratón
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.BackButton | Qt.ForwardButton
            onClicked: (m) => m.button === Qt.BackButton ? app.atras() : app.adelante()
        }

        // --- Cabecera (58): la compartida de nuestras apps (Archivos v1.1 § 0) ----------------------
        // Izquierda: Atrás · Adelante · ruta en pastillas. Centro de la ventana: "Buscar aquí" (30 %,
        // entre 240 y 420). Derecha: Cuadrícula/Lista y la píldora de controles.
        Cabecera {
            id: cabecera
            ventana: ventana
            anchoCentro: app.enEquipo ? 0 : Math.max(240, Math.min(420, Math.round(ventana.width * 0.3)))
            izquierda: [
                Row {
                    id: izquierda
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10
                    BotonRedondo {
                        camino: Iconos.atras
                        ayuda: "Atrás"
                        enabled: app.posicion > 0
                        onPulsado: app.atras()
                    }
                    BotonRedondo {
                        camino: Iconos.adelante
                        ayuda: "Adelante"
                        enabled: app.posicion < app.historial.length - 1
                        onPulsado: app.adelante()
                    }
                },
                // Ruta en pastillas: la carpeta actual en 700/18, las anteriores en 600/15.
                // Si no cabe, se corta por el principio con "…" (la carpeta actual siempre se ve)
                Item {
                    id: migas
                    x: izquierda.width + 4
                    width: Math.max(0, cabecera.anchoIzquierda - x)
                    height: 52
                    anchors.verticalCenter: parent.verticalCenter
                    clip: true
                    readonly property bool corta: filaMigas.width + 12 > width
                    Text {
                        id: puntos
                        visible: migas.corta
                        x: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: "…"
                        font.family: "Montserrat"
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        color: Qt.rgba(1, 1, 1, 0.75)
                    }
                    Item {
                        x: migas.corta ? puntos.x + puntos.width + 6 : 0
                        width: migas.width - x
                        height: parent.height
                        clip: migas.corta
                        Row {
                            id: filaMigas
                            // Si no cabe, se ve el final (la carpeta actual)
                            x: migas.corta ? parent.width - width - 6 : 6
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 4
                            Repeater {
                                model: lugares.migas(carpeta.ruta)
                                delegate: Row {
                                    id: miga
                                    required property var modelData
                                    required property int index
                                    readonly property bool ultima: index === lugares.migas(carpeta.ruta).length - 1
                                    spacing: 4
                                    Icono {
                                        visible: miga.index > 0
                                        anchors.verticalCenter: parent.verticalCenter
                                        camino: Iconos.adelante
                                        lado: 14
                                        trazo: 2
                                        tinta: Qt.rgba(1, 1, 1, 0.4)
                                    }
                                    Rectangle {
                                        width: textoMiga.implicitWidth + 24
                                        height: 36
                                        radius: 18
                                        color: encimaMiga.hovered ? "#26212b" : "transparent"
                                        activeFocusOnTab: true
                                        Text {
                                            id: textoMiga
                                            anchors.centerIn: parent
                                            text: miga.modelData.nombre
                                            font.family: "Montserrat"
                                            font.pixelSize: miga.ultima ? 18 : 15
                                            font.weight: miga.ultima ? Font.Bold : Font.DemiBold
                                            color: miga.ultima ? "white" : Qt.rgba(1, 1, 1, 0.75)
                                        }
                                        Aro {
                                            visible: encimaMiga.hovered || parent.activeFocus
                                            radio: 18
                                        }
                                        HoverHandler { id: encimaMiga }
                                        TapHandler { onTapped: app.ir(miga.modelData.ruta) }
                                        Keys.onReturnPressed: app.ir(miga.modelData.ruta)
                                    }
                                }
                            }
                        }
                    }
                }
            ]
            centro: [
                // "Buscar aquí": busca dentro de la carpeta actual
                Rectangle {
                    id: buscar
                    property alias texto: entrada.text
                    function enfocar() { entrada.forceActiveFocus(); entrada.selectAll() }
                    width: parent.width
                    anchors.verticalCenter: parent.verticalCenter
                    height: 36
                    radius: 18
                    color: Qt.rgba(1, 1, 1, 0.1)
                    visible: !app.enEquipo
                    Icono {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        camino: Iconos.buscar
                        lado: 17
                        trazo: 2
                        tinta: Qt.rgba(1, 1, 1, 0.6)
                    }
                    TextInput {
                        id: entrada
                        anchors.left: parent.left
                        anchors.leftMargin: 36
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        clip: true
                        color: "white"
                        selectionColor: app.acento
                        font.family: "Montserrat"
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        onTextChanged: carpeta.filtro = text
                        Keys.onEscapePressed: { text = ""; ventana.vistaActual().forceActiveFocus() }
                        Keys.onDownPressed: ventana.vistaActual().forceActiveFocus()
                        Keys.onReturnPressed: { const v = ventana.vistaActual(); v.forceActiveFocus(); if (v.count > 0) v.currentIndex = 0 }
                        Text {
                            visible: !entrada.text
                            text: "Buscar aquí"
                            font: entrada.font
                            color: Qt.rgba(1, 1, 1, 0.5)
                        }
                    }
                    Aro {
                        visible: entrada.activeFocus
                        radio: 18
                    }
                }
            ]
            derecha: [
                BotonRedondo {
                    camino: app.vista === "lista" ? Iconos.cuadricula : Iconos.lista
                    ayuda: app.vista === "lista" ? "Ver como cuadrícula" : "Ver como lista"
                    onPulsado: app.cambiarVista(app.vista === "lista" ? "cuadricula" : "lista")
                }
            ]
            // Cargando (pasados 300 ms): línea de 2 px con el degradado, debajo de la ruta. Sin ruedas.
            Rectangle {
                anchors.bottom: parent.bottom
                x: 14
                width: parent.width - 28
                height: 2
                radius: 1
                visible: carpeta.cargando
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#b79cfe" }
                    GradientStop { position: 0.55; color: "#e99794" }
                    GradientStop { position: 1; color: "#fe9565" }
                }
            }
        }

        // --- Cuerpo: panel izquierdo · línea para ajustar · archivos -------------------------------
        Item {
            id: cuerpo
            anchors.top: cabecera.bottom
            anchors.bottom: parent.bottom
            width: parent.width

            Lateral {
                id: lateral
                width: app.anchoLateral
                height: parent.height
                actual: carpeta.ruta
                acento: app.acento
                onIr: (ruta) => { app.ir(ruta); ventana.vistaActual().forceActiveFocus() }
            }
            // Ancho ajustable: 170 a 360; doble clic vuelve a 206; se recuerda
            Item {
                id: ajustar
                x: app.anchoLateral - 2
                width: 11
                height: parent.height
                z: 6
                Rectangle {
                    x: 4
                    width: 3
                    height: parent.height
                    radius: 2
                    color: app.acento
                    opacity: encimaAjustar.hovered || arrastre.active ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }
                HoverHandler { id: encimaAjustar; cursorShape: Qt.SplitHCursor }
                DragHandler {
                    id: arrastre
                    target: null
                    xAxis.enabled: true
                    yAxis.enabled: false
                    property int inicio: 0
                    onActiveChanged: {
                        if (active)
                            inicio = app.anchoLateral
                        else
                            sistema.escribir("Vista", "lateral", String(app.anchoLateral))
                    }
                    onTranslationChanged: app.anchoLateral = Math.max(170, Math.min(360, Math.round(inicio + translation.x)))
                }
                TapHandler {
                    onDoubleTapped: { app.anchoLateral = 206; sistema.escribir("Vista", "lateral", "206") }
                }
            }

            // Panel de archivos (v1.1 § 0.1): como el de Ajustes. Radio 22, blanco 4 %, sin borde ni
            // sombra; a 6 del lateral y a 12 del borde derecho y de abajo. La barra de estado va adentro.
            Item {
                id: principal
                x: app.anchoLateral + 6
                width: parent.width - x - 12
                height: parent.height - 12
                Rectangle {
                    anchors.fill: parent
                    radius: 22
                    color: Qt.rgba(1, 1, 1, 0.04)
                }

                // Barra de estado (40)
                Row {
                    id: estado
                    x: 18
                    height: 40
                    spacing: 10
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        font.family: "Montserrat"
                        font.pixelSize: 13
                        color: Qt.rgba(1, 1, 1, 0.65)
                        text: {
                            if (carpeta.cargando)
                                return "Cargando… " + Formato.numero(carpeta.contados)
                            if (!carpeta.listo)
                                return ""
                            if (carpeta.ordenando)
                                return "Ordenando…"
                            const n = carpeta.total
                            if (carpeta.filtro)
                                return Formato.numero(n) + (n === 1 ? " resultado" : " resultados") + " de «" + carpeta.filtro + "» en " + lugares.nombreDe(carpeta.ruta)
                            if (app.enEquipo)
                                return "Disco del sistema · " + Formato.gb(lugares.libre) + " libres de " + Formato.gb(lugares.total)
                            const base = n === 1 ? "1 elemento" : Formato.numero(n) + " elementos"
                            for (const d of lugares.discos) {
                                if (d.extraible && (carpeta.ruta === d.ruta || carpeta.ruta.indexOf(d.ruta + "/") === 0))
                                    return base + " · " + Formato.gb(d.libre) + " libres"
                            }
                            return base
                        }
                    }
                    // Este PC: barra del espacio usado
                    Rectangle {
                        visible: app.enEquipo && lugares.total > 0
                        anchors.verticalCenter: parent.verticalCenter
                        width: 220
                        height: 6
                        radius: 3
                        color: Qt.rgba(1, 1, 1, 0.14)
                        Rectangle {
                            width: parent.width * (1 - lugares.libre / Math.max(1, lugares.total))
                            height: parent.height
                            radius: 3
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: "#b79cfe" }
                                GradientStop { position: 0.55; color: "#e99794" }
                                GradientStop { position: 1; color: "#fe9565" }
                            }
                        }
                    }
                }

                // Lista: títulos de columna (clic ordena; otro clic invierte). El Nombre siempre se queda.
                Item {
                    id: titulos
                    visible: app.vista === "lista" && !app.enEquipo
                    anchors.top: estado.bottom
                    x: 18
                    width: parent.width - 36
                    height: visible ? 38 : 0
                    Row {
                        x: 54
                        width: parent.width - 54 - 12
                        height: 30
                        spacing: 12
                        component Titulo: Text {
                            property string clave: ""
                            height: 30
                            verticalAlignment: Text.AlignVCenter
                            font.family: "Montserrat"
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            font.letterSpacing: 12 * 0.06
                            font.capitalization: Font.AllUppercase
                            color: carpeta.orden === clave ? app.acento : (encimaT.hovered ? "white" : Qt.rgba(1, 1, 1, 0.6))
                            HoverHandler { id: encimaT }
                            TapHandler {
                                onTapped: {
                                    if (carpeta.orden === parent.clave)
                                        carpeta.ascendente = !carpeta.ascendente
                                    else {
                                        carpeta.ascendente = true
                                        carpeta.orden = parent.clave
                                    }
                                }
                            }
                        }
                        Titulo {
                            clave: "nombre"
                            text: "Nombre"
                            width: parent.width - app.columnas.length * 116 - 40
                        }
                        Repeater {
                            model: app.columnas
                            delegate: Titulo {
                                required property string modelData
                                clave: modelData
                                width: 104
                                horizontalAlignment: Text.AlignRight
                                text: ({ tamano: "Tamaño", cambiado: "Cambiado", creado: "Creado", tipo: "Tipo" })[modelData]
                            }
                        }
                        // Elegir columnas: se suman Tipo y Creado
                        Item {
                            width: 28
                            height: 30
                            Icono {
                                anchors.centerIn: parent
                                camino: Iconos.columnas
                                lado: 16
                                trazo: 1.8
                                tinta: menuColumnas.visible || encimaCol.hovered ? "white" : Qt.rgba(1, 1, 1, 0.6)
                            }
                            HoverHandler { id: encimaCol }
                            TapHandler { onTapped: menuColumnas.visible = !menuColumnas.visible }
                        }
                    }
                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 8
                        width: parent.width
                        height: 1
                        color: Qt.rgba(1, 1, 1, 0.1)
                    }
                }

                // --- Los archivos ------------------------------------------------------------------
                Item {
                    id: area
                    anchors.top: titulos.visible ? titulos.bottom : estado.bottom
                    anchors.bottom: parent.bottom
                    // 6 de aire alrededor dentro de la vista: el aro de foco sale 5 por fuera y no se corta
                    x: 12
                    width: parent.width - 24
                    opacity: 1
                    NumberAnimation on opacity { id: fundido; running: false; from: 0.35; to: 1; duration: 120 }

                    GridView {
                        id: cuadricula
                        visible: app.vista !== "lista" || app.enEquipo
                        anchors.fill: parent
                        clip: true
                        leftMargin: 6
                        rightMargin: 6
                        topMargin: 16
                        bottomMargin: 6
                        model: visible ? carpeta : null
                        cellWidth: 122
                        cellHeight: 136
                        currentIndex: -1
                        boundsBehavior: Flickable.StopAtBounds
                        keyNavigationWraps: false
                        highlightFollowsCurrentItem: false
                        cacheBuffer: 400
                        reuseItems: true
                        onContentYChanged: app.avisarVisibles()
                        Keys.onPressed: (e) => app.teclas(e)
                        delegate: ItemCuadricula {
                            acento: app.acento
                            elegido: GridView.isCurrentItem
                            conFoco: GridView.isCurrentItem && cuadricula.activeFocus
                            onElegir: { cuadricula.currentIndex = index; cuadricula.forceActiveFocus() }
                            onAbrir: app.abrirFila(index)
                        }
                        TapHandler {
                            // Clic en un espacio vacío quita la elección
                            onTapped: (p) => {
                                if (cuadricula.indexAt(p.position.x + cuadricula.contentX, p.position.y + cuadricula.contentY) < 0)
                                    cuadricula.currentIndex = -1
                                cuadricula.forceActiveFocus()
                            }
                        }
                    }
                    ListView {
                        id: lista
                        visible: app.vista === "lista" && !app.enEquipo
                        anchors.fill: parent
                        clip: true
                        leftMargin: 6
                        rightMargin: 6
                        topMargin: 6
                        bottomMargin: 6
                        model: visible ? carpeta : null
                        currentIndex: -1
                        boundsBehavior: Flickable.StopAtBounds
                        highlightFollowsCurrentItem: false
                        cacheBuffer: 400
                        reuseItems: true
                        onContentYChanged: app.avisarVisibles()
                        Keys.onPressed: (e) => app.teclas(e)
                        delegate: ItemLista {
                            width: lista.width - 12
                            acento: app.acento
                            columnas: app.columnas
                            elegido: ListView.isCurrentItem
                            conFoco: ListView.isCurrentItem && lista.activeFocus
                            onElegir: { lista.currentIndex = index; lista.forceActiveFocus() }
                            onAbrir: app.abrirFila(index)
                        }
                    }

                    // Vacío: solo cuando de verdad terminó de leer (velocidad § 4.4)
                    Column {
                        anchors.centerIn: parent
                        visible: carpeta.listo && carpeta.total === 0 && !carpeta.lenta
                        spacing: 8
                        Icono {
                            anchors.horizontalCenter: parent.horizontalCenter
                            camino: app.enPapelera ? Iconos.papelera : Iconos.carpeta
                            lado: 44
                            trazo: 1.4
                            tinta: Qt.rgba(1, 1, 1, 0.35)
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            font.family: "Montserrat"
                            font.pixelSize: 15
                            font.weight: Font.Bold
                            color: "white"
                            text: !carpeta.existe ? "No se pudo abrir esta carpeta"
                                : carpeta.filtro ? "No encontramos nada con ese nombre"
                                : app.enPapelera ? "La Papelera está vacía" : "Esta carpeta está vacía"
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            font.family: "Montserrat"
                            font.pixelSize: 15
                            color: Qt.rgba(1, 1, 1, 0.65)
                            text: !carpeta.existe ? "Puede que ya no exista o que no tengas permiso para verla."
                                : carpeta.filtro ? "Prueba con otra palabra."
                                : app.enPapelera ? "Lo que borres llega aquí y se puede recuperar."
                                : "Arrastra archivos aquí o crea una carpeta con el botón de arriba."
                        }
                    }

                    // 10 s sin respuesta: "Esta carpeta tarda en responder" (regla de fondo)
                    Rectangle {
                        anchors.centerIn: parent
                        visible: carpeta.lenta
                        width: 420
                        height: 150
                        radius: 24
                        color: "#2a2430"
                        border.color: Qt.rgba(1, 1, 1, 0.14)
                        Column {
                            anchors.centerIn: parent
                            spacing: 16
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "Esta carpeta tarda en responder"
                                font.family: "Montserrat"
                                font.pixelSize: 16
                                font.weight: Font.Bold
                                color: "white"
                            }
                            Row {
                                anchors.horizontalCenter: parent.horizontalCenter
                                spacing: 12
                                Repeater {
                                    model: [{ t: "Volver", p: false }, { t: "Seguir esperando", p: true }]
                                    delegate: Rectangle {
                                        required property var modelData
                                        width: textoB.implicitWidth + 32
                                        height: 36
                                        radius: 18
                                        color: modelData.p ? "transparent" : Qt.rgba(1, 1, 1, 0.1)
                                        gradient: modelData.p ? degradado : null
                                        Gradient {
                                            id: degradado
                                            orientation: Gradient.Horizontal
                                            GradientStop { position: 0; color: "#b79cfe" }
                                            GradientStop { position: 0.55; color: "#e99794" }
                                            GradientStop { position: 1; color: "#fe9565" }
                                        }
                                        Text {
                                            id: textoB
                                            anchors.centerIn: parent
                                            text: parent.modelData.t
                                            font.family: "Montserrat"
                                            font.pixelSize: 13
                                            font.weight: parent.modelData.p ? Font.Bold : Font.DemiBold
                                            color: parent.modelData.p ? "#171519" : "white"
                                        }
                                        Aro { visible: encimaB.hovered; radio: 18 }
                                        HoverHandler { id: encimaB }
                                        TapHandler {
                                            onTapped: parent.modelData.p ? carpeta.seguirEsperando() : app.atras()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Menú para elegir columnas
                Rectangle {
                    id: menuColumnas
                    visible: false
                    z: 40
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    y: titulos.y + 34
                    width: 220
                    height: colMenu.height + 16
                    radius: 20
                    color: "#2a2430"
                    border.color: Qt.rgba(1, 1, 1, 0.14)
                    Column {
                        id: colMenu
                        x: 8
                        y: 8
                        width: parent.width - 16
                        Repeater {
                            model: [{ c: "tamano", t: "Tamaño" }, { c: "cambiado", t: "Cambiado" }, { c: "tipo", t: "Tipo" }, { c: "creado", t: "Creado" }]
                            delegate: Rectangle {
                                required property var modelData
                                readonly property bool puesta: app.columnas.indexOf(modelData.c) >= 0
                                width: colMenu.width
                                height: 38
                                radius: 19
                                color: encimaM.hovered ? "#3c3448" : "transparent"
                                Text {
                                    x: 14
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: parent.modelData.t
                                    font.family: "Montserrat"
                                    font.pixelSize: 14
                                    font.weight: Font.DemiBold
                                    color: "white"
                                }
                                Icono {
                                    visible: parent.puesta
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    camino: Iconos.marca
                                    lado: 18
                                    trazo: 2
                                    tinta: app.acento
                                }
                                HoverHandler { id: encimaM }
                                TapHandler {
                                    onTapped: {
                                        const c = parent.modelData.c
                                        const orden = ["tamano", "cambiado", "tipo", "creado"]
                                        let l = app.columnas.slice()
                                        l = parent.puesta ? l.filter(x => x !== c) : l.concat([c])
                                        l.sort((a, b) => orden.indexOf(a) - orden.indexOf(b))
                                        app.columnas = l
                                        sistema.escribir("Vista", "columnas", JSON.stringify(l))
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
