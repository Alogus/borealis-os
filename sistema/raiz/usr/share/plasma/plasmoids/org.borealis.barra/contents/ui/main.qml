/*
 * Borealis OS · La Barra (ficha docs/entregas/os-barra.md)
 * Alfa 0.2: apps fijadas, "+", apps abiertas sin fijar, menús, mover y teclado.
 * Usa por debajo la librería de tareas de Plasma (la misma del gestor de tareas).
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: raiz

    readonly property bool horizontal: Plasmoid.formFactor !== PlasmaCore.Types.Vertical
    // Cupo de apps fijadas = columnas de la distribución de Todas las apps (Equilibrada: 8)
    readonly property int cupo: 8
    readonly property bool lleno: tareas.launcherList.length >= cupo
    // El aro de foco solo aparece mientras la persona usa el teclado
    property bool usandoTeclado: false
    property int abiertasSinFijar: 0
    // Para las fichas (viven en su propio archivo y no ven los nombres de este)
    readonly property var modelo: tareas
    readonly property Item contenedor: fila

    preferredRepresentation: fullRepresentation
    activationTogglesExpanded: false
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.constraintHints: Plasmoid.CanFillArea

    Layout.fillWidth: horizontal
    Layout.fillHeight: !horizontal
    Layout.minimumWidth: horizontal ? fila.implicitWidth : 46
    Layout.minimumHeight: horizontal ? 46 : fila.implicitHeight
    Layout.preferredWidth: Layout.minimumWidth
    Layout.preferredHeight: Layout.minimumHeight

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
            raiz.recontar()
        }
        onCountChanged: raiz.recontar()
        onDataChanged: raiz.recontar()
        Component.onCompleted: launcherList = Plasmoid.configuration.apps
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

    // Lo usan Todas las apps de Plasma y el menú de apps ("Fijar") para hablar con la Barra
    function hasLauncher(url) { return tareas.launcherPosition(url) !== -1 }
    function addLauncher(url) { if (!lleno) tareas.requestAddLauncher(url) }
    function removeLauncher(url) { tareas.requestRemoveLauncher(url) }

    // Iconos de trazo de las apps de Borealis (lienzo, frame 1)
    function iconoPropio(appId) {
        const id = (appId || "").toLowerCase()
        if (id.indexOf("dolphin") !== -1) return Qt.resolvedUrl("../icons/archivos.svg")
        if (id.indexOf("firefox") !== -1) return Qt.resolvedUrl("../icons/navegador.svg")
        if (id.indexOf("discover") !== -1) return Qt.resolvedUrl("../icons/tienda.svg")
        return ""
    }

    function activar(i, m) {
        const idx = tareas.makeModelIndex(i)
        if (m.IsLauncher === true) {
            tareas.requestActivate(idx)                 // abre la app
        } else if (m.IsActive === true && !(m.ChildCount > 1)) {
            tareas.requestToggleMinimized(idx)          // ya al frente: se minimiza
        } else {
            tareas.requestActivate(idx)                 // al frente
        }
    }

    // --- Todas las apps (provisional: el panel de apps de Plasma hasta la Alfa 0.4) -----
    P5Support.DataSource {
        id: ejecutar
        engine: "executable"
        connectedSources: []
        onNewData: (fuente, datos) => disconnectSource(fuente)
    }
    function abrirTodasLasApps() {
        ejecutar.connectSource("dbus-send --session --type=method_call --dest=org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.activateLauncherMenu")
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
        usandoTeclado = true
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
        usandoTeclado = false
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
            raiz.usandoTeclado = true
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

    HoverHandler {
        onHoveredChanged: if (hovered) raiz.usandoTeclado = false
    }

    // Arrastrar una app desde Todas las apps hasta la Barra la fija
    DropArea {
        anchors.fill: parent
        onDropped: (d) => {
            if (!d.hasUrls)
                return
            for (let i = 0; i < d.urls.length; i++) {
                const u = d.urls[i].toString()
                if (u.endsWith(".desktop") && !raiz.lleno)
                    tareas.requestAddLauncher(d.urls[i])
            }
            d.acceptProposedAction()
        }
    }

    // --- La fila: separador · apps fijadas · "+" · separador · abiertas sin fijar -------
    Grid {
        id: fila
        anchors.verticalCenter: raiz.horizontal ? parent.verticalCenter : undefined
        anchors.horizontalCenter: raiz.horizontal ? undefined : parent.horizontalCenter
        columns: raiz.horizontal ? 1000 : 1
        spacing: 10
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

        Ficha {
            id: botonMas
            punteada: true
            nombre: "Fijar apps"
            teclado: raiz.usandoTeclado
            onClic: raiz.abrirTodasLasApps()
            onTecla: (e) => raiz.navegar(botonMas, e)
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
