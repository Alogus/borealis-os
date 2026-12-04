/*
 * Borealis OS · Ajustes › Conexiones (ficha os-ajustes v2 § 5; el prototipo manda).
 * Wi-Fi (interruptor; la red conectada en tarjeta Lily "✓ Conectada · Señal …"; guardadas "se
 * conecta sola"; abiertas en Melon) · Bluetooth (interruptor, conectados, emparejados, Agregar un
 * dispositivo) · Red (Cable, VPN). Subpanel "Conectarse" con contraseña.
 */
import QtQuick
import Borealis.Texto
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.bluezqt as BluezQt
import ".."

Item {
    id: conexiones
    width: parent ? parent.width : 0
    height: (ajustes.sub === "" ? principal : (ajustes.sub === "conectar" ? subConectar : subAgregar)).height

    // --- Redes (NetworkManager) --------------------------------------------------------------------
    PlasmaNM.EnabledConnections { id: habilitadas }
    PlasmaNM.Handler { id: manejador }
    PlasmaNM.AvailableDevices { id: dispositivos }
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
    property int pulso: 0                // vuelve a leer listas que no avisan cuando cambian
    Timer { interval: 1500; repeat: true; running: true; onTriggered: conexiones.pulso++ }
    Component.onCompleted: manejador.requestScan()

    readonly property bool hayWifi: dispositivos.wirelessDeviceAvailable
    readonly property bool wifi: habilitadas.wirelessEnabled
    function textoSenal(s) {
        return s >= 75 ? "Señal excelente" : s >= 50 ? "Señal buena" : s >= 25 ? "Señal regular" : "Señal débil"
    }
    readonly property var redes: {
        pulso
        const vistas = {}
        for (let i = 0; i < listaRedes.count; i++) {
            const o = listaRedes.objectAt(i)
            if (!o || o.tipo !== PlasmaNM.Enums.Wireless || !o.nombre)
                continue
            const r = {
                nombre: o.nombre, senal: o.senal,
                conectada: o.estado === PlasmaNM.Enums.Activated,
                conectando: o.estado === PlasmaNM.Enums.Activating,
                abierta: o.seguridad === PlasmaNM.Enums.NoneSecurity,
                guardada: !!o.uuid,
                uuid: o.uuid, conexion: o.conexion, dispositivo: o.dispositivo, especifico: o.especifico
            }
            const antes = vistas[r.nombre]
            if (!antes || r.conectada || (!antes.conectada && r.senal > antes.senal))
                vistas[r.nombre] = r
        }
        return Object.values(vistas).sort((a, b) => (b.conectada - a.conectada) || (b.senal - a.senal))
    }
    readonly property var conectada: redes.find(r => r.conectada) || null
    readonly property var otras: redes.filter(r => !r.conectada)
    // Cable y VPN
    readonly property var otrasConexiones: {
        pulso
        const l = { cable: "", vpn: "" }
        for (let i = 0; i < listaRedes.count; i++) {
            const o = listaRedes.objectAt(i)
            if (!o || o.estado !== PlasmaNM.Enums.Activated)
                continue
            if (o.tipo === PlasmaNM.Enums.Wired)
                l.cable = o.nombre
            else if (o.tipo === PlasmaNM.Enums.Vpn || o.tipo === PlasmaNM.Enums.WireGuard)
                l.vpn = o.nombre
        }
        return l
    }

    property var redPedida: null
    function elegirRed(r) {
        if (r.conectada || r.conectando)
            return
        if (r.guardada)
            manejador.activateConnection(r.conexion, r.dispositivo, r.especifico)
        else if (r.abierta)
            manejador.addAndActivateConnection(r.dispositivo, r.especifico)
        else {
            redPedida = r
            clave.texto = ""
            ajustes.abrirSub("conectar", "Conectarse a " + r.nombre)
        }
    }
    function conectarConClave() {
        if (!redPedida || clave.texto === "")
            return
        manejador.addAndActivateConnection(redPedida.dispositivo, redPedida.especifico, clave.texto)
        clave.texto = ""
        ajustes.volverDeSub()
    }

    // --- Bluetooth (BlueZ) ------------------------------------------------------------------------
    readonly property bool hayBluetooth: BluezQt.Manager.adapters.length > 0
    readonly property bool bluetooth: BluezQt.Manager.bluetoothOperational
    function ponerBluetooth(si) {
        BluezQt.Manager.bluetoothBlocked = !si
        for (const a of BluezQt.Manager.adapters)
            a.powered = si
    }
    readonly property var aparatos: {
        pulso
        const l = []
        for (const d of BluezQt.Manager.devices) {
            if (d.paired || d.connected)
                l.push(d)
        }
        return l.sort((a, b) => (b.connected - a.connected) || String(a.name).localeCompare(String(b.name)))
    }
    readonly property var nuevos: {
        pulso
        const l = []
        for (const d of BluezQt.Manager.devices) {
            if (!d.paired && !d.connected && d.name)
                l.push(d)
        }
        return l
    }
    function detalleAparato(d) {
        if (d.connected)
            return "Conectados"
        return "Emparejado · clic para conectar"
    }
    function bateria(d) {
        return d.battery ? Math.round(d.battery.percentage) + " %" : ""
    }
    function alternarAparato(d) {
        if (d.connected)
            d.disconnectFromDevice()
        else
            d.connectToDevice()
        pulso++
    }
    property var emparejando: ({})
    function emparejar(d) {
        const e = Object.assign({}, emparejando)
        e[d.address] = true
        emparejando = e
        const llamada = d.pair()
        llamada.finished.connect(() => {
            const f = Object.assign({}, conexiones.emparejando)
            delete f[d.address]
            conexiones.emparejando = f
            if (!llamada.error)
                d.connectToDevice()
        })
    }
    function buscarAparatos(si) {
        const a = BluezQt.Manager.usableAdapter
        if (!a)
            return
        if (si && !a.discovering)
            a.startDiscovery()
        else if (!si && a.discovering)
            a.stopDiscovery()
    }
    Connections {
        target: ajustes
        function onSubChanged() { conexiones.buscarAparatos(ajustes.sub === "agregar") }
    }
    Component.onDestruction: buscarAparatos(false)

    // =============================================================================================
    Column {
        id: principal
        visible: ajustes.sub === ""
        width: parent.width

        // WI-FI
        FilaInterruptor {
            titulo: "Wi-Fi"
            tintaTitulo: ajustes.lily
            tamanoTitulo: 17
            tituloFuerte: true
            visible: conexiones.hayWifi
            encendido: conexiones.wifi
            onCambiar: (si) => manejador.enableWireless(si)
        }
        Fila {
            visible: conexiones.hayWifi && conexiones.wifi && !!conexiones.conectada
            fija: true
            margen: 20
            fondo: Qt.rgba(183 / 255, 156 / 255, 254 / 255, 0.16)
            titulo: conexiones.conectada ? conexiones.conectada.nombre : ""
            detalle: conexiones.conectada ? "✓ Conectada · " + conexiones.textoSenal(conexiones.conectada.senal) : ""
            tintaDetalle: ajustes.lily
        }
        Repeater {
            model: conexiones.hayWifi && conexiones.wifi ? conexiones.otras : []
            delegate: Fila {
                required property var modelData
                titulo: modelData.nombre
                detalle: modelData.conectando ? "Conectando…"
                       : modelData.guardada ? "Guardada · se conecta sola"
                       : modelData.abierta ? "Cualquiera cerca puede ver lo que envías"
                       : conexiones.textoSenal(modelData.senal)
                valor: modelData.abierta && !modelData.guardada ? "Abierta" : ""
                tintaValor: ajustes.melon
                conFlecha: true
                onActivar: conexiones.elegirRed(modelData)
            }
        }

        // BLUETOOTH (solo si el PC tiene Bluetooth: ficha v3 § 6.1)
        Item { visible: conexiones.hayWifi && conexiones.hayBluetooth; width: parent.width; height: 13; Rectangle { x: 20; y: 8; width: parent.width - 40; height: 1; color: Qt.rgba(1, 1, 1, 0.14) } }
        FilaInterruptor {
            titulo: "Bluetooth"
            tintaTitulo: ajustes.peach
            tamanoTitulo: 17
            tituloFuerte: true
            visible: conexiones.hayBluetooth
            encendido: conexiones.bluetooth
            onCambiar: (si) => conexiones.ponerBluetooth(si)
        }
        Repeater {
            model: conexiones.hayBluetooth && conexiones.bluetooth ? conexiones.aparatos : []
            delegate: Fila {
                required property var modelData
                titulo: modelData.name
                detalle: conexiones.detalleAparato(modelData)
                valor: conexiones.bateria(modelData)
                onActivar: conexiones.alternarAparato(modelData)
            }
        }
        Fila {
            visible: conexiones.hayBluetooth && conexiones.bluetooth
            titulo: "Agregar un dispositivo"
            conFlecha: true
            onActivar: ajustes.abrirSub("agregar", "Agregar un dispositivo")
        }

        // RED
        Item { visible: conexiones.hayWifi || conexiones.hayBluetooth; width: parent.width; height: 13; Rectangle { x: 20; y: 8; width: parent.width - 40; height: 1; color: Qt.rgba(1, 1, 1, 0.14) } }
        Fila {
            fija: true
            titulo: "Red"
            tintaTitulo: ajustes.melon
            tamanoTitulo: 17
            tituloFuerte: true
        }
        Fila {
            titulo: "Cable"
            valor: conexiones.otrasConexiones.cable ? "Conectado" : "Sin conectar"
            conFlecha: true
            onActivar: ajustes.herramientasAvanzadas("kcm_networkmanagement")
        }
        Fila {
            titulo: "VPN"
            valor: conexiones.otrasConexiones.vpn ? conexiones.otrasConexiones.vpn : "Ninguna"
            conFlecha: true
            onActivar: ajustes.herramientasAvanzadas("kcm_networkmanagement")
        }

        // Lo que el equipo no tiene no ocupa espacio (ficha v3 § 6.1): solo esta línea al final
        Text {
            visible: !conexiones.hayWifi || !conexiones.hayBluetooth
            x: 20
            width: parent.width - 40
            topPadding: 14
            wrapMode: Text.Wrap
            text: (!conexiones.hayWifi && !conexiones.hayBluetooth ? "Este PC no tiene Wi-Fi ni Bluetooth."
                   : !conexiones.hayWifi ? "Este PC no tiene Wi-Fi." : "Este PC no tiene Bluetooth.")
                  + " Si conectas un adaptador, aparecerá aquí."
            font.family: "Montserrat"
            font.pixelSize: 13
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.55)
        }
    }

    // Subpanel: Conectarse (red con contraseña)
    Column {
        id: subConectar
        visible: ajustes.sub === "conectar"
        width: parent.width
        spacing: 14
        Item { width: 1; height: 4 }
        CampoClave {
            id: clave
            etiqueta: "Contraseña de la red"
            onAceptar: conexiones.conectarConClave()
        }
        Text {
            x: 20
            text: "La contraseña se guarda solo en este PC."
            font.family: "Montserrat"
            font.weight: Grosor.contenido
            font.pixelSize: 13
            color: Qt.rgba(1, 1, 1, 0.6)
        }
        Row {
            x: 20
            spacing: 12
            Boton { texto: "Cancelar"; onActivar: ajustes.volverDeSub() }
            Boton { texto: "Conectarse"; principal: true; onActivar: conexiones.conectarConClave() }
        }
    }

    // Subpanel: Agregar un dispositivo (Bluetooth)
    Column {
        id: subAgregar
        visible: ajustes.sub === "agregar"
        width: parent.width
        Text {
            x: 20
            width: parent.width - 40
            height: 40
            verticalAlignment: Text.AlignVCenter
            text: conexiones.nuevos.length ? "Elige el dispositivo para emparejarlo" : "Buscando dispositivos cerca… Ponlo en modo para emparejar."
            font.family: "Montserrat"
            font.weight: Grosor.contenido
            font.pixelSize: 15
            color: Qt.rgba(1, 1, 1, 0.74)
        }
        Repeater {
            model: ajustes.sub === "agregar" ? conexiones.nuevos : []
            delegate: Fila {
                required property var modelData
                titulo: modelData.name
                detalle: conexiones.emparejando[modelData.address] ? "Emparejando…" : ""
                conFlecha: true
                onActivar: conexiones.emparejar(modelData)
            }
        }
    }
}
