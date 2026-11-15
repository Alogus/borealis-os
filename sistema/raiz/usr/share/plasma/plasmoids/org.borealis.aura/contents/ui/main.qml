/*
 * Borealis OS · Aura (ficha docs/entregas/os-aura.md)
 * Una sola pieza que vive en dos lugares:
 *   - en el escritorio (arriba a la izquierda): Aura completa, hora · fecha;
 *   - en la Barra: solo hora y fecha, y solo cuando una ventana tapa la Aura de arriba.
 * Alfa 0.3, parte 1: hora, fecha, saludo, Aura ampliada, avisos y No molestar.
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons
import org.kde.notificationmanager as NotificationManager
import org.kde.taskmanager as TaskManager
import org.kde.plasma.private.kicker as Kicker
import org.kde.plasma.private.mpris as Mpris

PlasmoidItem {
    id: raiz

    // --- Dónde vive ------------------------------------------------------------------
    readonly property bool enBarra: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
                                 || Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    // Con "Reducir movimiento" (animaciones de Plasma apagadas) todo pasa con un fundido
    readonly property bool sinMovimiento: Kirigami.Units.longDuration <= 1

    // --- Hora y fecha ----------------------------------------------------------------
    property date ahora: new Date()
    readonly property string hora: Qt.formatTime(ahora, "H:mm")
    readonly property string fechaLarga: ahora.toLocaleDateString(Qt.locale(), "dddd d 'de' MMMM")
    readonly property string fechaCorta: ahora.toLocaleDateString(Qt.locale(), "ddd d").replace(".", "")

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: raiz.ahora = new Date()
    }

    // --- Saludo al entrar (primer inicio de sesión del día, 2,5 s) ---------------------
    KCoreAddons.KUser { id: persona }
    readonly property string nombre: {
        const completo = (persona.fullName || persona.loginName || "").trim()
        return completo.split(" ")[0]
    }
    property string saludo: ""

    function saludar() {
        if (enBarra || !Plasmoid.configuration.saludo)
            return
        const hoy = Qt.formatDate(new Date(), "yyyy-MM-dd")
        if (Plasmoid.configuration.ultimoSaludo === hoy)
            return
        Plasmoid.configuration.ultimoSaludo = hoy
        const h = new Date().getHours()
        const parte = (h >= 5 && h < 12) ? "Buenos días" : (h >= 12 && h < 19) ? "Buenas tardes" : "Buenas noches"
        saludo = nombre ? parte + ", " + nombre : parte
        finSaludo.restart()
    }
    Timer { id: finSaludo; interval: 2500; onTriggered: raiz.saludo = "" }
    Component.onCompleted: {
        saludar()
        ajustarAvisos()
    }

    // Provisional hasta el Servicio Aura: los avisos de Plasma salen arriba a la izquierda,
    // desde el lugar de Aura, y duran 6 s (ficha § 5: Normal 6 s).
    function ajustarAvisos() {
        if (enBarra)
            return
        let cambio = false
        if (ajustesAvisos.popupPosition !== NotificationManager.Settings.TopLeft) {
            ajustesAvisos.popupPosition = NotificationManager.Settings.TopLeft
            cambio = true
        }
        if (ajustesAvisos.popupTimeout !== 6000) {
            ajustesAvisos.popupTimeout = 6000
            cambio = true
        }
        if (cambio)
            ajustesAvisos.save()
    }

    // --- No molestar ---------------------------------------------------------------------
    NotificationManager.Settings { id: ajustesAvisos }
    readonly property date noMolestarHasta: ajustesAvisos.notificationsInhibitedUntil
    readonly property bool noMolestar: !isNaN(noMolestarHasta) && noMolestarHasta > ahora
    readonly property string noMolestarQueda: {
        if (!noMolestar)
            return ""
        const min = Math.ceil((noMolestarHasta - ahora) / 60000)
        return min >= 60 ? "quedan " + Math.floor(min / 60) + " h " + (min % 60 ? (min % 60) + " min" : "")
                         : "quedan " + min + " min"
    }

    function activarNoMolestar(minutos) {
        let hasta = new Date()
        if (minutos > 0) {
            hasta = new Date(Date.now() + minutos * 60000)
        } else {
            // "Hasta mañana": hasta las 7:00
            hasta.setDate(hasta.getDate() + 1)
            hasta.setHours(7, 0, 0, 0)
        }
        ajustesAvisos.notificationsInhibitedUntil = hasta
        ajustesAvisos.save()
    }
    function terminarNoMolestar() {
        ajustesAvisos.notificationsInhibitedUntil = undefined
        ajustesAvisos.revokeApplicationInhibitions()
        ajustesAvisos.save()
    }

    // --- Avisos (la lista de Aura ampliada) -------------------------------------------------
    NotificationManager.Notifications {
        id: avisos
        showExpired: true
        showDismissed: true
        showJobs: false
        showNotifications: true
        groupMode: NotificationManager.Notifications.GroupDisabled
        sortMode: NotificationManager.Notifications.SortByDate
    }
    readonly property var modeloAvisos: avisos
    // Hay un aviso en pantalla (no vencido): la Aura de arriba se esconde mientras tanto,
    // porque el aviso sale desde su lugar. En No molestar los avisos no salen.
    readonly property bool avisoEnPantalla: avisos.activeNotificationsCount > 0 && !noMolestar

    function abrirAviso(fila) {
        const idx = avisos.index(fila, 0)
        avisos.invokeDefaultAction(idx, NotificationManager.Notifications.Close)
        avisos.close(idx)
    }
    function quitarAviso(fila) { avisos.close(avisos.index(fila, 0)) }
    function limpiarAvisos() { avisos.clear(NotificationManager.Notifications.ClearExpired) }

    function haceCuanto(fecha) {
        const min = Math.floor((ahora - fecha) / 60000)
        if (isNaN(min) || min < 1) return "ahora"
        if (min < 60) return min + " min"
        const h = Math.floor(min / 60)
        if (h < 24) return h + " h"
        return h < 48 ? "ayer" : Qt.formatDate(fecha, "d MMM")
    }

    // --- Lo que suena (MPRIS: cualquier reproductor) -----------------------------------------
    Mpris.Mpris2Model { id: mpris }
    readonly property var reproductor: mpris.currentPlayer
    readonly property bool suena: !!reproductor && reproductor.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property string cancion: reproductor ? (reproductor.track || "") : ""
    readonly property string artista: reproductor ? (reproductor.artist || "") : ""
    // Hay música "en curso" si suena o está en pausa con una canción cargada
    readonly property bool hayMusica: !!reproductor && cancion !== ""
        && reproductor.playbackStatus !== Mpris.PlaybackStatus.Stopped
    readonly property string queSuena: artista ? cancion + " · " + artista : cancion

    // --- Tareas en curso (las que informan su progreso a KDE) --------------------------------
    NotificationManager.Notifications {
        id: trabajos
        showNotifications: false
        showJobs: true
        showExpired: false
        showDismissed: true
        groupMode: NotificationManager.Notifications.GroupDisabled
    }
    readonly property var modeloTareas: trabajos
    readonly property int tareasActivas: trabajos.activeJobsCount
    readonly property real progreso: trabajos.jobsPercentage / 100

    // --- ¿Una ventana tapa la Aura de arriba? Entonces Aura baja a la Barra -----------------
    TaskManager.VirtualDesktopInfo { id: escritorios }
    TaskManager.ActivityInfo { id: actividades }
    TaskManager.TasksModel {
        id: ventanas
        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByVirtualDesktop: true
        filterByScreen: true
        filterByActivity: true
        virtualDesktop: escritorios.currentDesktop
        activity: actividades.currentActivity
        screenGeometry: Plasmoid.containment.screenGeometry
        onCountChanged: revisar.restart()
        onDataChanged: revisar.restart()
    }
    property bool tapada: false
    Timer {
        id: revisar
        interval: 120
        onTriggered: {
            const g = Plasmoid.containment.screenGeometry
            // Lugar de la Aura de arriba: (64, 28), alto 52
            const zx = g.x + 64, zy = g.y + 28, zw = 420, zh = 52
            let t = false
            for (let i = 0; i < ventanas.count; i++) {
                const idx = ventanas.makeModelIndex(i)
                if (ventanas.data(idx, TaskManager.AbstractTasksModel.IsMinimized) === true)
                    continue
                const r = ventanas.data(idx, TaskManager.AbstractTasksModel.Geometry)
                if (!r || r.width <= 0)
                    continue
                if (r.x < zx + zw && r.x + r.width > zx && r.y < zy + zh && r.y + r.height > zy) {
                    t = true
                    break
                }
            }
            raiz.tapada = t
        }
    }

    // --- Aura ampliada (clic en Aura o tecla del logo + N) ---------------------------------
    function alternarAmpliada() {
        if (ventanaAmpliada.visible)
            ampliada.cerrar()
        else
            abrirAmpliada()
    }
    function abrirAmpliada() {
        const g = Plasmoid.containment.screenGeometry
        const p = pildora.mapToGlobal(0, 0)
        ampliada.desde = Qt.rect(p.x - g.x, p.y - g.y, pildora.width, pildora.height)
        ampliada.haciaArriba = enBarra
        ventanaAmpliada.toggle()
        ampliada.abrir()
    }

    Connections {
        target: Plasmoid
        function onActivated() { raiz.alternarAmpliada() }
    }

    Kicker.DashboardWindow {
        id: ventanaAmpliada
        visualParent: raiz
        backgroundColor: "transparent"
        keyEventProxy: ampliada
        onKeyEscapePressed: ampliada.cerrar()
        mainItem: Ampliada {
            id: ampliada
            aura: raiz
            onCerrada: if (ventanaAmpliada.visible) ventanaAmpliada.toggle()
        }
    }

    // --- Lo que se ve -----------------------------------------------------------------------
    preferredRepresentation: fullRepresentation
    activationTogglesExpanded: false
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    // En la Barra: ocupa lugar solo cuando Aura baja
    property real anchoEnBarra: enBarra && tapada ? pildora.implicitWidth : 0
    Layout.minimumWidth: vertical ? 46 : anchoEnBarra
    Layout.preferredWidth: Layout.minimumWidth
    Layout.maximumWidth: Layout.minimumWidth
    Layout.minimumHeight: vertical ? (tapada ? pildora.implicitHeight : 0) : 0
    Layout.preferredHeight: vertical ? Layout.minimumHeight : 46
    Behavior on anchoEnBarra {
        enabled: !raiz.sinMovimiento
        NumberAnimation { duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
    }

    clip: enBarra

    Accessible.role: Accessible.Button
    Accessible.name: "Aura, " + hora + ", " + fechaLarga
    Accessible.onPressAction: alternarAmpliada()

    Pildora {
        id: pildora
        aura: raiz
        enBarra: raiz.enBarra
        anchors.left: parent.left
        anchors.verticalCenter: raiz.enBarra ? parent.verticalCenter : undefined
        anchors.top: raiz.enBarra ? undefined : parent.top
        visible: !raiz.enBarra || raiz.tapada || raiz.anchoEnBarra > 1
        opacity: raiz.enBarra ? (raiz.tapada ? 1 : 0) : (ventanaAmpliada.visible || raiz.avisoEnPantalla ? 0 : 1)
        Behavior on opacity { NumberAnimation { duration: 200 } }
        onClic: raiz.alternarAmpliada()
    }
}
