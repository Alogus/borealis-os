/*
 * Borealis OS · La Barra (ficha docs/fichas/os-barra.md, v2)
 * Entregas 1 y 2: apps fijadas (sin límite fijo), "+", apps abiertas sin fijar, aro igual con
 * ratón y teclado, tamaños Normal y Compacto, etiqueta con el nombre (apps cerradas),
 * miniaturas y lista de ventanas (apps abiertas), aviso de Barra llena, menús y teclado.
 * Entrega 3: le dice a Plasma dónde está cada icono (minimizar viaja a él; efecto propio de
 * KWin "borealis_ventanas") y "Se esconde sola" con la línea aurora en el borde.
 * Usa por debajo la librería de tareas de Plasma (la misma del gestor de tareas).
 */
import QtQuick
import Borealis.Texto
import QtQuick.Layouts
import QtQuick.Effects
import QtCore
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.taskmanager as TaskManager
import org.kde.layershell as LayerShell

PlasmoidItem {
    id: raiz

    readonly property bool horizontal: Plasmoid.formFactor !== PlasmaCore.Types.Vertical

    // --- Tamaño: Normal (Barra de 64, fichas de 46) o Compacto (Barra de 52, fichas de 38).
    // Lo dice el ajuste "Tamaño"; no se adivina por el espacio que deja Plasma.
    readonly property bool compacto: Plasmoid.configuration.compacto
    readonly property int lado: compacto ? 38 : 46
    // Forma de las fichas (Ajustes › Escritorio y Barra › "Iconos y distribución"): Cuadrada o Circular
    readonly property bool circular: Plasmoid.configuration.forma === "circular"
    readonly property int separacion: 10

    // --- Barra llena: no hay límite fijo; caben las que entren. Llena = no cabe una ficha más.
    readonly property real largo: horizontal ? width : height
    // Lo ocupado sin contar el "+": separador + una ficha por app (+ el segundo separador)
    readonly property real ocupado: 1 + tareas.count * (lado + separacion)
                                    + (abiertasSinFijar > 0 ? 1 + separacion : 0)
    readonly property bool lleno: largo > 0 && ocupado + lado + separacion > largo

    property int abiertasSinFijar: 0
    // Para las fichas (viven en su propio archivo y no ven los nombres de este)
    readonly property var modelo: tareas
    readonly property Item contenedor: fila

    preferredRepresentation: fullRepresentation
    activationTogglesExpanded: false
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.constraintHints: Plasmoid.CanFillArea

    // A lo largo ocupa lo que quede libre; a lo ancho (el grosor) toma lo que la Barra le deje.
    // Así sabe si la Barra está en Normal (deja 50) o en Compacto (deja 38).
    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.minimumWidth: horizontal ? fila.implicitWidth : 0
    Layout.minimumHeight: horizontal ? 0 : fila.implicitHeight
    Layout.preferredWidth: horizontal ? fila.implicitWidth : -1
    Layout.preferredHeight: horizontal ? -1 : fila.implicitHeight

    Accessible.role: Accessible.ToolBar
    Accessible.name: "Barra"

    // --- Datos: apps fijadas y ventanas abiertas ---------------------------------
    TaskManager.VirtualDesktopInfo { id: escritorios }
    TaskManager.ActivityInfo { id: actividades }

    TaskManager.TasksModel {
        id: tareas
        groupMode: TaskManager.TasksModel.GroupApplications
        groupInline: false
        sortMode: TaskManager.TasksModel.SortManual
        launchInPlace: true
        separateLaunchers: false
        hideActivatedLaunchers: true
        filterByVirtualDesktop: true
        filterByScreen: false
        filterByActivity: true
        virtualDesktop: escritorios.currentDesktop
        activity: actividades.currentActivity
        screenGeometry: Plasmoid.containment.screenGeometry

        onLauncherListChanged: {
            Plasmoid.configuration.apps = launcherList
            raiz.publicarFijadas()
            raiz.recontar()
        }
        onCountChanged: { raiz.recontar(); refrescarMini.restart() }
        onDataChanged: raiz.recontar()
        Component.onCompleted: {
            launcherList = Plasmoid.configuration.apps
            raiz.publicarFijadas()
        }
    }

    function esFijada(i) {
        const idx = tareas.makeModelIndex(i)
        return tareas.data(idx, TaskManager.AbstractTasksModel.IsLauncher) === true
            || tareas.data(idx, TaskManager.AbstractTasksModel.HasLauncher) === true
    }

    function recontar() {
        let n = 0
        for (let i = 0; i < tareas.count; i++) {
            if (!esFijada(i))
                n++
        }
        abiertasSinFijar = n
    }

    // --- Fijar y quitar ------------------------------------------------------------------
    function decir(texto) {
        // Lector de pantalla: "<app> fijada en la Barra" / "<app> ya no está en la Barra"
        if (typeof raiz.Accessible.announce === "function")
            raiz.Accessible.announce(texto)
    }
    function fijar(url, nombre) {
        if (tareas.launcherPosition(url) !== -1)
            return
        if (lleno) {
            mostrarBarraLlena()
            return
        }
        tareas.requestAddLauncher(url)
        if (nombre)
            decir(nombre + " fijada en la Barra")
    }
    function quitar(url, nombre) {
        tareas.requestRemoveLauncher(url)
        if (nombre)
            decir(nombre + " ya no está en la Barra")
    }

    // Pedidos de Todas las apps (fijar o quitar). Llegan por el archivo compartido de Borealis
    // (las dos piezas viven en el mismo Plasma): "<hora> fijar|quitar applications:<id>".
    // También por la configuración de la Barra (borealis-barra pedir), para la terminal.
    property string ultimoPedido: ""
    function atenderPedido(texto) {
        if (!texto || texto === ultimoPedido)
            return
        ultimoPedido = texto
        const p = String(texto).split(" ")
        if (p.length < 3)
            return
        if (p[1] === "fijar")
            raiz.fijar(p[2], "")
        else if (p[1] === "quitar") {
            if (tareas.launcherList.length <= 1)
                raiz.mostrarAviso("Deja al menos una app a la mano.")
            else
                raiz.quitar(p[2], "")
        }
    }
    Timer {
        interval: 120
        running: true
        repeat: true
        // Al arrancar, el último pedido guardado ya se atendió en la sesión anterior: se anota y no se repite
        property bool listo: false
        onTriggered: {
            const v = String(compartido.value("barraPedido", ""))
            if (!listo) {
                raiz.ultimoPedido = v
                listo = true
                return
            }
            raiz.atenderPedido(v)
        }
    }
    Connections {
        target: Plasmoid.configuration
        function onPedidoChanged() { Qt.callLater(() => raiz.atenderPedido(String(Plasmoid.configuration.pedido || ""))) }
    }
    // Todas las apps lee de aquí las apps fijadas (para sus checks y su menú)
    function publicarFijadas() {
        compartido.setValue("fijadas", tareas.launcherList.join("\n"))
    }

    // Lo usa el panel de apps de Plasma (su menú "fijar") para hablar con la Barra
    function hasLauncher(url) { return tareas.launcherPosition(url) !== -1 }
    function addLauncher(url) { fijar(url, "") }
    function removeLauncher(url) { quitar(url, "") }

    function activar(i, m, pieza) {
        const idx = tareas.makeModelIndex(i)
        if (m.IsLauncher === true) {
            tareas.requestActivate(idx)                 // abre la app
        } else if (m.ChildCount > 1) {
            if (pieza && pieza.ratonEncima) {
                pedirMiniaturas(pieza, i, true)         // varias ventanas: la lista, de una vez
            } else {
                // Con teclado: cada "Enter" pasa a la siguiente ventana de la app
                const lista = ventanasDe(i)
                let actual = -1
                for (let k = 0; k < lista.length; k++) {
                    if (lista[k].alFrente)
                        actual = k
                }
                tareas.requestActivate(lista[(actual + 1) % lista.length].indice)
            }
        } else if (m.IsActive === true) {
            if (pieza && pieza.publicarLugar)
                pieza.publicarLugar()                   // que la ventana sepa a dónde viajar
            tareas.requestToggleMinimized(idx)          // ya al frente: se minimiza
        } else {
            tareas.requestActivate(idx)                 // al frente
        }
    }

    // --- Miniaturas: pasar el ratón (o el foco) por una app abierta (ficha § 5 y § 6) --------
    property Item miniDe: null
    property int miniFila: -1
    property var miniVentanas: []

    // Las ventanas de la app de esa fila: [{indice, titulo, uuid, alFrente, icono}]
    function ventanasDe(fila) {
        const lista = []
        const padre = tareas.makeModelIndex(fila)
        if (tareas.data(padre, TaskManager.AbstractTasksModel.IsWindow) !== true)
            return lista
        const hijos = tareas.data(padre, TaskManager.AbstractTasksModel.ChildCount) || 0
        const una = (idx) => lista.push(datosDe(idx))
        if (hijos > 1) {
            for (let k = 0; k < hijos; k++)
                una(tareas.makeModelIndex(fila, k))
        } else {
            una(padre)
        }
        return lista
    }

    function datosDe(idx) {
        const ids = tareas.data(idx, TaskManager.AbstractTasksModel.WinIdList) || []
        return {
            indice: idx,
            titulo: tareas.data(idx, Qt.DisplayRole) || "",
            app: tareas.data(idx, TaskManager.AbstractTasksModel.AppName) || "",
            uuid: ids.length > 0 ? String(ids[0]) : "",
            id: ids.length > 0 ? String(ids[0]).replace(/[{}]/g, "").toLowerCase() : "",
            alFrente: tareas.data(idx, TaskManager.AbstractTasksModel.IsActive) === true,
            icono: tareas.data(idx, Qt.DecorationRole)
        }
    }
    // Una ventana abierta por su identificador (en cualquier app de la Barra)
    function buscarVentana(id) {
        for (let f = 0; f < tareas.count; f++) {
            const padre = tareas.makeModelIndex(f)
            if (tareas.data(padre, TaskManager.AbstractTasksModel.IsWindow) !== true)
                continue
            const hijos = tareas.data(padre, TaskManager.AbstractTasksModel.ChildCount) || 0
            const indices = []
            if (hijos > 1) {
                for (let k = 0; k < hijos; k++)
                    indices.push(tareas.makeModelIndex(f, k))
            } else {
                indices.push(padre)
            }
            for (const idx of indices) {
                const d = datosDe(idx)
                if (d.id === id)
                    return d
            }
        }
        return null
    }

    // --- Grupo de dos ventanas (ficha os-ventanas § 5): la pieza de las ventanas escribe en
    // "grupo" qué dos ventanas lo forman. Al pasar el ratón por una de ellas, la tarjeta muestra
    // "<app> + <app>" (el grupo) y "Solo <app>".
    property var miniGrupo: null        // {izquierda, derecha, esta} o null
    function grupoPara(lista) {
        const partes = String(Plasmoid.configuration.grupo || "").split(" ").filter(x => x)
        if (partes.length !== 2)
            return null
        for (const v of lista) {
            const lado = partes.indexOf(v.id)
            if (lado < 0)
                continue
            const otra = buscarVentana(partes[1 - lado])
            if (!otra)
                return null
            return { izquierda: lado === 0 ? v : otra, derecha: lado === 0 ? otra : v, esta: v, otra: otra }
        }
        return null
    }
    // Clic en el grupo: primero la compañera y luego esta (las dos quedan arriba, cada una en su lado)
    function elegirGrupo(g) {
        tareas.requestActivate(g.otra.indice)
        traerDespues.indice = g.esta.indice
        traerDespues.restart()
        cerrarMiniaturas()
    }
    // "Solo <app>": la pieza de las ventanas no sube a la compañera esta vez
    function elegirSola(v) {
        ejecutar.connectSource("dbus-send --session --type=method_call --dest=org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut 'string:Borealis acomodar: solo una'")
        traerDespues.indice = v.indice
        traerDespues.restart()
        cerrarMiniaturas()
    }
    Timer {
        id: traerDespues
        property var indice
        interval: 150
        onTriggered: tareas.requestActivate(indice)
    }

    function pedirMiniaturas(pieza, fila, yaMismo) {
        ocultarEtiqueta()
        finMini.stop()
        miniDe = pieza
        miniFila = fila
        if (yaMismo || miniaturas.visible) {
            esperaMini.stop()
            abrirMiniaturas()
        } else {
            esperaMini.restart()
        }
    }
    function abrirMiniaturas() {
        if (!miniDe || miniFila < 0)
            return
        const lista = ventanasDe(miniFila)
        miniGrupo = grupoPara(lista)
        miniVentanas = lista
        miniaturas.visible = miniVentanas.length > 0
    }
    // Se van 300 ms después de que el ratón sale (si entra a la miniatura, se quedan)
    function soltarMiniaturas(pieza) {
        if (pieza && pieza !== miniDe)
            return
        esperaMini.stop()
        if (miniaturas.visible)
            finMini.restart()
    }
    function cerrarMiniaturas() {
        esperaMini.stop()
        finMini.stop()
        miniaturas.visible = false
        miniVentanas = []
        miniGrupo = null
    }
    Timer { id: esperaMini; interval: 500; onTriggered: raiz.abrirMiniaturas() }
    Timer {
        id: finMini
        interval: 300
        onTriggered: {
            const enLaApp = raiz.miniDe && (raiz.miniDe.ratonEncima || raiz.miniDe.activeFocus)
            if (sobreMini.hovered || enLaApp)
                return
            raiz.cerrarMiniaturas()
        }
    }
    // Si se abre o se cierra una ventana mientras se ven, la lista se pone al día
    Timer {
        id: refrescarMini
        interval: 80
        onTriggered: if (miniaturas.visible) raiz.abrirMiniaturas()
    }

    PlasmaCore.Dialog {
        id: miniaturas
        visualParent: raiz.miniDe
        location: Plasmoid.location
        type: PlasmaCore.Dialog.Tooltip
        backgroundHints: PlasmaCore.Dialog.NoBackground
        flags: Qt.WindowDoesNotAcceptFocus | Qt.FramelessWindowHint
        hideOnWindowDeactivate: false

        mainItem: Item {
            // 12 px por encima de la Barra
            width: tarjeta.width
            height: tarjeta.height + 12

            HoverHandler {
                id: sobreMini
                onHoveredChanged: {
                    if (hovered)
                        finMini.stop()
                    else
                        finMini.restart()
                }
            }

            Rectangle {
                id: tarjeta
                width: filaMini.implicitWidth + 20
                height: filaMini.implicitHeight + 20
                radius: 22
                color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.92)
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.14)

                Row {
                    id: filaMini
                    x: 10
                    y: 10
                    spacing: 10
                    GrupoMini {
                        visible: !!raiz.miniGrupo
                        izquierda: raiz.miniGrupo ? raiz.miniGrupo.izquierda : null
                        derecha: raiz.miniGrupo ? raiz.miniGrupo.derecha : null
                        onElegido: raiz.elegirGrupo(raiz.miniGrupo)
                    }
                    Repeater {
                        model: raiz.miniVentanas
                        delegate: VentanaMini {
                            required property var modelData
                            readonly property bool agrupada: !!raiz.miniGrupo && raiz.miniGrupo.esta.id === modelData.id
                            uuid: modelData.uuid
                            titulo: agrupada ? (modelData.app || modelData.titulo) : modelData.titulo
                            icono: modelData.icono
                            alFrente: modelData.alFrente
                            onElegida: {
                                if (agrupada) {
                                    raiz.elegirSola(modelData)
                                    return
                                }
                                tareas.requestActivate(modelData.indice)
                                raiz.cerrarMiniaturas()
                            }
                            onCerrar: tareas.requestClose(modelData.indice)
                        }
                    }
                }
            }
        }
    }

    // --- Todas las apps (provisional: el panel de apps de Plasma hasta su ficha) ---------
    P5Support.DataSource {
        id: ejecutar
        engine: "executable"
        connectedSources: []
        onNewData: (fuente, datos) => disconnectSource(fuente)
    }
    // El "+" abre Todas las apps en el modo fijar ("Tus apps a la mano"): se lo dice por el
    // archivo compartido de Borealis (las dos piezas viven en el mismo Plasma) y la abre.
    Settings {
        id: compartido
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/borealis-aura.conf"
        category: "Aura"
    }
    // Conoce Borealis: cuántos de sus 10 pasos lleva, para el aro de su icono (ficha os-bienvenida § 9).
    // Lo escribe la app; -1 = terminada (sin aro).
    property int conoceHechos: -1
    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            compartido.sync()           // lo escribe otro programa: se vuelve a leer el archivo
            const v = parseInt(compartido.value("conoceHechos", -1))
            raiz.conoceHechos = isNaN(v) ? -1 : Math.min(10, v)
        }
    }

    // Un clic en la Barra le avisa a los iconos del escritorio que quiten su elección
    TapHandler {
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        gesturePolicy: TapHandler.DragThreshold
        grabPermissions: PointerHandler.CanTakeOverFromAnything | PointerHandler.ApprovesTakeOverByAnything
        onPressedChanged: if (pressed) compartido.setValue("clicEnBarra", String(Date.now()))
    }
    function abrirTodasLasApps(modo) {
        compartido.setValue("todasPedido", (modo || "todas") + " " + Date.now())
        ejecutar.connectSource("dbus-send --session --type=method_call --dest=org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.activateLauncherMenu")
    }

    // --- Etiqueta emergente Borealis: el nombre, a los 0,5 s (ficha § 5) ---------------------
    property Item etiquetaDe: null
    property string etiquetaTexto: ""

    function pedirEtiqueta(pieza, texto) {
        if (!texto)
            return
        etiquetaDe = pieza
        etiquetaTexto = texto
        if (etiqueta.visible)
            return                      // ya hay una a la vista: cambia de app sin esperar
        esperaEtiqueta.restart()
    }
    function ocultarEtiqueta(pieza) {
        if (pieza && pieza !== etiquetaDe)
            return
        esperaEtiqueta.stop()
        etiqueta.visible = false
    }
    Timer {
        id: esperaEtiqueta
        interval: 500
        onTriggered: if (raiz.etiquetaDe) etiqueta.visible = true
    }

    PlasmaCore.Dialog {
        id: etiqueta
        visualParent: raiz.etiquetaDe
        location: Plasmoid.location
        type: PlasmaCore.Dialog.Tooltip
        backgroundHints: PlasmaCore.Dialog.NoBackground
        flags: Qt.WindowDoesNotAcceptFocus | Qt.WindowTransparentForInput | Qt.FramelessWindowHint
        hideOnWindowDeactivate: false

        mainItem: Item {
            // aire para la sombra a los lados y arriba; 8 px por encima de la Barra
            width: pastilla.width + 48
            height: pastilla.height + 24 + 8

            Rectangle {
                id: pastilla
                x: 24
                y: 24
                width: textoEtiqueta.implicitWidth + 30       // relleno 8 × 15
                height: textoEtiqueta.implicitHeight + 16
                radius: height / 2
                color: "#2a2430"
                border.width: 1
                border.color: Qt.rgba(183 / 255, 156 / 255, 254 / 255, 0.65)   // énfasis (Lily) al 65 %
                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: Qt.rgba(0, 0, 0, 0.65)
                    shadowVerticalOffset: 12
                    shadowBlur: 1.0
                    blurMax: 32
                }
                Text {
                    id: textoEtiqueta
                    anchors.centerIn: parent
                    text: raiz.etiquetaTexto
                    font.family: "Montserrat"
                    font.pixelSize: 13
                    font.weight: Grosor.contenido
                    color: "white"
                }
            }
        }
    }

    // --- "La Barra está llena…": sobre la Barra, centrado, Melon 15/600, 1,8 s, con fundido ---
    // Aviso en Melon sobre la Barra (1,8 s): Barra llena o última app
    property string textoAviso: "La Barra está llena. Quita una app de la Barra para hacerle espacio a otra."
    function mostrarBarraLlena() {
        mostrarAviso("La Barra está llena. Quita una app de la Barra para hacerle espacio a otra.")
    }
    function mostrarAviso(texto) {
        textoAviso = texto
        decir(texto)
        ocultarEtiqueta()
        avisoLlena.visible = true
        textoLlena.opacity = 1
        finLlena.restart()
    }
    Timer {
        id: finLlena
        interval: 1800
        onTriggered: {
            textoLlena.opacity = 0
            cerrarLlena.restart()
        }
    }
    Timer { id: cerrarLlena; interval: 220; onTriggered: avisoLlena.visible = false }

    PlasmaCore.Dialog {
        id: avisoLlena
        visualParent: raiz
        location: Plasmoid.location
        type: PlasmaCore.Dialog.Tooltip
        backgroundHints: PlasmaCore.Dialog.NoBackground
        flags: Qt.WindowDoesNotAcceptFocus | Qt.WindowTransparentForInput | Qt.FramelessWindowHint
        hideOnWindowDeactivate: false

        mainItem: Item {
            width: textoLlena.implicitWidth + 32
            height: textoLlena.implicitHeight + 24
            Text {
                id: textoLlena
                anchors.centerIn: parent
                opacity: 0
                Behavior on opacity { NumberAnimation { duration: 200 } }
                text: raiz.textoAviso
                font.family: "Montserrat"
                font.pixelSize: 15
                font.weight: Grosor.contenido
                color: "#fe9565"
                Accessible.role: Accessible.AlertMessage
                Accessible.name: text
            }
        }
    }

    // --- Teclado ------------------------------------------------------------------------
    function fichasVisibles() {
        const lista = []
        for (let i = 0; i < fila.children.length; i++) {
            const c = fila.children[i]
            if (c.visible && c.activeFocusOnTab)
                lista.push(c)
        }
        return lista
    }

    function navegar(desde, e) {
        const atras = horizontal ? Qt.Key_Left : Qt.Key_Up
        const adelante = horizontal ? Qt.Key_Right : Qt.Key_Down
        if (e.key === Qt.Key_Escape) {
            soltarTeclado(desde)
            e.accepted = true
            return
        }
        if (e.key !== atras && e.key !== adelante)
            return
        e.accepted = true
        const lista = fichasVisibles()
        const pos = lista.indexOf(desde)
        const destino = lista[pos + (e.key === adelante ? 1 : -1)]
        if (destino)
            destino.forceActiveFocus(Qt.TabFocusReason)
    }

    // Plasma le da el teclado a una barra cuando la barra completa (su "contenedor")
    // pide recibirlo, igual que con su atajo para ir al panel.
    function pedirTeclado() {
        Plasmoid.status = PlasmaCore.Types.AcceptingInputStatus
        if (Plasmoid.containment)
            Plasmoid.containment.status = PlasmaCore.Types.AcceptingInputStatus
    }
    function soltarTeclado(desde) {
        ocultarEtiqueta()
        cerrarMiniaturas()
        if (desde)
            desde.focus = false
        Plasmoid.status = PlasmaCore.Types.PassiveStatus
        if (Plasmoid.containment)
            Plasmoid.containment.status = PlasmaCore.Types.PassiveStatus
    }

    // Tecla del logo + "T": la Barra pide el teclado y el foco va a la primera app fijada
    Connections {
        target: Plasmoid
        function onActivated() {
            raiz.pedirTeclado()
            enfocarPrimera.restart()
        }
    }
    // Pequeña espera para que la ventana de la Barra reciba el teclado antes de enfocar
    Timer {
        id: enfocarPrimera
        interval: 60
        onTriggered: {
            const lista = raiz.fichasVisibles()
            if (lista.length > 0)
                lista[0].forceActiveFocus(Qt.TabFocusReason)
        }
    }

    // Arrastrar una app desde Todas las apps hasta la Barra la fija
    DropArea {
        anchors.fill: parent
        onDropped: (d) => {
            if (!d.hasUrls)
                return
            for (let i = 0; i < d.urls.length; i++) {
                if (d.urls[i].toString().endsWith(".desktop"))
                    raiz.fijar(d.urls[i], "")
            }
            d.acceptProposedAction()
        }
    }

    // --- "Se esconde sola" (ficha § 8): Plasma esconde la Barra cuando una ventana la toca; en el
    // borde queda la línea aurora de 2 × 400 con el degradado al 90 %. -----------------------
    readonly property bool seEscondeSola: Plasmoid.configuration.seEscondeSola
    TaskManager.TasksModel {
        id: ventanasCerca
        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByVirtualDesktop: true
        filterByScreen: true
        filterByActivity: true
        virtualDesktop: escritorios.currentDesktop
        activity: actividades.currentActivity
        screenGeometry: Plasmoid.containment.screenGeometry
        onCountChanged: revisarToque.restart()
        onDataChanged: revisarToque.restart()
    }
    property bool tocada: false
    Timer {
        id: revisarToque
        interval: 120
        onTriggered: {
            const g = Plasmoid.containment.screenGeometry
            const p = raiz.mapToGlobal(0, 0)
            // La franja de la Barra: de su borde de arriba hasta el borde de la pantalla
            const arriba = Math.min(p.y, g.y + g.height - 90)
            let t = false
            for (let i = 0; i < ventanasCerca.count; i++) {
                const idx = ventanasCerca.makeModelIndex(i)
                if (ventanasCerca.data(idx, TaskManager.AbstractTasksModel.IsMinimized) === true)
                    continue
                const r = ventanasCerca.data(idx, TaskManager.AbstractTasksModel.Geometry)
                if (r && r.width > 0 && r.y + r.height > arriba) {
                    t = true
                    break
                }
            }
            raiz.tocada = t
        }
    }
    HoverHandler { id: ratonEnBarra }
    // La línea se ve mientras la Barra está escondida (una ventana la toca y el ratón no está en ella)
    readonly property bool conLinea: seEscondeSola && tocada && !ratonEnBarra.hovered
                                     && !miniaturas.visible && Plasmoid.location === PlasmaCore.Types.BottomEdge
    Window {
        id: ventanaLinea
        visible: raiz.conLinea
        width: 400
        height: 2
        color: "transparent"
        flags: Qt.FramelessWindowHint | Qt.WindowTransparentForInput | Qt.WindowDoesNotAcceptFocus
        LayerShell.Window.scope: "borealis-barra-linea"
        LayerShell.Window.layer: LayerShell.Window.LayerOverlay
        LayerShell.Window.anchors: LayerShell.Window.AnchorBottom
        LayerShell.Window.exclusionZone: -1
        LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone
        LayerShell.Window.activateOnShow: false
        Rectangle {
            anchors.fill: parent
            radius: 1
            opacity: 0.9
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Tema.uno }
                GradientStop { position: 0.55; color: Tema.medio }
                GradientStop { position: 1; color: Tema.dos }
            }
        }
    }

    // --- Reserva de la Barra flotante (ficha § 8): una ventana maximizada llega hasta 12 (Normal)
    // u 8 (Compacto) por encima de la Barra, nunca debajo. Plasma solo reserva el alto de la
    // Barra (64 o 52), no la separación a los bordes; esta ventana invisible reserva el resto
    // (14 + 12 = 26, o 12 + 8 = 20). Va en la capa del fondo para que KWin la cuente después
    // de la Barra y no la empuje hacia arriba.
    Window {
        id: ventanaReserva
        visible: !raiz.seEscondeSola && Plasmoid.location === PlasmaCore.Types.BottomEdge
        width: 1
        height: 1
        color: "transparent"
        flags: Qt.FramelessWindowHint | Qt.WindowTransparentForInput | Qt.WindowDoesNotAcceptFocus
        LayerShell.Window.scope: "borealis-barra-reserva"
        LayerShell.Window.layer: LayerShell.Window.LayerBackground
        LayerShell.Window.anchors: LayerShell.Window.AnchorBottom | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight
        LayerShell.Window.exclusionZone: raiz.compacto ? 20 : 26
        LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone
        LayerShell.Window.activateOnShow: false
    }

    // --- La fila: separador · apps fijadas · "+" · separador · abiertas sin fijar -------
    Grid {
        id: fila
        anchors.verticalCenter: raiz.horizontal ? parent.verticalCenter : undefined
        anchors.horizontalCenter: raiz.horizontal ? undefined : parent.horizontalCenter
        columns: raiz.horizontal ? 1000 : 1
        spacing: raiz.separacion
        verticalItemAlignment: Grid.AlignVCenter
        horizontalItemAlignment: Grid.AlignHCenter

        // Las demás apps se corren con 200 ms, curva de entrada
        move: Transition {
            NumberAnimation {
                properties: "x,y"
                duration: 200
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1]
            }
        }

        // Separador entre el logo y las apps
        Rectangle {
            width: raiz.horizontal ? 1 : 30
            height: raiz.horizontal ? 30 : 1
            color: Qt.rgba(1, 1, 1, 0.14)
        }

        Repeater {
            model: tareas
            delegate: FichaApp { barra: raiz; seccionFijadas: true }
        }

        // "+": desaparece cuando la Barra se llena
        Ficha {
            id: botonMas
            visible: !raiz.lleno
            lado: raiz.lado
            circular: raiz.circular
            punteada: true
            nombre: "Fijar apps"
            onClic: {
                raiz.ocultarEtiqueta()
                raiz.abrirTodasLasApps("fijar")
            }
            onTecla: (e) => raiz.navegar(botonMas, e)
            readonly property bool pideEtiqueta: ratonEncima || activeFocus
            onPideEtiquetaChanged: {
                if (pideEtiqueta)
                    raiz.pedirEtiqueta(botonMas, nombre)
                else
                    raiz.ocultarEtiqueta(botonMas)
            }
        }

        // Separador antes de las apps abiertas sin fijar (solo si hay)
        Rectangle {
            visible: raiz.abiertasSinFijar > 0
            width: raiz.horizontal ? 1 : 30
            height: raiz.horizontal ? 30 : 1
            color: Qt.rgba(1, 1, 1, 0.14)
        }

        Repeater {
            model: tareas
            delegate: FichaApp { barra: raiz; seccionFijadas: false }
        }
    }
}
