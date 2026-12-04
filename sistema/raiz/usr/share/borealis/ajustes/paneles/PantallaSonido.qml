/*
 * Borealis OS · Ajustes › Pantalla y sonido (ficha os-ajustes v2 § 5; el prototipo manda).
 * PANTALLA: Brillo (primero), Resolución y Escala (desplegables), Luz cálida (subpanel),
 * Varias pantallas (subpanel, solo con 2 o más) · SONIDO: Volumen (primero), Salida, Entrada.
 */
import QtQuick
import Borealis.Texto
import org.kde.plasma.private.volume as Sonido
import org.kde.plasma.private.brightnesscontrolplugin as Brillo
import "../iconos.js" as Iconos
import ".."

Item {
    id: ps
    width: parent ? parent.width : 0
    height: (ajustes.sub === "" ? principal : ajustes.sub === "calida" ? subCalida : subPantallas).height

    // --- Brillo (servicio de energía de Plasma) --------------------------------------------------
    Brillo.ScreenBrightnessControl { id: pantallasBrillo; isSilent: false }
    Instantiator {
        id: listaBrillo
        model: pantallasBrillo.displays
        delegate: QtObject {
            readonly property string nombre: model.displayName
            readonly property real valor: model.brightness
            readonly property real maximo: model.maxBrightness
        }
    }
    readonly property var pantallaBrillo: listaBrillo.count > 0 ? listaBrillo.objectAt(0) : null
    readonly property bool hayBrillo: pantallasBrillo.isBrightnessAvailable && !!pantallaBrillo && pantallaBrillo.maximo > 0
    readonly property real brillo: hayBrillo ? pantallaBrillo.valor / pantallaBrillo.maximo * 100 : 0
    function ponerBrillo(v) {
        if (hayBrillo)
            pantallasBrillo.setBrightness(pantallaBrillo.nombre, Math.max(1, Math.round(v / 100 * pantallaBrillo.maximo)))
    }

    // --- Pantallas (resolución, escala, varias) con kscreen-doctor ------------------------------
    property var salidas: []          // pantallas conectadas
    property var principalSalida: null
    function leerPantallas() { sistema.preguntar("pantallas", "kscreen-doctor", ["-j"]) }
    Connections {
        target: sistema
        function onRespuesta(id, texto) {
            if (id !== "pantallas")
                return
            try {
                const d = JSON.parse(texto)
                const l = (d.outputs || []).filter(o => o.connected)
                ps.salidas = l
                ps.principalSalida = l.filter(o => o.enabled).sort((a, b) => (a.priority || 99) - (b.priority || 99))[0] || null
            } catch (e) {
                ps.salidas = []
                ps.principalSalida = null
            }
        }
    }
    Component.onCompleted: { leerPantallas(); leerCalida() }
    function pantalla(args) {
        sistema.ejecutar("kscreen-doctor", args)
        relectura.restart()
    }
    // Revisión UX § 3.1-1: Escala y Resolución piden confirmación; si nadie responde, vuelven solas
    property var confirmar: null          // {texto, deshacer: [args], quedan}
    function cambiarConConfirmacion(texto, args, deshacer) {
        if (confirmar)
            pantalla(confirmar.deshacer)
        pantalla(args)
        confirmar = { texto: texto, deshacer: deshacer }
        quedan = 15
        cuenta.restart()
        Qt.callLater(() => ajustes.enfocarFila(mantener))
    }
    property int quedan: 15
    Timer {
        id: cuenta
        interval: 1000
        repeat: true
        onTriggered: {
            ps.quedan--
            if (ps.quedan <= 0)
                ps.volverAtras()
        }
    }
    function volverAtras() {
        cuenta.stop()
        if (confirmar)
            pantalla(confirmar.deshacer)
        confirmar = null
    }
    function mantenerCambio() {
        cuenta.stop()
        confirmar = null
    }
    Timer { id: relectura; interval: 1200; onTriggered: ps.leerPantallas() }

    readonly property var resoluciones: {
        const o = principalSalida
        if (!o)
            return []
        const porTamano = {}
        for (const m of o.modes || []) {
            const k = m.size.width + "x" + m.size.height
            if (!porTamano[k] || m.refreshRate > porTamano[k].refreshRate)
                porTamano[k] = m
        }
        const preferida = (o.modes || []).find(m => (o.preferredModes || []).indexOf(m.id) >= 0)
        const actual = (o.modes || []).find(m => String(m.id) === String(o.currentModeId))
        // Revisión UX § 3.1-5: nada de modos raros (como "2559 × 1251"): las estándar que caben,
        // la nativa (Recomendada) y la que está puesta
        const normales = ["3840x2160", "3440x1440", "2560x1600", "2560x1440", "2560x1080", "1920x1200", "1920x1080",
                          "1680x1050", "1600x900", "1440x900", "1366x768", "1280x800", "1280x720", "1024x768"]
        const ancho = preferida ? preferida.size.width : 1e9
        const alto = preferida ? preferida.size.height : 1e9
        for (const k of Object.keys(porTamano)) {
            const m = porTamano[k]
            const esNativa = preferida && m.size.width === preferida.size.width && m.size.height === preferida.size.height
            const esActual = actual && m.size.width === actual.size.width && m.size.height === actual.size.height
            if (!esNativa && !esActual && (normales.indexOf(k) < 0 || m.size.width > ancho || m.size.height > alto))
                delete porTamano[k]
        }
        return Object.values(porTamano)
            .sort((a, b) => b.size.width * b.size.height - a.size.width * a.size.height)
            .map(m => ({
                valor: String(m.id),
                texto: m.size.width + " × " + m.size.height,
                nota: preferida && preferida.size.width === m.size.width && preferida.size.height === m.size.height ? "Recomendada" : ""
            }))
    }
    readonly property string resolucionActual: {
        const o = principalSalida
        if (!o)
            return ""
        const m = (o.modes || []).find(x => String(x.id) === String(o.currentModeId))
        if (!m)
            return ""
        const igual = resoluciones.find(r => r.texto === m.size.width + " × " + m.size.height)
        return igual ? igual.valor : String(m.id)
    }
    readonly property var escalas: [100, 125, 150, 175, 200].map(v => ({ valor: String(v), texto: v + " %", nota: "" }))
    readonly property string escalaActual: principalSalida ? String(Math.round((principalSalida.scale || 1) * 100)) : "100"

    // --- Luz cálida (KWin) ------------------------------------------------------------------------
    // Ahora = cálida siempre; al atardecer = de 19:00 a 6:00 por la hora de tu región (sin ubicación)
    property bool calidaAhora: false
    property bool calidaSola: false
    property real intensidad: 50
    function leerCalida() {
        const activa = sistema.leer("kwinrc", "NightColor", "Active", "false") === "true"
        const modo = sistema.leer("kwinrc", "NightColor", "Mode", "Automatic")
        calidaAhora = activa && modo === "Constant"
        calidaSola = activa && modo === "Timings"
        const t = parseInt(sistema.leer("kwinrc", "NightColor", "NightTemperature", "4500"))
        intensidad = Math.max(0, Math.min(100, (6500 - t) / 40))
    }
    function guardarCalida() {
        const activa = calidaAhora || calidaSola
        sistema.escribir("kwinrc", "NightColor", "Active", activa ? "true" : "false")
        sistema.escribir("kwinrc", "NightColor", "Mode", calidaAhora ? "Constant" : "Timings")
        sistema.escribir("kwinrc", "NightColor", "EveningBeginFixed", "1900")
        sistema.escribir("kwinrc", "NightColor", "MorningBeginFixed", "0600")
        sistema.escribir("kwinrc", "NightColor", "NightTemperature", String(Math.round(6500 - intensidad * 40)))
        sistema.ejecutar("dbus-send", ["--session", "--type=method_call", "--dest=org.kde.KWin", "/KWin", "org.kde.KWin.reconfigure"])
    }
    Timer { id: guardarIntensidad; interval: 250; onTriggered: ps.guardarCalida() }

    // --- Sonido (PipeWire) ------------------------------------------------------------------------
    readonly property var salidaSonido: Sonido.PreferredDevice.sink
    readonly property var entradaSonido: Sonido.PreferredDevice.source
    readonly property real volumen: salidaSonido ? (salidaSonido.muted ? 0 : salidaSonido.volume / Sonido.PulseAudio.NormalVolume * 100) : 0
    function ponerVolumen(v) {
        if (!salidaSonido)
            return
        salidaSonido.volume = Math.round(v / 100 * Sonido.PulseAudio.NormalVolume)
        salidaSonido.muted = v <= 0
    }
    Instantiator {
        id: listaSalidas
        model: Sonido.SinkModel {}
        delegate: QtObject { readonly property var objeto: model.PulseObject }
    }
    Instantiator {
        id: listaEntradas
        model: Sonido.SourceModel {}
        delegate: QtObject { readonly property var objeto: model.PulseObject }
    }
    property int pulso: 0
    Timer { interval: 1500; repeat: true; running: true; onTriggered: ps.pulso++ }
    // Revisión UX § 3.1-5: nombres para personas ("Parlantes del PC", "Audífonos", "Monitor (HDMI)"…),
    // nunca el nombre técnico ("Audio Interno Estéreo analógico")
    function nombreAmable(o, entrada) {
        const n = String(o.name || "").toLowerCase()
        let puerto = ""
        try {
            const p = o.ports && o.ports[o.activePortIndex]
            puerto = String(p ? (p.name || "") + " " + (p.description || "") : "").toLowerCase()
        } catch (e) {}
        if (n.indexOf("bluez") >= 0)
            return o.description || (entrada ? "Micrófono Bluetooth" : "Audífonos Bluetooth")
        if (n.indexOf("hdmi") >= 0 || puerto.indexOf("hdmi") >= 0 || n.indexOf("displayport") >= 0)
            return entrada ? "Micrófono del monitor" : "Monitor (HDMI)"
        if (puerto.indexOf("headphone") >= 0 || puerto.indexOf("headset") >= 0 || puerto.indexOf("auricular") >= 0)
            return entrada ? "Micrófono de los audífonos" : "Audífonos"
        if (n.indexOf("usb") >= 0)
            return entrada ? "Micrófono USB" : "Audífonos USB"
        return entrada ? "Micrófono del PC" : "Parlantes del PC"
    }
    function opcionesDe(lista, entrada) {
        pulso
        const l = []
        const vistos = {}
        for (let i = 0; i < lista.count; i++) {
            const o = lista.objectAt(i)
            if (!o || !o.objeto)
                continue
            let nombre = nombreAmable(o.objeto, entrada)
            vistos[nombre] = (vistos[nombre] || 0) + 1
            if (vistos[nombre] > 1)
                nombre += " " + vistos[nombre]
            l.push({ valor: String(i), texto: nombre, nota: "", objeto: o.objeto })
        }
        return l
    }
    readonly property var opcionesSalida: opcionesDe(listaSalidas, false)
    readonly property var opcionesEntrada: opcionesDe(listaEntradas, true)
    function actualDe(opciones, objeto) {
        const o = opciones.find(x => x.objeto === objeto)
        return o ? o.valor : ""
    }

    // =============================================================================================
    Column {
        id: principal
        visible: ajustes.sub === ""
        width: parent.width

        // "¿Mantener este tamaño?" (Melon 14 %, borde Melon 45 %, radio 20) con cuenta atrás de 15 s
        Item {
            visible: !!ps.confirmar
            width: parent.width
            height: visible ? franja.height + 12 : 0
            Rectangle {
                id: franja
                x: 0
                width: parent.width
                height: textosFranja.implicitHeight + 32
                radius: 20
                color: Qt.rgba(254 / 255, 149 / 255, 101 / 255, 0.14)
                border.width: 1
                border.color: Qt.rgba(254 / 255, 149 / 255, 101 / 255, 0.45)
                Column {
                    id: textosFranja
                    x: 20
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - botonesFranja.width - 56
                    spacing: 3
                    Text {
                        width: parent.width
                        wrapMode: Text.Wrap
                        text: ps.confirmar ? ps.confirmar.texto : ""
                        font.family: "Montserrat"
                        font.pixelSize: 16
                        font.weight: Grosor.titulo
                        color: "white"
                    }
                    Text {
                        width: parent.width
                        wrapMode: Text.Wrap
                        text: "Si no eliges, vuelve a la anterior en " + ps.quedan + " s."
                        font.family: "Montserrat"
                        font.pixelSize: 13
                        font.weight: Grosor.contenido
                        color: Qt.rgba(1, 1, 1, 0.74)
                    }
                }
                Row {
                    id: botonesFranja
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10
                    Boton { texto: "Volver"; onActivar: ps.volverAtras() }
                    Boton { id: mantener; texto: "Mantener"; principal: true; onActivar: ps.mantenerCambio() }
                }
            }
        }

        Seccion { titulo: "Pantalla"; tinta: ajustes.lily; separador: false }
        FilaDeslizador {
            titulo: "Brillo"
            visible: ps.hayBrillo
            icono: Iconos.sol
            valor100: ps.brillo
            onMover: (v) => ps.ponerBrillo(v)
        }
        // Revisión UX § 3.1-6: brillo honesto (nunca un control que no hace nada)
        Fila {
            visible: !ps.hayBrillo
            fija: true
            titulo: "Brillo"
            valor: "Este monitor se ajusta desde sus propios botones"
        }
        FilaDesplegable {
            titulo: "Resolución"
            visible: ps.resoluciones.length > 0
            opciones: ps.resoluciones
            actual: ps.resolucionActual
            onElegir: (v) => {
                if (v === ps.resolucionActual)
                    return
                const n = ps.principalSalida.name
                ps.cambiarConConfirmacion("¿Mantener esta resolución?", ["output." + n + ".mode." + v], ["output." + n + ".mode." + ps.resolucionActual])
            }
        }
        FilaDesplegable {
            titulo: "Escala"
            detalle: "Hace todo más grande o más pequeño"
            visible: !!ps.principalSalida
            opciones: ps.escalas
            actual: ps.escalaActual
            onElegir: (v) => {
                if (v === ps.escalaActual)
                    return
                const n = ps.principalSalida.name
                ps.cambiarConConfirmacion("¿Mantener este tamaño?", ["output." + n + ".scale." + (parseInt(v) / 100)], ["output." + n + ".scale." + (parseInt(ps.escalaActual) / 100)])
            }
        }
        Fila {
            titulo: "Luz cálida"
            valor: ps.calidaAhora ? "Encendida" : ps.calidaSola ? "Al atardecer" : "Apagada"
            conFlecha: true
            onActivar: ajustes.abrirSub("calida", "Luz cálida")
        }
        Fila {
            titulo: "Varias pantallas"
            visible: ps.salidas.length > 1
            valor: ps.salidas.length + " pantallas"
            conFlecha: true
            onActivar: ajustes.abrirSub("pantallas", "Varias pantallas")
        }

        Seccion { titulo: "Sonido"; tinta: ajustes.peach }
        FilaDeslizador {
            titulo: "Volumen"
            icono: Iconos.parlante
            disponible: !!ps.salidaSonido
            valor100: ps.volumen
            onMover: (v) => ps.ponerVolumen(v)
        }
        FilaDesplegable {
            titulo: "Salida"
            visible: ps.opcionesSalida.length > 0
            opciones: ps.opcionesSalida
            actual: ps.actualDe(ps.opcionesSalida, ps.salidaSonido)
            onElegir: (v) => { const o = ps.opcionesSalida.find(x => x.valor === v); if (o) o.objeto.default = true }
        }
        FilaDesplegable {
            titulo: "Entrada (micrófono)"
            visible: ps.opcionesEntrada.length > 0
            opciones: ps.opcionesEntrada
            actual: ps.actualDe(ps.opcionesEntrada, ps.entradaSonido)
            onElegir: (v) => { const o = ps.opcionesEntrada.find(x => x.valor === v); if (o) o.objeto.default = true }
        }
    }

    // Subpanel: Luz cálida
    Column {
        id: subCalida
        visible: ajustes.sub === "calida"
        width: parent.width
        FilaInterruptor {
            titulo: "Luz cálida ahora"
            encendido: ps.calidaAhora
            onCambiar: (si) => { ps.calidaAhora = si; ps.guardarCalida() }
        }
        FilaInterruptor {
            titulo: "Encender sola al atardecer"
            detalle: "Se apaga al amanecer. Usa la hora de tu región, sin ubicación"
            encendido: ps.calidaSola
            onCambiar: (si) => { ps.calidaSola = si; ps.guardarCalida() }
        }
        FilaDeslizador {
            titulo: "Intensidad"
            valor100: ps.intensidad
            onMover: (v) => { ps.intensidad = v; guardarIntensidad.restart() }
        }
    }

    // Subpanel: Varias pantallas (sin arrastrar todavía: modo y pantalla principal)
    Column {
        id: subPantallas
        visible: ajustes.sub === "pantallas"
        width: parent.width
        readonly property var segunda: ps.salidas.find(o => o !== ps.principalSalida) || null
        readonly property string modo: !segunda ? "ext" : !segunda.enabled ? "solo" : (segunda.pos && ps.principalSalida && ps.principalSalida.pos && segunda.pos.x === ps.principalSalida.pos.x && segunda.pos.y === ps.principalSalida.pos.y) ? "dup" : "ext"
        Text {
            x: 20
            width: parent.width - 40
            wrapMode: Text.Wrap
            lineHeight: 1.45
            text: subPantallas.modo === "dup" ? "Las dos pantallas muestran lo mismo. Útil para presentar."
                : subPantallas.modo === "solo" ? "Solo se usa la pantalla principal; la otra queda apagada."
                : "Las dos pantallas forman un solo escritorio. La principal es donde viven la Barra y Aura."
            font.family: "Montserrat"
            font.weight: Grosor.contenido
            font.pixelSize: 15
            color: Qt.rgba(1, 1, 1, 0.74)
            bottomPadding: 10
        }
        FilaSelector {
            titulo: "Cómo usar la otra pantalla"
            opciones: [{ valor: "ext", texto: "Extender" }, { valor: "dup", texto: "Duplicar" }, { valor: "solo", texto: "Solo la principal" }]
            actual: subPantallas.modo
            onElegir: (v) => {
                const s = subPantallas.segunda, p = ps.principalSalida
                if (!s || !p)
                    return
                if (v === "solo")
                    ps.pantalla(["output." + s.name + ".disable"])
                else if (v === "dup")
                    ps.pantalla(["output." + s.name + ".enable", "output." + s.name + ".position." + p.pos.x + "," + p.pos.y])
                else
                    ps.pantalla(["output." + s.name + ".enable", "output." + s.name + ".position." + (p.pos.x + p.size.width) + "," + p.pos.y])
            }
        }
        FilaDesplegable {
            titulo: "Pantalla principal"
            detalle: "Ahí viven la Barra y Aura"
            opciones: ps.salidas.map((o, i) => ({ valor: o.name, texto: (i + 1) + " · " + o.name, nota: "" }))
            actual: ps.principalSalida ? ps.principalSalida.name : ""
            onElegir: (v) => ps.pantalla(["output." + v + ".priority.1"])
        }
    }
}
