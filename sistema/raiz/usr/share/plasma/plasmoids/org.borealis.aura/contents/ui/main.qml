/*
 * Borealis OS · Aura (ficha docs/fichas/os-aura.md, v2)
 * La voz de Borealis: un solo lugar que cuenta lo que pasa sin interrumpir.
 * Una sola pieza que vive en dos lugares: en el escritorio (arriba a la izquierda, tamaño fijo)
 * y en la Barra (solo cuando una ventana tapa la de arriba).
 * Entrega 1: Servicio Aura (recibe los avisos y lleva la fila de espera) + escalones 1 y 2
 * (reposo y línea). Entrega 2: perilla de canales (reposo · música · descarga · una por app con
 * avisos sin ver), canales de música y descarga. Se conserva de la v1: viaje a la Barra,
 * ampliada, No molestar, aro de progreso. Entrega 3: tarjeta, urgentes, reproductor en miniatura.
 * Entrega 4a: No molestar (borde Lily que se vacía y línea al terminar), pantalla completa
 * (Aura mínima y filtro), Modo Cine y borde de toda la pantalla. Entrega 4b: privacidad a la vista
 * (cámara y micrófono) y "Hola de nuevo" al desbloquear.
 */
import QtQuick
import QtQuick.Layouts
import QtQml.Models
import QtCore
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons
import org.kde.notificationmanager as NotificationManager
import org.kde.taskmanager as TaskManager
import org.kde.layershell as LayerShell
import org.kde.plasma.private.mpris as Mpris
import org.kde.plasma.plasma5support as P5Support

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
        // Si el PC volvió a la versión anterior (la nueva no arrancó), Aura lo cuenta en vez del saludo
        if (volvio) {
            saludo = "Volviste a la versión anterior"
            volvio = false
            compartido.setValue("volvioVisto", versionArrancada)
            compartido.sync()
            finSaludo.restart()
            return
        }
        const h = new Date().getHours()
        const parte = (h >= 5 && h < 12) ? "Buenos días" : (h >= 12 && h < 19) ? "Buenas tardes" : "Buenas noches"
        saludo = nombre ? parte + ", " + nombre : parte
        finSaludo.restart()
    }
    // Espera a que el escritorio termine de cargar
    Timer { id: esperaSaludo; interval: 3500; running: true; onTriggered: raiz.saludar() }
    Timer { id: finSaludo; interval: 4500; onTriggered: raiz.saludo = "" }
    function saludarDeNuevo() {
        if (!Plasmoid.configuration.saludo || !atiende)
            return
        saludo = nombre ? "Hola de nuevo, " + nombre : "Hola de nuevo"
        finSaludo.restart()
    }

    // --- Servicio Aura: recibe los avisos del sistema y lleva la fila de espera -------------
    // Los avisos llegan por la librería de avisos de Plasma. Aura es quien los muestra:
    // las ventanitas de Plasma y su campana ya no están en la Barra.
    // Una sola Aura atiende a la vez: la de arriba si está a la vista; si no, la de la Barra.
    readonly property bool atiende: enBarra ? tapada : !tapada
    readonly property int tiempoAviso: Math.max(1000, Plasmoid.configuration.tiempoAvisos)
    // Apps de mensajes y correo: sus avisos cuentan como "de una persona"
    readonly property var appsDePersonas: ["telegram", "signal", "whatsapp", "discord", "element", "slack",
        "thunderbird", "kmail", "evolution", "geary", "betterbird", "neochat", "fractal", "kdeconnect"]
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
        showAddedDuringInhibition: true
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

    // Aura toma cada aviso apenas llega y guarda su copia. Ya no lo cierra: el widget de avisos de
    // Plasma (el que dibujaba sus ventanitas) no viene en la imagen, y así la app que lo mandó
    // sigue escuchando sus botones.
    property var yaCopiados: ({})
    function recibir() {
        const nuevos = []
        const total = entrantes.rowCount()
        for (let i = 0; i < total; i++) {
            const id = dato(i, NotificationManager.Notifications.IdRole)
            if (yaCopiados[id])
                continue
            yaCopiados[id] = true
            // El aviso de Plasma "Las siguientes aplicaciones no se han cerrado" no va en Aura:
            // lo muestra el Centro rápido como "Antes de apagar"
            const origen = (String(dato(i, NotificationManager.Notifications.NotifyRcNameRole) || "") + " "
                + String(dato(i, NotificationManager.Notifications.DesktopEntryRole) || "")).toLowerCase()
            if ((dato(i, NotificationManager.Notifications.ActionNamesRole) || []).length === 2
                    && String(dato(i, NotificationManager.Notifications.BodyRole) || "").indexOf("•") !== -1
                    && (origen.indexOf("kwin") !== -1 || origen.indexOf("plasma") !== -1 || String(dato(i, NotificationManager.Notifications.ApplicationNameRole) || "").toLowerCase().indexOf("sistema") !== -1
                        || String(dato(i, NotificationManager.Notifications.ApplicationNameRole) || "").toLowerCase().indexOf("system") !== -1))
                continue
            const n = String(dato(i, NotificationManager.Notifications.ApplicationNameRole) || "").trim()
            const app = nombresTecnicos.indexOf(n.toLowerCase()) === -1 ? n : ""
            const resumen = textoLimpio(dato(i, NotificationManager.Notifications.SummaryRole))
            const cuerpo = textoLimpio(dato(i, NotificationManager.Notifications.BodyRole))
            const quien = cuerpo !== "" ? (resumen || app || "Aviso") : (app || "Aviso")
            const mensaje = cuerpo !== "" ? cuerpo : resumen
            // Para la tarjeta: el texto completo (con sus saltos de línea) y las acciones de la app
            const cuerpoLargo = String(dato(i, NotificationManager.Notifications.BodyRole) || "")
                .replace(/<br\s*\/?>/gi, "\n").replace(/<[^>]*>/g, "").trim()
            const nombresAcc = dato(i, NotificationManager.Notifications.ActionNamesRole) || []
            const etiquetasAcc = dato(i, NotificationManager.Notifications.ActionLabelsRole) || []
            const acciones = []
            for (let k = 0; k < nombresAcc.length; k++)
                acciones.push({ id: "accion:" + nombresAcc[k], etiqueta: etiquetasAcc[k] || nombresAcc[k] })
            const categoria = String(dato(i, NotificationManager.Notifications.CategoryRole) || "")
            const urgencia = dato(i, NotificationManager.Notifications.UrgencyRole)
            const entrada = String(dato(i, NotificationManager.Notifications.DesktopEntryRole) || "").toLowerCase()
            nuevos.push({
                id: id,
                app: app,
                quien: quien,
                mensaje: mensaje,
                icono: String(dato(i, NotificationManager.Notifications.ApplicationIconNameRole)
                           || dato(i, NotificationManager.Notifications.IconNameRole) || ""),
                titulo: app && quien !== app ? app + " · " + quien : quien,
                completo: cuerpoLargo !== "" ? cuerpoLargo : resumen,
                acciones: acciones,
                puedeAbrir: dato(i, NotificationManager.Notifications.HasDefaultActionRole) === true,
                etiquetaAbrir: String(dato(i, NotificationManager.Notifications.DefaultActionLabelRole) || ""),
                cuando: dato(i, NotificationManager.Notifications.CreatedRole),
                // Avisos de permisos de nuestras apps: el candado sobre su icono (avisos y permisos § 2)
                emblema: /x-borealis\.permiso/.test(categoria) ? "candado" : "",
                // Alarma, llamada o batería crítica: directo a la tarjeta, sin tiempo
                urgente: urgencia === NotificationManager.Notifications.CriticalUrgency
                         || /^(call|alarm)/i.test(categoria) || /\.(call|alarm)/i.test(categoria),
                // De una persona: mensajes, correo o llamadas (Plasma no lo dice; se deduce)
                persona: /^(im|email|call)/i.test(categoria) || /\.(im|email|call)/i.test(categoria)
                         || appsDePersonas.some(a => entrada.indexOf(a) !== -1),
                terminado: false
            })
            if (noMolestar)
                llegaronEnSilencio++
        }
        if (nuevos.length === 0)
            return
        // Solo la Aura que está a la vista los muestra. En No molestar no sale ninguna línea.
        if (!atiende || noMolestar || nuevos.length === 0)
            return
        fila = fila.concat(nuevos)
        // Se espera un momento corto: si llegan varios seguidos, se juntan en una sola línea
        juntar.restart()
    }
    Timer { id: juntar; interval: 300; onTriggered: raiz.revisarFila() }

    function revisarFila() {
        if (linea || pausaEntreAvisos.running || juntar.running || fila.length === 0)
            return
        if (!atiende || noMolestar) {
            fila = []
            return
        }
        // Pantalla completa: solo personas, alarmas y lo terminado. Modo Cine: solo alarmas.
        // Lo demás no interrumpe: queda contado en Aura (avisos sin ver).
        const pendientes = fila.filter(a => a.hecha || pasaAhora(a))
        if (pendientes.length === 0) {
            fila = []
            return
        }
        // Una línea ya armada (p. ej. al terminar No molestar)
        if (pendientes[0].hecha) {
            fila = pendientes.slice(1)
            direccion = 1
            linea = pendientes[0].hecha
            tiempoRestante = 1
            cuenta.restart()
            return
        }
        // Un urgente pasa primero y va directo a la tarjeta, sin tiempo
        const urgente = pendientes.find(a => a.urgente)
        if (urgente) {
            fila = pendientes.filter(a => a !== urgente)
            direccion = 1
            linea = { tipo: "aviso", aviso: urgente, quien: urgente.quien, mensaje: urgente.mensaje,
                      icono: urgente.icono, camino: "" }
            tiempoRestante = 1
            abrirTarjeta({ tipo: "aviso", aviso: urgente, urgente: true }, false)
            pasarBorde(urgente)
            return
        }
        if (pendientes.length > 3) {
            // Más de 3 seguidos: una sola línea (clic: la ampliada)
            linea = { tipo: "grupo", quien: "Llegaron " + pendientes.length + " avisos", mensaje: "", icono: "" }
            fila = []
        } else {
            const primero = pendientes[0]
            // Varios de la misma app se juntan
            const mismos = primero.app !== "" ? pendientes.filter(a => a.app === primero.app) : [primero]
            if (mismos.length > 1) {
                linea = { tipo: "app", clave: primero.app, quien: primero.app, mensaje: mismos.length + " mensajes nuevos", icono: primero.icono }
                fila = pendientes.filter(a => a.app !== primero.app)
            } else {
                linea = { tipo: "aviso", aviso: primero, quien: primero.quien, mensaje: primero.mensaje, icono: primero.icono, camino: primero.camino || "",
                          emblema: primero.emblema || "" }
                fila = pendientes.slice(1)
            }
        }
        direccion = 1          // el aviso rueda hasta Aura (entra desde abajo)
        tiempoRestante = 1
        cuenta.restart()
        if (linea.aviso)
            pasarBorde(linea.aviso)
    }

    function pasaAhora(a) {
        if (!pantallaCompleta)
            return true
        if (modoCine)
            return !!a.urgente
        return !!(a.urgente || a.persona || a.terminado)
    }

    function terminarLinea() {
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
        if (!atiende) {
            // La otra Aura queda a la vista: esta suelta lo que mostraba
            enUso = []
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
    // La pantalla de bloqueo muestra cuántos avisos hay sin ver (solo el número, nunca el contenido)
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

    // Cuánto del borde Lily queda (de 1 a 0). Plasma no guarda cuándo empezó: Aura lo anota.
    property var noMolestarDesde: null
    readonly property real noMolestarFraccion: {
        if (!noMolestar)
            return 0
        const desde = noMolestarDesde ? noMolestarDesde.getTime() : ahora.getTime()
        const total = noMolestarHasta.getTime() - desde
        return total > 0 ? Math.max(0, Math.min(1, (noMolestarHasta.getTime() - ahora.getTime()) / total)) : 0
    }
    property int llegaronEnSilencio: 0
    onNoMolestarChanged: {
        if (noMolestar) {
            if (!noMolestarDesde)
                noMolestarDesde = new Date()
            llegaronEnSilencio = 0
            return
        }
        noMolestarDesde = null
        const n = llegaronEnSilencio
        llegaronEnSilencio = 0
        if (n > 0 && atiende) {
            fila = [{ hecha: { tipo: "grupo", quien: n === 1 ? "Llegó 1 aviso mientras no molestabas"
                                                           : "Llegaron " + n + " avisos mientras no molestabas",
                               mensaje: "", icono: "" } }].concat(fila)
            juntar.restart()
        }
    }

    // --- Modo Cine: en pantalla completa no interrumpe nada, salvo las alarmas ---------------
    // Se guarda aparte para que las dos Auras (escritorio y Barra) lo compartan.
    Settings {
        id: compartido
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/borealis-aura.conf"
        category: "Aura"
    }
    property bool modoCine: false
    function leerCine() { modoCine = compartido.value("modoCine", false) === true || compartido.value("modoCine", false) === "true" }
    function activarCine(si) {
        compartido.setValue("modoCine", si)
        compartido.sync()
        modoCine = si
    }
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: raiz.leerCine() }
    // La Bienvenida pide el saludo al pulsar "Empezar" (ficha os-bienvenida § 7); lo atiende una sola Aura
    function leerSaludoPedido() {
        const v = compartido.value("saludar", false)
        if ((v === true || v === "true") && atiende) {
            compartido.setValue("saludar", false)
            compartido.sync()
            saludar()
        }
    }
    Timer { interval: 1000; running: true; repeat: true; onTriggered: raiz.leerSaludoPedido() }

    // Todas las apps abierta: Aura baja a la Barra (ficha de Aura; lo avisa Todas las apps)
    property bool todasAbierta: false
    onTodasAbiertaChanged: revisar.restart()
    Timer {
        interval: 150
        running: true
        repeat: true
        onTriggered: {
            const v = compartido.value("todasAbierta", false)
            raiz.todasAbierta = v === true || v === "true"
        }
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
        noMolestarDesde = new Date()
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
        showAddedDuringInhibition: true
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
            const idAviso = avisos.data(idx, NotificationManager.Notifications.IdRole)
            if (avisos.data(idx, NotificationManager.Notifications.ReadRole) === true || vistosAqui[idAviso])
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
                    cuando: cuando,
                    ids: [],
                    mensajes: [],
                    puedeAbrir: false
                }
                orden.push(app)
            }
            const g = grupos[app]
            g.ids.push(idAviso)
            g.mensajes.push(cuerpo !== "" ? resumen + ": " + cuerpo : resumen)
            // "Abrir <app>": con la acción principal del aviso más nuevo que la tenga
            if (app !== "" && avisos.data(idx, NotificationManager.Notifications.HasDefaultActionRole) === true
                    && (!g.puedeAbrir || cuando > g.cuandoAbrir)) {
                g.puedeAbrir = true
                g.idAbrir = idAviso
                g.cuandoAbrir = cuando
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
    onSinVerChanged: {
        recontar.restart()
        // La pantalla de bloqueo muestra cuántos avisos hay sin ver (solo el número, nunca el contenido)
        if (!enBarra) {
            compartido.setValue("avisosSinVer", sinVer)
            compartido.sync()
        }
    }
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
    // "Limpiar" quita TODOS los avisos. clear(ClearExpired) solo quitaba los vencidos, y los que Aura
    // muestra no vencen nunca (no hay globos de Plasma que los hagan vencer): por eso no hacía nada.
    function limpiarAvisos() {
        avisos.clear(NotificationManager.Notifications.ClearExpired)
        for (let i = avisos.count - 1; i >= 0; i--) {
            if (i < avisos.count)
                avisos.close(avisos.index(i, 0))
        }
    }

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
    // Lo que dice la tarea ("Copiando", "Moviendo"…); las que no dicen nada son descargas
    function verboDe(resumen) {
        const r = String(resumen || "").trim()
        if (/^copi/i.test(r)) return "Copiando"
        if (/^mov/i.test(r)) return "Moviendo"
        if (/^(elimin|borr)/i.test(r)) return "Borrando"
        return "Descargando"
    }
    // Archivos manda su propio texto: "Copiando 248 archivos a «USB»" (entrega 3 § 3).
    // Se parte en verbo ("Copiando") y el resto ("248 archivos a «USB»") para la píldora.
    function partesDe(resumen) {
        const m = /^(Copiando|Moviendo|Vaciando|Eliminando|Restaurando|Deshaciendo|Esperando)\s*(.*)$/.exec(String(resumen || "").trim())
        return m ? { verbo: m[1], resto: m[2] } : null
    }
    // Al terminar una tarea de Archivos: "Listo: 248 archivos en «USB»" (+ Abrir carpeta)
    function listoDe(resumen) {
        const r = String(resumen || "").trim()
        // Moviendo (también a la Papelera): Archivos avisa por su cuenta con "Deshacer" (§ 3.3)
        if (/^Moviendo /.test(r) || /^Deshaciendo/.test(r))
            return { texto: "", nada: true }
        let m = /^Copiando (.+) a «(.+)»$/.exec(r)
        if (m)
            return { texto: "Listo: " + m[1] + " en «" + m[2] + "»", carpeta: true }
        if (/^Vaciando la Papelera/.test(r))
            return { texto: "La Papelera está vacía", carpeta: false }
        return null
    }
    // Botones de EN CURSO (respuestas de diseño § 5: "×" sin confirmar; Pausar en el detalle)
    function cancelarTarea(fila) {
        trabajos.killJob(trabajos.index(fila, 0))
    }
    function pausarTarea(fila, pausar) {
        const i = trabajos.index(fila, 0)
        if (pausar)
            trabajos.suspendJob(i)
        else
            trabajos.resumeJob(i)
    }
    function terminadoDe(verbo) {
        return ({ Copiando: "Copia terminada", Moviendo: "Ya se movió", Borrando: "Borrado terminado" })[verbo] || "Descarga terminada"
    }
    function duracionTexto(seg) {
        seg = Math.max(1, Math.round(seg))
        return seg < 60 ? seg + " s" : Math.round(seg / 60) + " min"
    }
    // Cada tarea se sigue con un objeto atado a su fila (como hace la vista de Plasma). Antes se
    // le pedía cada dato a la lista con un índice cada segundo: si Plasma quitaba la tarea justo en
    // ese momento, la lista entregaba una tarea ya borrada y Plasma se cerraba (2026-12-08).
    Instantiator {
        id: vigiaTareas
        model: trabajos
        delegate: QtObject {
            readonly property var tid: model.notificationId
            readonly property int estado: model.jobState || 0
            readonly property var detalles: model.jobDetails || null
            readonly property string resumen: model.summary || ""
            readonly property int pct: Math.round(model.percentage || 0)
            readonly property bool fallo: !!model.jobError
        }
    }
    function revisarDescargas() {
        let actual = null
        let enMarcha = 0
        for (let i = 0; i < vigiaTareas.count; i++) {
            const o = vigiaTareas.objectAt(i)
            if (!o)
                continue
            const id = o.tid
            const estado = o.estado
            const j = o.detalles
            const resumen = textoLimpio(o.resumen)
            let nombre = ""
            if (j)
                // Primero el archivo que se copia o descarga (Fuente); el destino suele ser solo la carpeta
                nombre = nombreDe(j.descriptionValue1) || nombreDe(j.destUrl ? j.destUrl.toString() : "") || nombreDe(j.descriptionValue2)
            nombre = nombre || resumen || "Tarea"
            const partes = partesDe(resumen)
            if (estado === NotificationManager.Notifications.JobStateRunning
                    || estado === NotificationManager.Notifications.JobStateSuspended) {
                ++enMarcha
                if (!seguimiento[id])
                    seguimiento[id] = { nombre: nombre, inicio: Date.now(), carpeta: "", verbo: "", resumen: "" }
                seguimiento[id].nombre = nombre
                seguimiento[id].verbo = verboDe(resumen)
                seguimiento[id].resumen = resumen
                if (j && j.destUrl && j.destUrl.toString() !== "")
                    seguimiento[id].carpeta = j.destUrl.toString()
                if (!actual) {
                    const pct = o.pct
                    let queda = ""
                    if (j && j.speed > 0 && j.totalBytes > 0)
                        queda = (partes ? "faltan " : "quedan ") + duracionTexto((j.totalBytes - j.processedBytes) / j.speed)
                    actual = partes ? { nombre: partes.resto, porcentaje: pct, queda: queda, verbo: partes.verbo }
                                    : { nombre: nombre, porcentaje: pct, queda: queda, verbo: verboDe(resumen) }
                }
            } else if (seguimiento[id]) {
                const s = seguimiento[id]
                delete seguimiento[id]
                const deArchivos = listoDe(s.resumen)
                if (deArchivos && deArchivos.nada) {
                    // nada: Archivos ya lo dice
                } else if (!o.fallo && atiende && !noMolestar && deArchivos) {
                    const tardo = duracionTexto((Date.now() - s.inicio) / 1000)
                    fila = fila.concat([{ app: "", quien: deArchivos.texto,
                                          mensaje: "Tardó " + tardo,
                                          titulo: deArchivos.texto,
                                          completo: deArchivos.texto + ". Tardó " + tardo + ".",
                                          acciones: deArchivos.carpeta && s.carpeta ? [{ id: "carpeta:" + s.carpeta, etiqueta: "Abrir carpeta" }] : [],
                                          cuando: new Date(), terminado: true,
                                          icono: "", camino: "M5 12.5l4.5 4.5L19 7.5" }])
                    juntar.restart()
                } else if (!o.fallo && atiende && !noMolestar) {
                    const tardo = duracionTexto((Date.now() - s.inicio) / 1000)
                    const listo = terminadoDe(s.verbo)
                    fila = fila.concat([{ app: "", quien: listo,
                                          mensaje: s.nombre + " · tardó " + tardo,
                                          titulo: listo,
                                          completo: s.nombre + " se guardó en " + (nombreDe(s.carpeta) || "su carpeta") + ". Tardó " + tardo + ".",
                                          acciones: s.carpeta ? [{ id: "carpeta:" + s.carpeta, etiqueta: "Mostrar en Archivos" }] : [],
                                          cuando: new Date(), terminado: true,
                                          icono: "", camino: "M12 3.5v10.5M7.5 9.5L12 14l4.5-4.5M5 19.5h14" }])
                    juntar.restart()
                }
            }
        }
        // Una tarea que desapareció sin terminar (la app se cerró): se deja de seguir
        let vivas = {}
        for (let k = 0; k < vigiaTareas.count; k++) {
            const o = vigiaTareas.objectAt(k)
            if (o)
                vivas[o.tid] = true
        }
        for (const id of Object.keys(seguimiento))
            if (!vivas[id])
                delete seguimiento[id]
        // Varias tareas a la vez: se agrupan ("2 tareas · 61 %")
        if (enMarcha > 1)
            actual = { nombre: "", porcentaje: Math.round(trabajos.jobsPercentage || 0), queda: "",
                       verbo: enMarcha + " tareas", varias: true }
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
        function onRowsRemoved() { Qt.callLater(raiz.revisarDescargas) }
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
        musicaFija = false
        irA(canales[j], paso)
    }
    // Si el canal deja de existir (la música para, la descarga termina), Aura vuelve a reposo
    onCanalesChanged: if (canales.indexOf(canal) === -1) irA("reposo", -1)
    // Lo que empieza hace rodar a Aura a su canal
    onHayMusicaChanged: {
        if (hayMusica)
            irA("musica", 1)
        else if (ventanaReproductor.visible)
            cerrarReproductor()
    }
    // (La descarga empieza cuando aparece; mientras avanza, Aura no vuelve a rodar si la persona giró.)
    property bool habiaDescarga: false
    onDescargaChanged: {
        if (descarga && !habiaDescarga && !musicaFija) {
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
    property string motivoTapada: ""
    // Una ventana a pantalla completa (video, juego) en esta pantalla
    property bool pantallaCompleta: false
    Timer {
        id: revisar
        interval: 120
        onTriggered: {
            const g = Plasmoid.containment.screenGeometry
            // Lugar de la Aura de arriba: (64, 28), alto 52 · Compacto (12, 12), alto 40
            const zx = g.x + (raiz.compacto ? 12 : 64), zy = g.y + (raiz.compacto ? 12 : 28)
            const zw = raiz.compacto ? 400 : 420, zh = raiz.compacto ? 40 : 52
            let t = false
            let quien = ""
            let completa = false
            for (let i = 0; i < ventanas.count; i++) {
                const idx = ventanas.makeModelIndex(i)
                if (ventanas.data(idx, TaskManager.AbstractTasksModel.IsMinimized) === true)
                    continue
                if (ventanas.data(idx, TaskManager.AbstractTasksModel.IsFullScreen) === true)
                    completa = true
                const r = ventanas.data(idx, TaskManager.AbstractTasksModel.Geometry)
                if (!r || r.width <= 0)
                    continue
                const tapa = (r.x < zx + zw && r.x + r.width > zx && r.y < zy + zh && r.y + r.height > zy)
                    // Una ventana acomodada a media pantalla (de arriba hasta la Barra), también a la derecha
                    || (r.y <= g.y + 40 && r.height >= g.height - 200)
                if (tapa) {
                    t = true
                    quien = String(ventanas.data(idx, Qt.DisplayRole) || "") + " " + r.x + "," + r.y + " " + r.width + "x" + r.height
                }
            }
            // Aviso al registro: qué hace bajar a Aura (journalctl … | grep borealis-aura)
            const motivo = completa ? "pantalla completa" : t ? "ventana " + quien : raiz.todasAbierta ? "Todas las apps abierta" : ""
            if (motivo !== raiz.motivoTapada) {
                raiz.motivoTapada = motivo
                if (motivo)
                    console.warn("borealis-aura: baja a la Barra por " + motivo)
            }
            raiz.tapada = t || completa || raiz.todasAbierta
            raiz.pantallaCompleta = completa
        }
    }

    // --- Clic en Aura: según lo que muestra -----------------------------------------------
    //   línea → su tarjeta ("Llegaron n avisos" → la ampliada) · música → el reproductor
    //   canal de una app → sus avisos sin ver · lo demás → la ampliada
    function alClic(capa) {
        if (capa === "linea" && linea) {
            if (linea.tipo === "grupo") {
                terminarLinea()
                abrirAmpliada()
            } else if (linea.tipo === "app") {
                abrirTarjetaApp(linea.clave)
            } else {
                abrirTarjeta({ tipo: "aviso", aviso: linea.aviso, urgente: false }, true)
            }
        } else if (capa === "musica") {
            abrirReproductor()
        } else if (capa === "app") {
            abrirTarjetaApp(canal.substring(4))
        } else {
            alternarAmpliada()
        }
    }

    // Dónde está la píldora en la pantalla, para colgar de ella
    readonly property bool usaMinima: enBarra && pantallaCompleta
    // Hacia arriba solo desde la Barra; sobre pantalla completa todo cuelga hacia abajo
    readonly property bool cuelgaArriba: enBarra && !pantallaCompleta
    function lugarPildora() {
        const pieza = usaMinima ? pildoraMinima : pildora
        const p = pieza.mapToGlobal(0, 0)
        return Qt.rect(p.x, p.y, pieza.width, pieza.height)
    }
    function colgar(ventana, ancho, alto) {
        const r = lugarPildora()
        const g = Plasmoid.containment.screenGeometry
        if (usaMinima) {
            ventana.x = g.x + 24
            ventana.y = g.y + 20 + 44 + 8
        } else if (enBarra) {
            ventana.x = Math.max(g.x + 16, r.x + r.width - ancho)
            ventana.y = r.y - 9 - 12 - alto
        } else {
            ventana.x = r.x
            ventana.y = r.y + r.height + 8
        }
    }

    // --- Tarjeta (escalón 3) ------------------------------------------------------------------
    property var tarjeta: null
    function abrirTarjeta(datos, conFoco) {
        if (!datos || !datos.aviso)
            return
        cuenta.stop()                    // mientras la tarjeta está abierta, el tiempo se detiene
        tarjeta = datos
        ventanaTarjeta.conFoco = conFoco
        ventanaTarjeta.visible = false
        Qt.callLater(function() {
            raiz.colgar(ventanaTarjeta, contenidoTarjeta.width, contenidoTarjeta.medir())
            ventanaTarjeta.visible = true
            contenidoTarjeta.mostrar = true
            if (conFoco) {
                ventanaTarjeta.requestActivate()
                contenidoTarjeta.forceActiveFocus()
            }
        })
    }
    function abrirTarjetaApp(clave) {
        const a = appDelCanal("app:" + clave)
        if (!a) {
            alternarAmpliada()
            return
        }
        cuenta.stop()
        tarjeta = { tipo: "app", app: a }
        ventanaTarjeta.conFoco = true
        ventanaTarjeta.visible = false
        Qt.callLater(function() {
            raiz.colgar(ventanaTarjeta, contenidoTarjeta.width, contenidoTarjeta.medir())
            ventanaTarjeta.visible = true
            contenidoTarjeta.mostrar = true
            ventanaTarjeta.requestActivate()
            contenidoTarjeta.forceActiveFocus()
        })
    }
    function cerrarTarjeta() {
        if (!tarjeta)
            return
        contenidoTarjeta.mostrar = false
        finTarjeta.restart()
    }
    Timer {
        id: finTarjeta
        interval: 200
        onTriggered: {
            ventanaTarjeta.visible = false
            raiz.tarjeta = null
            if (raiz.linea)
                raiz.terminarLinea()     // la línea se va y Aura rueda de vuelta a su canal
        }
    }
    // El aviso de la tarjeta en la lista de Plasma (para tocar sus botones o marcarlo visto)
    function indiceAviso(id) {
        for (let i = 0; i < avisos.rowCount(); i++) {
            const idx = avisos.index(i, 0)
            if (avisos.data(idx, NotificationManager.Notifications.IdRole) === id)
                return idx
        }
        return null
    }
    function accionTarjeta(accion) {
        const t = tarjeta
        if (!t)
            return
        if (t.tipo === "app") {
            const ids = t.app.ids || []
            if (accion === "abrirApp" && t.app.idAbrir !== undefined) {
                const idx = indiceAviso(t.app.idAbrir)
                if (idx)
                    avisos.invokeDefaultAction(idx, NotificationManager.Notifications.None)
            }
            for (const id of ids) {
                const idx = indiceAviso(id)
                if (idx)
                    avisos.setData(idx, true, NotificationManager.Notifications.ReadRole)
                vistosAqui[id] = true
            }
            recontar.restart()
        } else {
            const a = t.aviso
            if (accion === "cerrar") {
                const idx = a.id !== undefined ? indiceAviso(a.id) : null
                if (idx)
                    avisos.setData(idx, true, NotificationManager.Notifications.ReadRole)
            } else if (accion.startsWith("carpeta:")) {
                Qt.openUrlExternally(accion.substring(8))
            } else {
                const idx = a.id !== undefined ? indiceAviso(a.id) : null
                if (idx) {
                    if (accion === "default")
                        avisos.invokeDefaultAction(idx, NotificationManager.Notifications.None)
                    else
                        avisos.invokeAction(idx, accion.substring(7), NotificationManager.Notifications.None)
                    avisos.setData(idx, true, NotificationManager.Notifications.ReadRole)
                }
            }
        }
        cerrarTarjeta()
    }
    property var vistosAqui: ({})

    PlasmaCore.Dialog {
        id: ventanaTarjeta
        property bool conFoco: true
        location: PlasmaCore.Types.Floating
        // Sobre pantalla completa, la tarjeta va por encima del video o el juego
        type: raiz.pantallaCompleta ? PlasmaCore.Dialog.CriticalNotification : PlasmaCore.Dialog.Notification
        backgroundHints: PlasmaCore.Dialog.NoBackground
        // Los urgentes no se adueñan del teclado al llegar, pero sí lo reciben si la persona les
        // hace clic (para que "Esc" los cierre)
        flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
        // Clic fuera la cierra (los urgentes se quedan hasta que la persona responde)
        hideOnWindowDeactivate: conFoco
        onVisibleChanged: if (!visible && raiz.tarjeta && !finTarjeta.running) {
            raiz.tarjeta = null
            contenidoTarjeta.mostrar = false
            if (raiz.linea)
                raiz.terminarLinea()
        }
        mainItem: Tarjeta {
            id: contenidoTarjeta
            aura: raiz
            datos: raiz.tarjeta
            haciaArriba: raiz.cuelgaArriba
            // Si el alto cambia ya abierta, se vuelve a colgar para que el pie quede a 12 px de la Barra
            onHeightChanged: if (ventanaTarjeta.visible && raiz.tarjeta)
                raiz.colgar(ventanaTarjeta, width, height)
        }
    }

    // --- Reproductor en miniatura -------------------------------------------------------------
    // "–" lo devuelve a Aura y Aura se queda en el canal de música hasta que se gire la perilla
    property bool musicaFija: false
    function abrirReproductor() {
        ventanaReproductor.visible = false
        Qt.callLater(function() {
            raiz.colgar(ventanaReproductor, contenidoReproductor.width, contenidoReproductor.medir())
            ventanaReproductor.visible = true
            contenidoReproductor.mostrar = true
        })
    }
    function cerrarReproductor() {
        contenidoReproductor.mostrar = false
        finReproductor.restart()
    }
    function minimizarReproductor() {
        cerrarReproductor()
        musicaFija = true
        irA("musica", -1)
    }
    Timer { id: finReproductor; interval: 200; onTriggered: ventanaReproductor.visible = false }

    PlasmaCore.Dialog {
        id: ventanaReproductor
        location: PlasmaCore.Types.Floating
        type: PlasmaCore.Dialog.Notification
        backgroundHints: PlasmaCore.Dialog.NoBackground
        // Nunca toma el foco: se queda abierto aunque la persona siga trabajando
        flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
        hideOnWindowDeactivate: false
        mainItem: Reproductor {
            id: contenidoReproductor
            aura: raiz
            haciaArriba: raiz.cuelgaArriba
            onArrastra: (dx, dy) => {
                ventanaReproductor.x += dx
                ventanaReproductor.y += dy
            }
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

    // --- Aura mínima: sobre pantalla completa (ficha § 10) ----------------------------------
    // Arriba a la izquierda (24, 20), alto 44, se ajusta a lo que muestra: la línea que pasa y,
    // mientras una app use la cámara o el micrófono, la cápsula de privacidad.
    readonly property bool minimaVisible: usaMinima && atiende && (linea !== null || tarjeta !== null || sensoresEnUso.length > 0)
    PlasmaCore.Dialog {
        id: ventanaMinima
        visible: raiz.minimaVisible
        location: PlasmaCore.Types.Floating
        type: PlasmaCore.Dialog.CriticalNotification
        backgroundHints: PlasmaCore.Dialog.NoBackground
        flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
        hideOnWindowDeactivate: false
        onVisibleChanged: if (visible) {
            const g = Plasmoid.containment.screenGeometry
            x = g.x + 24
            y = g.y + 20
        }
        mainItem: Pildora {
            id: pildoraMinima
            aura: raiz
            enBarra: true
            minima: true
            onClic: raiz.alClic(pildoraMinima.capa)
        }
    }

    // --- Privacidad a la vista (ficha § 9) ----------------------------------------------------
    // Cada 3 s se le pregunta a PipeWire qué apps tienen abierta la cámara o el micrófono
    // (sin salir del equipo). La Aura que está a la vista es la que pregunta.
    property var enUso: []             // [{ sensor: "camara" | "microfono", app, pid, binario }]
    readonly property var sensoresEnUso: {
        const s = []
        if (enUso.some(u => u.sensor === "camara")) s.push("camara")
        if (enUso.some(u => u.sensor === "microfono")) s.push("microfono")
        return s
    }
    readonly property string cmdPipewire: "pw-dump"
    // ¿Se volvió a la versión anterior? Lo anota el arranque (greenboot) con la hora; se cuenta una vez
    readonly property string cmdVersiones: "cat /var/lib/borealis/volvio"
    property bool volvio: false
    property string versionArrancada: ""
    function leerVersiones(salida) {
        const marca = salida.trim()
        if (marca !== "" && compartido.value("volvioVisto", "") !== marca) {
            volvio = true
            versionArrancada = marca
        }
    }
    Component.onCompleted: comandos.connectSource(cmdVersiones)
    readonly property string cmdBloqueo: "gdbus call --session --dest org.freedesktop.ScreenSaver --object-path /ScreenSaver --method org.freedesktop.ScreenSaver.GetActive"
    P5Support.DataSource {
        id: comandos
        engine: "executable"
        connectedSources: []
        onNewData: (fuente, datos) => {
            disconnectSource(fuente)
            if (fuente === raiz.cmdPipewire)
                raiz.leerPipewire(datos["stdout"] || "")
            else if (fuente === raiz.cmdBloqueo)
                raiz.leerBloqueo(datos["stdout"] || "")
            else if (fuente === raiz.cmdVersiones)
                raiz.leerVersiones(datos["stdout"] || "")
        }
    }
    Timer {
        interval: 3000
        repeat: true
        running: raiz.atiende
        triggeredOnStart: true
        onTriggered: {
            comandos.connectSource(raiz.cmdPipewire)
            comandos.connectSource(raiz.cmdBloqueo)
        }
    }
    function leerPipewire(texto) {
        let objetos
        try { objetos = JSON.parse(texto) } catch (e) { return }
        const nodos = {}
        for (const o of objetos)
            if (o.type === "PipeWire:Interface:Node" && o.info && o.info.props)
                nodos[o.id] = o
        // Las fuentes: micrófonos (Audio/Source) y cámaras (Video/Source de una cámara)
        const fuentes = {}
        for (const id in nodos) {
            const p = nodos[id].info.props
            const clase = String(p["media.class"] || "")
            if (clase === "Audio/Source" || clase === "Audio/Source/Virtual")
                fuentes[id] = "microfono"
            else if (clase === "Video/Source" && (p["media.role"] === "Camera" || /v4l2|libcamera/.test(String(p["device.api"] || ""))))
                fuentes[id] = "camara"
        }
        const vistos = {}
        const lista = []
        for (const o of objetos) {
            if (o.type !== "PipeWire:Interface:Link" || !o.info)
                continue
            const sensor = fuentes[o.info["output-node-id"]]
            const n = nodos[o.info["input-node-id"]]
            if (!sensor || !n || o.info.state !== "active")
                continue
            if (n.info.state !== "running" || !/^Stream\/Input/.test(String(n.info.props["media.class"] || "")))
                continue
            const p = n.info.props
            const binario = String(p["application.process.binary"] || "")
            // Los medidores de volumen de Plasma no cuentan
            if (/^(plasmashell|pipewire|wireplumber|pulseaudio|kded6|kwin_wayland)$/.test(binario))
                continue
            if (String(p["stream.monitor"]) === "true")
                continue
            const pid = parseInt(p["application.process.id"] || "0") || 0
            const clave = sensor + ":" + (pid || binario || p["application.name"])
            if (vistos[clave])
                continue
            vistos[clave] = true
            const ventana = ventanaDe(pid, binario, String(p["application.name"] || ""))
            const nombreVentana = ventana ? String(todasLasVentanas.data(ventana, TaskManager.AbstractTasksModel.AppName) || "") : ""
            lista.push({ sensor: sensor, pid: pid, binario: binario,
                         app: nombreVentana || String(p["application.name"] || binario || "Una app") })
        }
        if (JSON.stringify(lista) !== JSON.stringify(enUso)) {
            enUso = lista
        }
    }

    // Para llevar a la app: todas sus ventanas, en cualquier Espacio
    TaskManager.TasksModel {
        id: todasLasVentanas
        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByVirtualDesktop: false
        filterByScreen: false
        filterByActivity: false
    }
    function ventanaDe(pid, binario, nombre) {
        const b = binario.toLowerCase()
        const n = nombre.toLowerCase()
        let porNombre = null
        for (let i = 0; i < todasLasVentanas.count; i++) {
            const idx = todasLasVentanas.makeModelIndex(i)
            if (pid && todasLasVentanas.data(idx, TaskManager.AbstractTasksModel.AppPid) === pid)
                return idx
            if (!porNombre) {
                const id = String(todasLasVentanas.data(idx, TaskManager.AbstractTasksModel.AppId) || "").toLowerCase()
                const app = String(todasLasVentanas.data(idx, TaskManager.AbstractTasksModel.AppName) || "").toLowerCase()
                if ((b && (id.indexOf(b) !== -1 || app.indexOf(b) !== -1)) || (n && (app === n || id.indexOf(n) !== -1)))
                    porNombre = idx
            }
        }
        return porNombre
    }
    function irALaApp(u) {
        const idx = ventanaDe(u.pid, u.binario, u.app)
        if (idx)
            todasLasVentanas.requestActivate(idx)
        cerrarEnUso()
    }

    // El desplegable "EN USO AHORA": sale al pasar el ratón o con clic en la cápsula
    property bool capsulaEncima: false
    function encimaCapsula(si, pieza) {
        capsulaEncima = si
        if (si)
            abrirEnUso(pieza)
        else
            finEnUso.restart()
    }
    function abrirEnUso(pieza) {
        finEnUso.stop()
        if (ventanaEnUso.visible)
            return
        ventanaEnUso.visible = false
        Qt.callLater(function() {
            const p = pieza.mapToGlobal(0, 0)
            const r = lugarPildora()
            const alto = contenidoEnUso.medir()
            ventanaEnUso.x = p.x
            ventanaEnUso.y = cuelgaArriba ? r.y - 9 - 12 - alto : r.y + r.height + 8
            ventanaEnUso.visible = true
            contenidoEnUso.mostrar = true
        })
    }
    function cerrarEnUso() {
        contenidoEnUso.mostrar = false
        cierreEnUso.restart()
    }
    Timer {
        id: finEnUso
        interval: 400
        onTriggered: if (!raiz.capsulaEncima && !contenidoEnUso.encima) raiz.cerrarEnUso()
    }
    Timer { id: cierreEnUso; interval: 170; onTriggered: ventanaEnUso.visible = false }
    onSensoresEnUsoChanged: if (sensoresEnUso.length === 0 && ventanaEnUso.visible) cerrarEnUso()
    PlasmaCore.Dialog {
        id: ventanaEnUso
        location: PlasmaCore.Types.Floating
        type: raiz.pantallaCompleta ? PlasmaCore.Dialog.CriticalNotification : PlasmaCore.Dialog.Notification
        backgroundHints: PlasmaCore.Dialog.NoBackground
        flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
        hideOnWindowDeactivate: false
        mainItem: EnUso {
            id: contenidoEnUso
            aura: raiz
            haciaArriba: raiz.cuelgaArriba
            onEncimaChanged: if (!encima) finEnUso.restart()
        }
    }

    // --- "Hola de nuevo" al desbloquear (ficha § 12) -----------------------------------------
    property bool estabaBloqueado: false
    function leerBloqueo(texto) {
        const bloqueado = texto.indexOf("true") !== -1
        if (estabaBloqueado && !bloqueado) {
            saludarDeNuevo()
        }
        estabaBloqueado = bloqueado
    }

    // --- Borde de toda la pantalla (ficha § 13) -----------------------------------------------
    // Personas, alarmas y lo crítico: una sola pasada del degradado por el borde, 1,2 s.
    // Con "Reducir movimiento": un brillo quieto. No va sobre videos ni juegos (Ajustes, apagado).
    function pasarBorde(a) {
        if (!a || !(a.persona || a.urgente) || !atiende)
            return
        if (!Plasmoid.configuration.bordePantalla)
            return
        if (pantallaCompleta && !Plasmoid.configuration.bordeSobrePantallaCompleta)
            return
        ventanaBorde.visible = true
        borde.pasar()
    }
    Window {
        id: ventanaBorde
        visible: false
        color: "transparent"
        flags: Qt.FramelessWindowHint | Qt.WindowTransparentForInput | Qt.WindowDoesNotAcceptFocus
        LayerShell.Window.scope: "borealis-aura-borde"
        LayerShell.Window.layer: LayerShell.Window.LayerOverlay
        LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorBottom
                                   | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight
        LayerShell.Window.exclusionZone: -1
        LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone
        LayerShell.Window.activateOnShow: false
        BordePantalla {
            id: borde
            anchors.fill: parent
            sinMovimiento: raiz.sinMovimiento
            onTermino: ventanaBorde.visible = false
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
        opacity: raiz.enBarra ? (raiz.tapada ? 1 : 0) : (ventanaAmpliada.visible || raiz.tapada ? 0 : 1)
        Behavior on opacity { NumberAnimation { duration: 200 } }
        onClic: raiz.alClic(pildora.capa)
        // Compacto (proporciones § 2): la pieza queda en (64, 28) y la píldora se corre a (12, 12),
        // alineada con el borde de la Barra. Las ventanitas que salen de ella la siguen solas.
        transform: Translate {
            x: raiz.compacto && !raiz.enBarra ? -52 : 0
            y: raiz.compacto && !raiz.enBarra ? -16 : 0
        }
    }
}
