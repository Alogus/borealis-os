/*
 * Borealis OS · Ajustes › Pantalla y sonido (ficha os-ajustes v2 § 5; el prototipo manda).
 * PANTALLA: Brillo (primero), Resolución y Escala (desplegables), Luz cálida (subpanel),
 * Varias pantallas (subpanel, solo con 2 o más) · SONIDO: Volumen (primero), Salida, Entrada.
 */
import QtQuick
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
    function opcionesDe(lista) {
        pulso
        const l = []
        for (let i = 0; i < lista.count; i++) {
            const o = lista.objectAt(i)
            if (o && o.objeto)
                l.push({ valor: String(i), texto: o.objeto.description, nota: "", objeto: o.objeto })
        }
        return l
    }
    readonly property var opcionesSalida: opcionesDe(listaSalidas)
    readonly property var opcionesEntrada: opcionesDe(listaEntradas)
    function actualDe(opciones, objeto) {
        const o = opciones.find(x => x.objeto === objeto)
        return o ? o.valor : ""
    }

    // =============================================================================================
    Column {
        id: principal
        visible: ajustes.sub === ""
        width: parent.width

        Seccion { titulo: "Pantalla"; tinta: ajustes.lily; separador: false }
        FilaDeslizador {
            titulo: "Brillo"
            icono: Iconos.sol
            disponible: ps.hayBrillo
            detalle: ps.hayBrillo ? "" : "Esta pantalla no deja cambiar el brillo"
            valor100: ps.brillo
            onMover: (v) => ps.ponerBrillo(v)
        }
        FilaDesplegable {
            titulo: "Resolución"
            visible: ps.resoluciones.length > 0
            opciones: ps.resoluciones
            actual: ps.resolucionActual
            onElegir: (v) => ps.pantalla(["output." + ps.principalSalida.name + ".mode." + v])
        }
        FilaDesplegable {
            titulo: "Escala"
            detalle: "Hace todo más grande o más pequeño"
            visible: !!ps.principalSalida
            opciones: ps.escalas
            actual: ps.escalaActual
            onElegir: (v) => ps.pantalla(["output." + ps.principalSalida.name + ".scale." + (parseInt(v) / 100)])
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
