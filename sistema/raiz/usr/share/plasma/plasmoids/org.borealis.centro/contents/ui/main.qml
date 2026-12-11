/*
 * Borealis OS · Centro rápido, entrega 1 (docs/fichas/os-centro-rapido.md; el prototipo
 * docs/prototipos/centro/prototipo.html manda si algo no cuadra).
 * "Lo que controlas": en la Barra, Wi‑Fi · sonido · batería; clic → el panel.
 * Reemplaza la bandeja provisional de Plasma (red, volumen y batería sueltos).
 * Fuentes (todo dentro del equipo): NetworkManager, BlueZ, PipeWire, UPower y perfiles de
 * energía, KWin (Luz cálida), el brillo de Plasma y la sesión de Plasma.
 */
import QtQuick
import Borealis.Texto
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.plasma.private.volume as Sonido
import org.kde.bluezqt as BluezQt
import org.kde.plasma.private.sessions as Sesiones
import org.kde.plasma.private.brightnesscontrolplugin as Brillo
import org.kde.coreaddons as KCoreAddons
import org.kde.notificationmanager as NotificationManager
import "iconos.js" as Iconos

PlasmoidItem {
    id: raiz

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.status: ventana.visible ? PlasmaCore.Types.RequiresAttentionStatus : PlasmaCore.Types.ActiveStatus

    readonly property bool compacto: Plasmoid.configuration.compacto

    function decir(texto) {
        if (typeof raiz.Accessible.announce === "function")
            raiz.Accessible.announce(texto)
    }

    // --- Wi‑Fi y Modo avión (NetworkManager) ---------------------------------------------
    PlasmaNM.EnabledConnections { id: conexiones }
    PlasmaNM.Handler { id: manejador }
    PlasmaNM.AvailableDevices { id: dispositivos }
    PlasmaNM.WirelessStatus { id: estadoWifi }
    readonly property bool hayWifi: dispositivos.wirelessDeviceAvailable
    readonly property bool wifi: conexiones.wirelessEnabled
    readonly property string redWifi: estadoWifi.wifiSSID
    readonly property bool cable: !hayWifi && dispositivos.wiredDeviceAvailable

    // Redes cerca (subpanel de Wi‑Fi): una fila por red, la conectada primero y luego por señal
    PlasmaNM.NetworkModel { id: modeloRedes }
    PlasmaNM.AppletProxyModel { id: redesOrdenadas; sourceModel: modeloRedes }
    Instantiator {
        id: listaRedes
        model: redesOrdenadas
        delegate: QtObject {
            readonly property int tipo: model.Type
            readonly property string nombre: model.ItemUniqueName
            readonly property int senal: model.Signal
            readonly property int estado: model.ConnectionState
            readonly property int seguridad: model.SecurityType
            readonly property string uuid: model.Uuid
            readonly property string conexion: model.ConnectionPath
            readonly property string dispositivo: model.DevicePath
            readonly property string especifico: model.SpecificPath
        }
    }
    property int pulso: 0                 // vuelve a leer listas que no avisan cuando cambian
    Timer {
        interval: 1500
        repeat: true
        running: ventana.visible
        onTriggered: raiz.pulso++
    }
    readonly property var redes: {
        pulso
        const vistas = {}
        for (let i = 0; i < listaRedes.count; i++) {
            const o = listaRedes.objectAt(i)
            if (!o || o.tipo !== PlasmaNM.Enums.Wireless || !o.nombre)
                continue
            const r = {
                nombre: o.nombre,
                nivel: Math.max(1, Math.min(4, Math.ceil(o.senal / 25))),
                senal: o.senal,
                conectada: o.estado === PlasmaNM.Enums.Activated,
                abierta: o.seguridad === PlasmaNM.Enums.NoneSecurity,
                uuid: o.uuid, conexion: o.conexion, dispositivo: o.dispositivo, especifico: o.especifico
            }
            const antes = vistas[r.nombre]
            if (!antes || r.conectada || (!antes.conectada && r.senal > antes.senal))
                vistas[r.nombre] = r
        }
        return Object.values(vistas).sort((a, b) => (b.conectada - a.conectada) || (b.senal - a.senal))
    }
    function buscarRedes() {
        manejador.requestScan()
    }
    // Red con contraseña: la pide Plasma en su propia ventana (hasta que exista Ajustes › Conexiones)
    function conectarRed(r) {
        if (r.conectada)
            return
        if (r.uuid)
            manejador.activateConnection(r.conexion, r.dispositivo, r.especifico)
        else
            manejador.addAndActivateConnection(r.dispositivo, r.especifico)
        if (!r.abierta && !r.uuid)
            cerrar()
    }

    function ponerWifi(si) {
        if (si && avion)
            salirDeAvion(false)
        manejador.enableWireless(si)
    }

    // Modo avión apaga Wi‑Fi y Bluetooth; al quitarlo vuelven como estaban
    readonly property bool avion: Plasmoid.configuration.avion
    function ponerAvion(si) {
        if (si) {
            Plasmoid.configuration.avionWifi = wifi
            Plasmoid.configuration.avionBluetooth = bluetooth
            Plasmoid.configuration.avion = true
            manejador.enableWireless(false)
            bluetoothEncendido(false)
        } else {
            salirDeAvion(true)
        }
    }
    function salirDeAvion(devolver) {
        Plasmoid.configuration.avion = false
        if (devolver) {
            manejador.enableWireless(Plasmoid.configuration.avionWifi)
            bluetoothEncendido(Plasmoid.configuration.avionBluetooth)
        }
    }

    // --- Bluetooth (BlueZ) ----------------------------------------------------------------
    readonly property bool hayBluetooth: BluezQt.Manager.adapters.length > 0
    readonly property bool bluetooth: BluezQt.Manager.bluetoothOperational
    readonly property string dispositivoBluetooth: {
        const l = BluezQt.Manager.connectedDevices
        return l && l.length > 0 ? l[0].name : ""
    }
    function bluetoothEncendido(si) {
        BluezQt.Manager.bluetoothBlocked = !si
        for (const a of BluezQt.Manager.adapters)
            a.powered = si
    }
    // Dispositivos (subpanel de Bluetooth)
    readonly property var dispositivos: {
        pulso
        const l = []
        for (const d of BluezQt.Manager.devices) {
            if (!d)
                continue
            l.push({ objeto: d, nombre: d.name, conectado: d.connected, emparejado: d.paired,
                     bateria: d.battery ? d.battery.percentage : -1 })
        }
        return l
    }
    function conectar(d) { d.connectToDevice(); pulso++ }
    function desconectar(d) { d.disconnectFromDevice(); pulso++ }
    function buscarDispositivos() {
        const a = BluezQt.Manager.usableAdapter
        if (a && !a.discovering)
            a.startDiscovery()
    }
    function dejarDeBuscar() {
        const a = BluezQt.Manager.usableAdapter
        if (a && a.discovering)
            a.stopDiscovery()
    }
    // Emparejar: si el dispositivo muestra un código, Plasma lo muestra en su ventana para comparar
    function emparejar(d, listo) {
        dejarDeBuscar()
        const llamada = d.pair()
        llamada.finished.connect(function() {
            if (!llamada.error) {
                d.trusted = true
                d.connectToDevice()
            }
            listo()
        })
    }
    // "Más ajustes" de Wi‑Fi y Bluetooth: Ajustes de Borealis › Conexiones
    function masAjustes(tipo) {
        cerrar()
        correr("borealis-ajustes conexiones")
    }

    // --- Apps en segundo plano (los iconos que ponen algunas apps de chat, música…) ------------
    // Se le pregunta al sistema (D-Bus, dentro del equipo) qué apps tienen icono de fondo y,
    // al hacer clic, su menú, que dibuja Borealis en un subpanel. Ver /usr/libexec/borealis-bandeja.
    readonly property string cmdBandeja: "/usr/libexec/borealis-bandeja lista"
    property var appsFondo: []
    property var menuFilas: null          // null = cargando
    property var appMenu: null
    function leerBandeja(texto) {
        const l = []
        for (const linea of texto.split("\n")) {
            const partes = linea.split("\t")
            if (partes.length < 3)
                continue
            const p = {}
            const re = /'([A-Za-z]+)': <(?:objectpath )?'((?:[^'\\]|\\.)*)'>/g
            let m
            while ((m = re.exec(partes[2])) !== null)
                p[m[1]] = m[2].replace(/\\'/g, "'")
            // También las "pasivas" (Spotify se marca así aunque siga en segundo plano). Fuera, las
            // piezas del propio sistema, como la pasarela de video para compartir pantalla.
            if ((p.IconName || "").indexOf("xwaylandvideobridge") !== -1 && p.Status !== "Active")
                continue
            const icono = p.IconName || "application-x-executable"
            l.push({
                servicio: partes[0], ruta: partes[1],
                // Nunca el nombre técnico: el título de la app o, si no trae, una frase
                nombre: raiz.mayuscula(p.Title || p.ToolTipTitle || "App en segundo plano"),
                icono: p.IconThemePath && p.IconName ? "file://" + p.IconThemePath + "/" + p.IconName + ".png" : icono,
                respaldo: icono,
                menu: p.Menu || ""
            })
        }
        if (JSON.stringify(l) !== JSON.stringify(appsFondo))
            appsFondo = l
    }
    Timer {
        interval: ventana.visible ? 2000 : 5000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: raiz.correr(raiz.cmdBandeja)
    }
    function mayuscula(t) { return t.charAt(0).toUpperCase() + t.slice(1) }
    function comillas(t) { return "'" + String(t).replace(/'/g, "'\\''") + "'" }
    // Clic en el icono: su menú en un subpanel; si la app no trae menú, se le pasa el clic
    function menuApp(app, panel) {
        if (!app.menu) {
            correr("/usr/libexec/borealis-bandeja activar " + comillas(app.servicio) + " " + comillas(app.ruta))
            cerrar()
            return
        }
        appMenu = app
        menuFilas = null
        correr("/usr/libexec/borealis-bandeja menu " + comillas(app.servicio) + " " + comillas(app.menu))
        panel.abrirSubpanel("app")
    }
    function leerMenu(texto) {
        const filas = []
        const re = /\((\d+), \{([^}]*)\}/g
        let m
        while ((m = re.exec(texto)) !== null) {
            const id = parseInt(m[1])
            if (id === 0)
                continue
            const p = {}
            const rp = /'([a-z-]+)': <([^>]*)>/g
            let q
            while ((q = rp.exec(m[2])) !== null)
                p[q[1]] = q[2]
            if (p["visible"] === "false" || p["children-display"] || p["type"] === "'separator'")
                continue
            let etiqueta = (p["label"] || "").replace(/^['"]|['"]$/g, "").replace(/\\'/g, "'")
            etiqueta = etiqueta.replace(/__/g, "\u0001").replace(/_/g, "").replace(/\u0001/g, "_")
            if (!etiqueta)
                continue
            filas.push({ clase: "opcion", id: id, texto: etiqueta,
                         habilitada: p["enabled"] !== "false",
                         marcada: !!p["toggle-type"] && /1$/.test(p["toggle-state"] || "") })
        }
        menuFilas = filas
    }
    function elegirOpcion(fila) {
        if (!appMenu || !fila.habilitada)
            return
        correr("/usr/libexec/borealis-bandeja elegir " + comillas(appMenu.servicio) + " " + comillas(appMenu.menu) + " " + fila.id)
        cerrar()
    }

    function ponerBluetooth(si) {
        if (si && avion)
            salirDeAvion(false)
        bluetoothEncendido(si)
    }

    // --- Sonido y micrófono (PipeWire) --------------------------------------------------------
    readonly property var salidaActual: Sonido.PreferredDevice.sink
    readonly property var entradaActual: Sonido.PreferredDevice.source
    readonly property bool haySalida: !!salidaActual
    readonly property bool silencio: haySalida && salidaActual.muted
    readonly property int volumen: haySalida ? Math.round(salidaActual.volume / Sonido.PulseAudio.NormalVolume * 100) : 0
    readonly property int volumenVisible: silencio ? 0 : volumen
    readonly property string nombreSalida: haySalida ? salidaActual.description : ""
    function ponerVolumen(v) {
        if (!haySalida)
            return
        salidaActual.volume = Math.round(v / 100 * Sonido.PulseAudio.NormalVolume)
        salidaActual.muted = v <= 0
    }
    // Clic en el altavoz: silencio, y otra vez para volver al nivel anterior
    function alternarSilencio() {
        if (haySalida)
            salidaActual.muted = !salidaActual.muted
    }

    Instantiator {
        id: listaSalidas
        model: Sonido.SinkModel {}
        delegate: QtObject {
            readonly property var objeto: model.PulseObject
        }
    }
    readonly property var salidas: {
        const l = []
        for (let i = 0; i < listaSalidas.count; i++) {
            const o = listaSalidas.objectAt(i)
            if (o && o.objeto)
                l.push({ objeto: o.objeto, nombre: o.objeto.description, actual: o.objeto === salidaActual })
        }
        return l
    }
    // Pastilla de salida: con dos salidas cambia a la otra; con más, abre la lista
    function elegirSalida(panel) {
        if (salidas.length <= 1)
            return
        if (salidas.length === 2) {
            const otra = salidas.find(s => !s.actual)
            if (otra)
                usarSalida(otra.objeto)
            decir("Salida de sonido: " + nombreSalida)
            return
        }
        panel.listaSalidas = !panel.listaSalidas
    }
    function usarSalida(objeto) {
        objeto.default = true
    }

    // Micrófono: silencia la entrada para todas las apps (todas las entradas)
    Instantiator {
        id: listaEntradas
        model: Sonido.SourceModel {}
        delegate: QtObject {
            readonly property var objeto: model.PulseObject
        }
    }
    readonly property bool hayMicrofono: !!entradaActual
    readonly property bool microfono: hayMicrofono && !entradaActual.muted
    function ponerMicrofono(si) {
        for (let i = 0; i < listaEntradas.count; i++) {
            const o = listaEntradas.objectAt(i)
            if (o && o.objeto)
                o.objeto.muted = !si
        }
        if (entradaActual)
            entradaActual.muted = !si
    }

    // --- Batería (UPower) ------------------------------------------------------------------
    P5Support.DataSource {
        id: energia
        engine: "powermanagement"
        connectedSources: ["Battery", "AC Adapter"]
    }
    readonly property var datosBateria: energia.data["Battery"] || {}
    readonly property bool hayBateria: !!datosBateria["Has Battery"]
    readonly property int nivel: datosBateria["Percent"] || 0
    readonly property bool cargando: datosBateria["State"] === "Charging"
    readonly property bool llena: datosBateria["State"] === "FullyCharged"
    readonly property real restante: datosBateria["Smoothed Remaining msec"] || datosBateria["Remaining msec"] || 0

    function tiempo(ms) {
        const minutos = Math.round(ms / 60000)
        const h = Math.floor(minutos / 60), m = minutos % 60
        if (h <= 0)
            return m + " min"
        return m > 0 ? h + " h " + (m < 10 ? "0" + m : m) + " min" : h + " h"
    }
    // Cargando: Aurora verde · 10 % o menos: Nova · 20 % o menos: Melon · Ahorro: Neptune
    readonly property color colorBateria: !hayBateria ? "white"
                                        : cargando ? "#7fe3b0"
                                        : nivel <= 10 ? "#ff6f6f"
                                        : nivel <= 20 ? "#fe9565"
                                        : ahorro ? "#7db8ff" : "white"
    readonly property string tituloBateria: !hayBateria ? "Conectado a la corriente"
                                          : nivel + " %" + (cargando ? " · Cargando" : "")
    readonly property string detalleBateria: {
        if (!hayBateria)
            return ""
        if (llena)
            return "Batería llena"
        if (cargando)
            return restante > 0 ? "Llena en " + tiempo(restante) : ""
        const queda = restante > 0 ? "Quedan " + tiempo(restante) : ""
        if (nivel <= 20 && !ahorro)
            return queda ? queda + " · activa Ahorro de energía" : "Activa Ahorro de energía"
        return queda
    }

    // --- Comandos del sistema: Ahorro (perfiles de energía), Luz cálida (KWin), Ajustes ----------
    readonly property string cmdLeerAhorro: "gdbus call --system --dest org.freedesktop.UPower.PowerProfiles --object-path /org/freedesktop/UPower/PowerProfiles --method org.freedesktop.DBus.Properties.Get org.freedesktop.UPower.PowerProfiles ActiveProfile"
    readonly property string cmdLeerCalida: "kreadconfig6 --file kwinrc --group NightColor --key Active --default false"
    property bool hayAhorro: false
    property bool ahorro: false
    property bool calida: false

    P5Support.DataSource {
        id: comandos
        engine: "executable"
        connectedSources: []
        onNewData: (fuente, datos) => {
            disconnectSource(fuente)
            const salida = (datos["stdout"] || "").trim()
            if (fuente === raiz.cmdLeerAhorro) {
                raiz.hayAhorro = salida.length > 0
                raiz.ahorro = salida.indexOf("power-saver") !== -1
            } else if (fuente === raiz.cmdApagandose) {
                raiz.leerApagandose(salida)
            } else if (fuente === raiz.cmdActualizacion) {
                raiz.hayActualizacion = parseInt(salida) > 0
            } else if (fuente === raiz.cmdLeerCalida) {
                raiz.calida = salida === "true"
            } else if (fuente === raiz.cmdBandeja) {
                raiz.leerBandeja(datos["stdout"] || "")
            } else if (fuente.indexOf("borealis-bandeja menu ") !== -1) {
                raiz.leerMenu(datos["stdout"] || "")
            } else if (fuente.indexOf("ActiveProfile") !== -1 || fuente.indexOf("NightColor") !== -1) {
                Qt.callLater(raiz.leerEstado)
            }
        }
    }
    function correr(cmd) {
        comandos.connectSource(cmd)
    }
    function leerEstado() {
        correr(cmdLeerAhorro)
        correr(cmdLeerCalida)
    }
    // Ahorro de energía también pinta la batería de la Barra: se revisa cada 10 s
    Timer {
        interval: ventana.visible ? 3000 : 10000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: raiz.leerEstado()
    }
    function ponerAhorro(si) {
        ahorro = si
        correr("gdbus call --system --dest org.freedesktop.UPower.PowerProfiles --object-path /org/freedesktop/UPower/PowerProfiles --method org.freedesktop.DBus.Properties.Set org.freedesktop.UPower.PowerProfiles ActiveProfile \"<'" + (si ? "power-saver" : "balanced") + "'>\"")
    }
    // Luz cálida: encendida = cálida siempre; apagada = sin luz cálida (el horario vivirá en Ajustes)
    function ponerCalida(si) {
        calida = si
        correr("kwriteconfig6 --file kwinrc --group NightColor --key Active " + (si ? "true" : "false")
             + (si ? " && kwriteconfig6 --file kwinrc --group NightColor --key Mode Constant" : "")
             + " && gdbus call --session --dest org.kde.KWin --object-path /KWin --method org.kde.KWin.reconfigure")
    }
    // El engrane: Ajustes de Borealis
    function abrirAjustes() {
        cerrar()
        correr("borealis-ajustes")
    }

    // --- Brillo (servicio de energía de Plasma) ----------------------------------------------
    Brillo.ScreenBrightnessControl {
        id: pantallas
        isSilent: false
    }
    Instantiator {
        id: listaPantallas
        model: pantallas.displays
        delegate: QtObject {
            readonly property string nombre: model.displayName
            readonly property real valor: model.brightness
            readonly property real maximo: model.maxBrightness
        }
    }
    readonly property var pantalla: listaPantallas.count > 0 ? listaPantallas.objectAt(0) : null
    readonly property bool hayBrillo: pantallas.isBrightnessAvailable && !!pantalla && pantalla.maximo > 0
    readonly property real brillo: hayBrillo ? Math.round(pantalla.valor / pantalla.maximo * 100) : 0
    function ponerBrillo(v) {
        if (hayBrillo)
            pantallas.setBrightness(pantalla.nombre, Math.max(1, Math.round(v / 100 * pantalla.maximo)))
    }

    // --- Apagado (sesión de Plasma). Confirmado en la fila: Plasma no vuelve a preguntar ------
    Sesiones.SessionManagement { id: sesion }
    function apagado(accion) {
        cerrar()
        if (accion === "bloquear")
            sesion.lock()
        else if (accion === "suspender")
            sesion.suspend()
        else if (accion === "apagar" || accion === "reiniciar") {
            // Antes de despedirse: si hay documentos sin guardar, "Antes de apagar" primero
            // (todavía no se pidió cerrar nada: al cancelar, todo queda donde estaba)
            accionApagado = accion
            enCurso = false
            if (apagando.hayMarcadas())
                apagando.preguntar(true, accion === "reiniciar")
            else
                iniciarApagado(false)
        } else if (accion === "sesion")
            sesion.requestLogout(0)
    }
    property string accionApagado: ""
    property bool enCurso: false       // ya se le pidió a Plasma
    property bool forzar: false        // la persona ya eligió "Apagar": si una app frena, se apaga igual
    // "Hasta pronto, <nombre>" (al reiniciar, sin el nombre); luego se pide a Plasma
    function iniciarApagado(yaDecidido) {
        forzar = yaDecidido
        apagando.mostrar(accionApagado === "apagar")
        // Los documentos sin guardar ya se revisaron: "Hasta pronto" se queda hasta el final.
        // Si una app sin la marca frena, a los 10 s sale "Antes de apagar" encima.
        apagando.quedarse()
        pedirApagado.accion = accionApagado
        pedirApagado.restart()
    }
    KCoreAddons.KUser { id: persona }
    Apagando {
        id: apagando
        nombre: ((persona.fullName || persona.loginName || "").trim()).split(" ")[0]
        // Cancelar o seguir responden el aviso de Plasma ("Cancelar cierre de sesión" / "Forzar…")
        onCancelar: {
            if (raiz.enCurso)
                raiz.responderAviso(0)
            raiz.enCurso = false
            vigilarApagado.stop()
            apagando.ocultar()
        }
        onSeguir: {
            if (!raiz.enCurso) {
                raiz.iniciarApagado(true)
            } else {
                raiz.forzar = true
                raiz.responderAviso(1)
                apagando.mostrar(raiz.accionApagado === "apagar")
                apagando.quedarse()
            }
        }
    }
    // El aviso de Plasma "Las siguientes aplicaciones no se han cerrado" (lo manda KWin a los 10 s)
    NotificationManager.Notifications {
        id: avisosSistema
        showExpired: true
        showDismissed: true
        showJobs: false
        showNotifications: true
        groupMode: NotificationManager.Notifications.GroupDisabled
    }
    function esAvisoDeApagado(i) {
        const idx = avisosSistema.index(i, 0)
        const origen = String(avisosSistema.data(idx, NotificationManager.Notifications.NotifyRcNameRole) || "")
            + " " + String(avisosSistema.data(idx, NotificationManager.Notifications.DesktopEntryRole) || "")
        const acciones = avisosSistema.data(idx, NotificationManager.Notifications.ActionNamesRole) || []
        const cuerpo = String(avisosSistema.data(idx, NotificationManager.Notifications.BodyRole) || "")
        // Lo manda KWin (llega como "Notificaciones del sistema"): dos botones y la lista con "•"
        // (solo se busca mientras se apaga; el remitente no es fiable: llega como "Notificaciones del sistema")
        return acciones.length === 2 && cuerpo.indexOf("•") !== -1
    }
    function filaAvisoApagado() {
        for (let i = 0; i < avisosSistema.rowCount(); i++)
            if (esAvisoDeApagado(i))
                return i
        return -1
    }
    Timer {
        interval: 500
        repeat: true
        running: apagando.activa && raiz.enCurso && !apagando.preguntando
        onTriggered: {
            if (raiz.filaAvisoApagado() === -1)
                return
            if (raiz.forzar)
                raiz.responderAviso(1)
            else
                apagando.preguntar(false)
        }
    }
    function responderAviso(cual) {
        const i = filaAvisoApagado()
        if (i === -1)
            return
        const idx = avisosSistema.index(i, 0)
        const acciones = avisosSistema.data(idx, NotificationManager.Notifications.ActionNamesRole) || []
        avisosSistema.invokeAction(idx, acciones[cual], NotificationManager.Notifications.None)
        avisosSistema.close(idx)
    }
    Timer {
        id: pedirApagado
        property string accion: ""
        interval: 700
        onTriggered: {
            raiz.enCurso = true
            vigilarApagado.visto = false
            vigilarApagado.vueltas = 0
            vigilarApagado.start()
            if (accion === "apagar")
                sesion.requestShutdown(0)
            else
                sesion.requestReboot(0)
        }
    }
    // Si una app cancela el apagado (cambios sin guardar), la pantalla se va y el escritorio queda igual
    readonly property string cmdApagandose: "gdbus call --session --dest org.kde.ksmserver --object-path /KSMServer --method org.kde.KSMServerInterface.isShuttingDown"
    Timer {
        id: vigilarApagado
        property bool visto: false
        property int vueltas: 0
        interval: 1000
        repeat: true
        onTriggered: {
            vueltas++
            comandos.disconnectSource(raiz.cmdApagandose)
            raiz.correr(raiz.cmdApagandose)
        }
    }
    // El apagado va en dos tiempos (primero las apps de antes, luego las ventanas): entre uno y otro
    // Plasma dice "no se está apagando" un momento, así que eso no significa que se canceló.
    // Solo se quita la pantalla si el apagado nunca empezó; si no, se va con Cancelar o Ver.
    function leerApagandose(salida) {
        if (salida.indexOf("true") !== -1) {
            vigilarApagado.visto = true
            vigilarApagado.stop()
        } else if (vigilarApagado.vueltas > 10) {
            vigilarApagado.stop()
            apagando.ocultar()
        }
    }

    // ¿Hay una actualización lista? El botón dice "Actualizar y apagar" (se aplica al prender)
    readonly property string cmdActualizacion: "rpm-ostree status --json | tr -d ' \\n' | grep -c '\"staged\":true'"
    property bool hayActualizacion: false

    // --- Abrir y cerrar -------------------------------------------------------------------
    property real cerradoEn: 0
    function abrir(conTeclado) {
        leerEstado()
        correr(cmdActualizacion)
        ventana.visible = false
        Qt.callLater(function() {
            ventana.colocar()
            ventana.visible = true
            ventana.requestActivate()
            contenido.abrir(conTeclado)
            decir("Centro rápido. Wi‑Fi, " + (wifi ? "encendido" : "apagado") + (redWifi ? ", " + redWifi : "") + ".")
        })
    }
    function cerrar() {
        if (ventana.visible) {
            cerradoEn = Date.now()
            contenido.cerrar()
        }
    }
    function alternar(conTeclado) {
        // El clic que cerró el panel (al salir de él) no lo vuelve a abrir
        if (contenido.abierto || Date.now() - cerradoEn < 300) {
            cerrar()
            return
        }
        abrir(conTeclado)
    }

    PlasmaCore.Dialog {
        id: ventana
        visible: false
        location: PlasmaCore.Types.Floating
        backgroundHints: PlasmaCore.Dialog.NoBackground
        flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
        hideOnWindowDeactivate: false
        // Clic fuera: se cierra al revés (200 ms)
        onActiveChanged: if (!active && visible && contenido.abierto) raiz.cerrar()

        // 12 px sobre la Barra, alineado a su borde derecho
        function colocar() {
            const g = Plasmoid.containment.screenGeometry
            const lado = raiz.compacto ? 12 : 16
            const abajo = raiz.compacto ? 12 + 52 + 12 : 14 + 64 + 12
            x = g.x + g.width - lado - contenido.width
            y = g.y + g.height - abajo - contenido.height
        }
        mainItem: Panel {
            id: contenido
            centro: raiz
            onCerrado: ventana.visible = false
            onHeightChanged: if (ventana.visible) ventana.colocar()
        }
    }

    // --- En la Barra: Wi‑Fi · sonido · batería -----------------------------------------------
    // Pastilla de 46 (Compacto 38), radio de pastilla, fondo blanco 8 %, iconos de 20.
    fullRepresentation: Item {
        id: pieza
        readonly property int alto: raiz.compacto ? 38 : 46
        Layout.preferredWidth: pastilla.width
        Layout.minimumWidth: pastilla.width
        Layout.maximumWidth: pastilla.width
        Layout.fillHeight: true

        Item {
            id: pastilla
            anchors.verticalCenter: parent.verticalCenter
            width: iconosBarra.width + 36
            height: pieza.alto
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: "Centro rápido"
            readonly property bool resaltada: areaPastilla.containsMouse || activeFocus

            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: pastilla.resaltada || contenido.abierto ? "#26212b" : Qt.rgba(1, 1, 1, 0.08)
            }
            // Abierto: anillo Lily de 2 px con 2 px de aire
            Rectangle {
                visible: contenido.abierto && !pastilla.resaltada
                anchors.fill: parent
                anchors.margins: -4
                radius: height / 2
                color: "transparent"
                border.width: 2
                border.color: Tema.base
            }
            Row {
                id: iconosBarra
                anchors.centerIn: parent
                spacing: 14
                Icono {
                    caminos: raiz.cable ? Iconos.cable() : Iconos.wifi(raiz.wifi && !raiz.avion)
                    color: raiz.cable || (raiz.wifi && !raiz.avion) ? "white" : Qt.rgba(1, 1, 1, 0.45)
                }
                Icono { caminos: Iconos.sonido(raiz.volumenVisible) }
                Icono {
                    visible: raiz.hayBateria
                    caminos: Iconos.bateria(raiz.nivel, raiz.cargando)
                    color: raiz.colorBateria
                }
            }
            Aro { visible: pastilla.resaltada; radio: pastilla.height / 2 }

            MouseArea {
                id: areaPastilla
                anchors.fill: parent
                hoverEnabled: true
                onClicked: raiz.alternar(false)
            }
            Keys.onPressed: (e) => {
                if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                    raiz.alternar(true)
                    e.accepted = true
                }
            }
        }
    }
}
