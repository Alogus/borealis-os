/*
 * Borealis OS · Aura (ficha docs/fichas/os-aura.md, v2)
 * La voz de Borealis: un solo lugar que cuenta lo que pasa sin interrumpir.
 * Una sola pieza que vive en dos lugares: en el escritorio (arriba a la izquierda, tamaño fijo)
 * y en la Barra (solo cuando una ventana tapa la de arriba).
 * Entrega 1: Servicio Aura (recibe los avisos y lleva la fila de espera) + escalones 1 y 2
 * (reposo y línea). Entrega 2: perilla de canales (reposo · música · descarga · una por app con
 * avisos sin ver), canales de música y descarga. Se conserva de la v1: viaje a la Barra,
 * ampliada, No molestar, aro de progreso.
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons
import org.kde.notificationmanager as NotificationManager
import org.kde.taskmanager as TaskManager
import org.kde.layershell as LayerShell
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
    // Hora según la región (Colombia: "9:40 a. m."). Fecha: "Lun 16 Nov".
    readonly property string hora: ahora.toLocaleTimeString(Qt.locale(), Locale.ShortFormat)
    function tresLetras(formato) {
        const s = ahora.toLocaleDateString(Qt.locale(), formato).replace(".", "").substring(0, 3)
        return s.charAt(0).toUpperCase() + s.substring(1)
    }
    readonly property string fecha: tresLetras("ddd") + " " + ahora.getDate() + " " + tresLetras("MMM")
    readonly property string fechaLarga: ahora.toLocaleDateString(Qt.locale(), "dddd d 'de' MMMM")
    readonly property string fechaCorta: fecha

    // Tamaño: Normal o Compacto
    readonly property bool compacto: Plasmoid.configuration.compacto

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: raiz.ahora = new Date()
    }

    // --- Saludo: al iniciar sesión, cuando el escritorio terminó de cargar; dura 4,5 s --------
    KCoreAddons.KUser { id: persona }
    readonly property string nombre: {
        const completo = (persona.fullName || persona.loginName || "").trim()
        return completo.split(" ")[0]
    }
    property string saludo: ""

    function saludar() {
        if (!Plasmoid.configuration.saludo || !atiende)
            return
        const h = new Date().getHours()
        const parte = (h >= 5 && h < 12) ? "Buenos días" : (h >= 12 && h < 19) ? "Buenas tardes" : "Buenas noches"
        saludo = nombre ? parte + ", " + nombre : parte
        finSaludo.restart()
    }
    // Espera a que el escritorio termine de cargar
    Timer { id: esperaSaludo; interval: 3500; running: true; onTriggered: raiz.saludar() }
    Timer { id: finSaludo; interval: 4500; onTriggered: raiz.saludo = "" }

    // --- Servicio Aura: recibe los avisos del sistema y lleva la fila de espera -------------
    // Los avisos llegan por la librería de avisos de Plasma. Aura es quien los muestra:
    // las ventanitas de Plasma y su campana ya no están en la Barra.
    // Una sola Aura atiende a la vez: la de arriba si está a la vista; si no, la de la Barra.
    readonly property bool atiende: enBarra ? tapada : !tapada
    readonly property int tiempoAviso: Math.max(1000, Plasmoid.configuration.tiempoAvisos)
    readonly property var nombresTecnicos: ["notify-send", "notify-send.sh", "dunstify", "gdbus", "dbus-send"]

    NotificationManager.Notifications {
        id: entrantes
        showExpired: false
        showDismissed: false
        showJobs: false
        showNotifications: true
        groupMode: NotificationManager.Notifications.GroupDisabled
        sortMode: NotificationManager.Notifications.SortByDate
        sortOrder: Qt.AscendingOrder
        onCountChanged: if (count > 0) raiz.recibir()
    }
    // En esta versión de Plasma la cantidad no siempre avisa cuando llega uno nuevo (solo al
    // refrescar la lista, por ejemplo con un clic). Se escucha también la llegada de filas y,
    // como respaldo, se revisa cada medio segundo.
    Connections {
        target: entrantes
        function onRowsInserted() { Qt.callLater(raiz.recibir) }
    }
    Timer {
        interval: 500
        running: true
        repeat: true
        onTriggered: if (entrantes.rowCount() > 0) raiz.recibir()
    }

    // La fila de espera: copia de cada aviso que llegó y todavía no se ha mostrado
    property var fila: []
    // La línea que Aura está mostrando: {quien, mensaje, icono} o null
    property var linea: null
    // De 1 a 0: el borde se vacía con el tiempo del aviso
    property real tiempoRestante: 0
    property bool ratonEnAura: false

    function dato(fila, rol) { return entrantes.data(entrantes.index(fila, 0), rol) }
    function textoLimpio(s) { return String(s || "").replace(/<[^>]*>/g, "").replace(/\s+/g, " ").trim() }

    // Aura toma cada aviso apenas llega: guarda su copia y lo pasa de una vez a la lista.
    // Así Plasma no alcanza a mostrar su ventanita y el aviso no se pierde (queda en la ampliada).
    // Hay dos Auras (escritorio y Barra): las dos copian en el momento y solo después se pasa
    // a la lista, para que ninguna se lo quite a la otra.
    property var yaCopiados: ({})
    // Registro de diagnóstico (se quita cuando la fila de avisos quede probada)
    function anotar(texto) { console.warn("AuraBorealis " + (enBarra ? "[barra] " : "[arriba] ") + texto) }
    function recibir() {
        const nuevos = []
        const total = entrantes.rowCount()
        for (let i = 0; i < total; i++) {
            const id = dato(i, NotificationManager.Notifications.IdRole)
            if (yaCopiados[id])
                continue
            yaCopiados[id] = true
            const n = String(dato(i, NotificationManager.Notifications.ApplicationNameRole) || "").trim()
            const app = nombresTecnicos.indexOf(n.toLowerCase()) === -1 ? n : ""
            const resumen = textoLimpio(dato(i, NotificationManager.Notifications.SummaryRole))
            const cuerpo = textoLimpio(dato(i, NotificationManager.Notifications.BodyRole))
            nuevos.push({
                app: app,
                quien: cuerpo !== "" ? (resumen || app || "Aviso") : (app || "Aviso"),
                mensaje: cuerpo !== "" ? cuerpo : resumen,
                icono: String(dato(i, NotificationManager.Notifications.ApplicationIconNameRole)
                           || dato(i, NotificationManager.Notifications.IconNameRole) || "")
            })
        }
        if (nuevos.length === 0)
            return
        Qt.callLater(raiz.pasarALaLista)
        anotar("recibir: en el modelo=" + total + " nuevos=" + nuevos.length + " atiende=" + atiende
               + " tapada=" + tapada + " noMolestar=" + noMolestar + " sinVer=" + sinVer)
        // Solo la Aura que está a la vista los muestra. En No molestar no sale ninguna línea.
        if (!atiende || noMolestar || nuevos.length === 0)
            return
        fila = fila.concat(nuevos)
        // Se espera un momento corto: si llegan varios seguidos, se juntan en una sola línea
        juntar.restart()
    }
    Timer { id: juntar; interval: 300; onTriggered: raiz.revisarFila() }
    function pasarALaLista() {
        for (let i = entrantes.rowCount() - 1; i >= 0; i--)
            entrantes.expire(entrantes.index(i, 0))
    }

    function revisarFila() {
        anotar("revisarFila: fila=" + fila.length + " linea=" + (linea ? linea.quien : "ninguna")
               + " pausa=" + pausaEntreAvisos.running + " atiende=" + atiende)
        if (linea || pausaEntreAvisos.running || juntar.running || fila.length === 0)
            return
        if (!atiende || noMolestar) {
            fila = []
            return
        }
        const pendientes = fila.slice()
        if (pendientes.length > 3) {
            // Más de 3 seguidos: una sola línea
            linea = { quien: "Llegaron " + pendientes.length + " avisos", mensaje: "", icono: "" }
            fila = []
        } else {
            const primero = pendientes[0]
            // Varios de la misma app se juntan
            const mismos = primero.app !== "" ? pendientes.filter(a => a.app === primero.app) : [primero]
            if (mismos.length > 1) {
                linea = { quien: primero.app, mensaje: mismos.length + " mensajes nuevos", icono: primero.icono }
                fila = pendientes.filter(a => a.app !== primero.app)
            } else {
                linea = { quien: primero.quien, mensaje: primero.mensaje, icono: primero.icono, camino: primero.camino || "" }
                fila = pendientes.slice(1)
            }
        }
        direccion = 1          // el aviso rueda hasta Aura (entra desde abajo)
        tiempoRestante = 1
        cuenta.restart()
        anotar("muestra la línea: " + linea.quien + " · " + linea.mensaje + " (tiempo " + tiempoAviso + " ms, corriendo=" + cuenta.running + ")")
    }

    function terminarLinea() {
        anotar("terminarLinea: linea=" + (linea ? linea.quien : "ninguna") + " sinVer=" + sinVer)
        if (!linea)
            return
        cuenta.stop()
        direccion = -1         // y rueda de vuelta al canal donde estaba la persona
        linea = null
        tiempoRestante = 0
        brillo()
        pausaEntreAvisos.restart()
    }

    // El borde es el tiempo: se vacía en `tiempoAviso`; pasar el ratón lo detiene
    NumberAnimation {
        id: cuenta
        target: raiz
        property: "tiempoRestante"
        from: 1
        to: 0
        duration: raiz.tiempoAviso
        paused: running && raiz.ratonEnAura
        onFinished: raiz.terminarLinea()
    }
    Timer { id: pausaEntreAvisos; interval: 400; onTriggered: raiz.revisarFila() }
    onAtiendeChanged: {
        anotar("atiende cambió a " + atiende + " (tapada=" + tapada + ")")
        if (!atiende) {
            // La otra Aura queda a la vista: esta suelta lo que mostraba
            cuenta.stop()
            linea = null
            fila = []
            tiempoRestante = 0
        }
    }

    // Un solo brillo, nunca parpadeo: una pasada aurora por el borde al quedar avisos sin ver
    signal brilla()
    function brillo() {
        if (sinVer > 0 && !sinMovimiento)
            brilla()
    }

    // Avisos sin ver: el número junto a la hora
    readonly property int sinVer: avisos.unreadNotificationsCount
    function marcarVistos() { avisos.lastRead = undefined }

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

    // Avisos sin ver agrupados por app (un canal de la perilla por cada una), el más reciente primero
    property var appsSinVer: []
    function contarSinVer() {
        const grupos = {}
        const orden = []
        const visto = avisos.lastRead
        for (let i = 0; i < avisos.rowCount(); i++) {
            const idx = avisos.index(i, 0)
            if (avisos.data(idx, NotificationManager.Notifications.ReadRole) === true)
                continue
            const cuando = avisos.data(idx, NotificationManager.Notifications.UpdatedRole)
                        || avisos.data(idx, NotificationManager.Notifications.CreatedRole)
            if (visto && !isNaN(visto) && cuando && cuando <= visto)
                continue
            const n = String(avisos.data(idx, NotificationManager.Notifications.ApplicationNameRole) || "").trim()
            const app = nombresTecnicos.indexOf(n.toLowerCase()) === -1 ? n : ""
            const resumen = textoLimpio(avisos.data(idx, NotificationManager.Notifications.SummaryRole))
            const cuerpo = textoLimpio(avisos.data(idx, NotificationManager.Notifications.BodyRole))
            if (!grupos[app]) {
                grupos[app] = {
                    clave: app,
                    nombre: app || "Avisos",
                    icono: String(avisos.data(idx, NotificationManager.Notifications.ApplicationIconNameRole) || ""),
                    cuantos: 0,
                    ultimo: cuerpo !== "" ? resumen + " · " + cuerpo : resumen,
                    cuando: cuando
                }
                orden.push(app)
            }
            grupos[app].cuantos++
            if (cuando > grupos[app].cuando) {
                grupos[app].cuando = cuando
                grupos[app].ultimo = cuerpo !== "" ? resumen + " · " + cuerpo : resumen
            }
        }
        appsSinVer = orden.map(k => grupos[k]).sort((a, b) => b.cuando - a.cuando)
    }
    Timer { id: recontar; interval: 150; onTriggered: raiz.contarSinVer() }
    Connections {
        target: avisos
        function onRowsInserted() { recontar.restart() }
        function onRowsRemoved() { recontar.restart() }
        function onDataChanged() { recontar.restart() }
        function onModelReset() { recontar.restart() }
    }
    onSinVerChanged: recontar.restart()
    function appDelCanal(c) {
        if (!c.startsWith("app:"))
            return null
        const clave = c.substring(4)
        for (const a of appsSinVer)
            if (a.clave === clave)
                return a
        return null
    }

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
    // Tiempo: "1:36 / 6:52" (Mpris da microsegundos)
    readonly property real duracion: reproductor ? (reproductor.length || 0) / 1e6 : 0
    readonly property real posicion: reproductor ? Math.min(duracion, (reproductor.position || 0) / 1e6) : 0
    function minutos(seg) {
        const t = Math.max(0, Math.floor(seg))
        return Math.floor(t / 60) + ":" + String(t % 60).padStart(2, "0")
    }
    Timer {
        interval: 1000
        repeat: true
        running: raiz.suena && raiz.canal === "musica"
        onTriggered: if (raiz.reproductor && typeof raiz.reproductor.updatePosition === "function")
                         raiz.reproductor.updatePosition()
    }
    function musica(accion) {
        if (!reproductor)
            return
        if (accion === "anterior") reproductor.Previous()
        else if (accion === "siguiente") reproductor.Next()
        else reproductor.PlayPause()
    }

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

    // Canal de descarga: "Descargando · nombre · 62 % · quedan 4 min". Al terminar, una línea.
    property var descarga: null
    property var seguimiento: ({})
    function nombreDe(texto) {
        const t = String(texto || "").replace(/\/+$/, "")
        return decodeURIComponent(t.substring(t.lastIndexOf("/") + 1))
    }
    function duracionTexto(seg) {
        seg = Math.max(1, Math.round(seg))
        return seg < 60 ? seg + " s" : Math.round(seg / 60) + " min"
    }
    function revisarDescargas() {
        let actual = null
        for (let i = 0; i < trabajos.rowCount(); i++) {
            const idx = trabajos.index(i, 0)
            const id = trabajos.data(idx, NotificationManager.Notifications.IdRole)
            const estado = trabajos.data(idx, NotificationManager.Notifications.JobStateRole)
            const j = trabajos.data(idx, NotificationManager.Notifications.JobDetailsRole)
            const resumen = textoLimpio(trabajos.data(idx, NotificationManager.Notifications.SummaryRole))
            let nombre = ""
            if (j)
                // Primero el archivo que se copia o descarga (Fuente); el destino suele ser solo la carpeta
                nombre = nombreDe(j.descriptionValue1) || nombreDe(j.destUrl ? j.destUrl.toString() : "") || nombreDe(j.descriptionValue2)
            nombre = nombre || resumen || "Tarea"
            if (estado === NotificationManager.Notifications.JobStateRunning
                    || estado === NotificationManager.Notifications.JobStateSuspended) {
                if (!seguimiento[id])
                    seguimiento[id] = { nombre: nombre, inicio: Date.now() }
                seguimiento[id].nombre = nombre
                if (!actual) {
                    const pct = Math.round(trabajos.data(idx, NotificationManager.Notifications.PercentageRole) || 0)
                    let queda = ""
                    if (j && j.speed > 0 && j.totalBytes > 0)
                        queda = "quedan " + duracionTexto((j.totalBytes - j.processedBytes) / j.speed)
                    actual = { nombre: nombre, porcentaje: pct, queda: queda }
                }
            } else if (seguimiento[id]) {
                const s = seguimiento[id]
                delete seguimiento[id]
                if (!trabajos.data(idx, NotificationManager.Notifications.JobErrorRole) && atiende && !noMolestar) {
                    fila = fila.concat([{ app: "", quien: "Descarga terminada",
                                          mensaje: s.nombre + " · tardó " + duracionTexto((Date.now() - s.inicio) / 1000),
                                          icono: "", camino: "M12 3.5v10.5M7.5 9.5L12 14l4.5-4.5M5 19.5h14" }])
                    juntar.restart()
                }
            }
        }
        descarga = actual
    }
    Timer {
        interval: 1000
        repeat: true
        running: raiz.tareasActivas > 0 || Object.keys(raiz.seguimiento).length > 0
        triggeredOnStart: true
        onTriggered: raiz.revisarDescargas()
    }
    Connections {
        target: trabajos
        function onRowsInserted() { Qt.callLater(raiz.revisarDescargas) }
        function onDataChanged() { Qt.callLater(raiz.revisarDescargas) }
    }

    // --- La perilla: un canal a la vez -------------------------------------------------------
    // "reposo" · "musica" · "descarga" · "app:<nombre>". La rueda del ratón gira entre ellos.
    property string canal: "reposo"
    // 1: lo nuevo entra desde abajo · -1: desde arriba
    property int direccion: 1
    readonly property var canales: {
        const c = ["reposo"]
        if (hayMusica) c.push("musica")
        if (descarga) c.push("descarga")
        for (const a of appsSinVer) c.push("app:" + a.clave)
        return c
    }
    function irA(c, dir) {
        if (c === canal)
            return
        direccion = dir
        canal = c
    }
    property double ultimoGiro: 0
    function girar(paso) {
        if (linea || saludo !== "")
            return
        const ahoraMs = Date.now()
        if (ahoraMs - ultimoGiro < 350)
            return
        const i = Math.max(0, canales.indexOf(canal))
        const j = i + paso
        if (j < 0 || j >= canales.length)
            return
        ultimoGiro = ahoraMs
        irA(canales[j], paso)
    }
    // Si el canal deja de existir (la música para, la descarga termina), Aura vuelve a reposo
    onCanalesChanged: if (canales.indexOf(canal) === -1) irA("reposo", -1)
    // Lo que empieza hace rodar a Aura a su canal
    onHayMusicaChanged: if (hayMusica) irA("musica", 1)
    // (La descarga empieza cuando aparece; mientras avanza, Aura no vuelve a rodar si la persona giró.)
    property bool habiaDescarga: false
    onDescargaChanged: {
        if (descarga && !habiaDescarga) {
            anotar("empezó una tarea: " + descarga.nombre)
            irA("descarga", 1)
        }
        habiaDescarga = !!descarga
    }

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
        if (linea)
            terminarLinea()
        fila = []
        ventanaAmpliada.visible = true
        ampliada.abrir()
        marcarVistos()
    }

    Connections {
        target: Plasmoid
        function onActivated() { raiz.alternarAmpliada() }
    }

    // La ventana de la ampliada ocupa la pantalla menos la Barra (layer-shell, sin cruzar las
    // zonas reservadas): la Barra queda afuera, sin velo y funcionando. Si se abre una app
    // desde la Barra, esta ventana deja de estar activa y Aura se cierra.
    Window {
        id: ventanaAmpliada
        visible: false
        color: "transparent"
        flags: Qt.FramelessWindowHint
        LayerShell.Window.scope: "borealis-aura"
        LayerShell.Window.layer: LayerShell.Window.LayerTop
        LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorBottom
                                   | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight
        LayerShell.Window.exclusionZone: 0
        LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityOnDemand
        LayerShell.Window.activateOnShow: true
        property bool estuvoActiva: false
        onVisibleChanged: estuvoActiva = false
        onActiveChanged: {
            if (active)
                estuvoActiva = true
            else if (visible && estuvoActiva)
                ampliada.cerrar()
        }

        Ampliada {
            id: ampliada
            anchors.fill: parent
            aura: raiz
            onCerrada: ventanaAmpliada.visible = false
        }
    }

    // --- Lo que se ve -----------------------------------------------------------------------
    preferredRepresentation: fullRepresentation
    activationTogglesExpanded: false
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    // En la Barra: ocupa lugar solo cuando Aura baja. Su ancho cambia según lo que muestra.
    property real anchoEnBarra: enBarra && tapada ? pildora.width : 0
    Layout.minimumWidth: vertical ? 0 : anchoEnBarra
    Layout.preferredWidth: vertical ? -1 : anchoEnBarra
    Layout.maximumWidth: vertical ? -1 : anchoEnBarra
    Layout.fillHeight: !vertical
    Layout.minimumHeight: vertical ? (tapada ? pildora.height : 0) : 0
    // El viaje a la Barra (aparecer o irse) se anima aquí; los cambios de ancho entre canales
    // ya los anima la píldora, así que mientras no hay viaje el lugar la sigue sin retraso.
    property bool viajando: false
    onTapadaChanged: { viajando = true; finViaje.restart() }
    Timer { id: finViaje; interval: 340; onTriggered: raiz.viajando = false }
    Behavior on anchoEnBarra {
        enabled: !raiz.sinMovimiento && raiz.viajando
        NumberAnimation { duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
    }

    clip: enBarra

    Accessible.role: Accessible.Button
    Accessible.name: linea ? "Aviso: " + linea.quien + ", " + linea.mensaje : "Aura, " + hora + ", " + fechaLarga
    Accessible.onPressAction: alternarAmpliada()

    Pildora {
        id: pildora
        aura: raiz
        enBarra: raiz.enBarra
        anchors.left: parent.left
        anchors.verticalCenter: raiz.enBarra ? parent.verticalCenter : undefined
        anchors.top: raiz.enBarra ? undefined : parent.top
        visible: !raiz.enBarra || raiz.tapada || raiz.anchoEnBarra > 1
        opacity: raiz.enBarra ? (raiz.tapada ? 1 : 0) : (ventanaAmpliada.visible ? 0 : 1)
        Behavior on opacity { NumberAnimation { duration: 200 } }
        onClic: raiz.alternarAmpliada()
    }
}
