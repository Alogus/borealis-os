/*
 * Borealis OS · Acomodar ventanas (ficha os-ventanas v1 § 4 y § 8; el prototipo manda).
 * - Media pantalla con margen de 8 a todos los lados (8 entre las dos).
 * - Ayuda para llenar el otro lado: al acomodar una ventana, la otra mitad muestra las demás
 *   ventanas abiertas (también las minimizadas) con el título "¿Qué ventana va aquí?".
 *   Clic en una → llena esa mitad. Clic afuera o "Esc" → el lado queda libre.
 *   Las no elegidas quedan exactamente como estaban.
 * - Teclado: flechas entre miniaturas, "Enter" elige, "Esc" deja el lado libre.
 */
import QtQuick
import Borealis.Texto
import QtQuick.Window as QW
import QtQuick.Shapes
import org.kde.kwin
import org.kde.kirigami as Kirigami

Item {
    id: raiz

    property var ventana: null      // la que se acaba de acomodar
    property string lado: ""        // "l" o "r": dónde quedó esa ventana
    property var lista: []          // las que pueden ir al otro lado
    property bool ocupado: false    // Borealis está acomodando la elegida: no abrir la ayuda otra vez
    property var area: ({ x: 0, y: 0, width: 0, height: 0 })      // espacio de las ventanas (sin la Barra)
    property var pantalla: ({ x: 0, y: 0, width: 0, height: 0 })  // la pantalla entera (con la Barra)

    readonly property real margen: 8

    // --- De qué lado quedó una ventana (media pantalla de alto completo) ----------------------
    // Un rectángulo de KWin como objeto simple {x, y, width, height}
    function rect(r) {
        if (!r)
            return { x: 0, y: 0, width: 0, height: 0 }
        if (r.width !== undefined && r.x !== undefined)
            return { x: r.x, y: r.y, width: r.width, height: r.height }
        const n = String(r).match(/-?\d+(\.\d+)?/g)
        if (n && n.length >= 4)
            return { x: +n[0], y: +n[1], width: +n[2], height: +n[3] }
        return { x: 0, y: 0, width: 0, height: 0 }
    }
    function areaDe(w) {
        return rect(Workspace.clientArea(Workspace.MaximizeArea, w))
    }

    // De qué lado quedó una ventana: media pantalla de alto completo, pegada a un lado
    function ladoDe(w) {
        if (!w || w.minimized)
            return ""
        return ladoGeom(w)
    }
    // Lo mismo sin mirar si está minimizada (el grupo se conserva al minimizar)
    function ladoGeom(w) {
        if (!w)
            return ""
        const a = areaDe(w)
        if (a.width <= 0)
            return ""
        if (w.height < a.height - 40 || w.y > a.y + 24)
            return ""
        // Media pantalla, o lo que deje la línea del medio (cada una al menos 320)
        if (w.width < 300 || w.width > a.width - 300)
            return ""
        if (Math.abs(w.x - a.x) < 24)
            return "l"
        if (Math.abs(w.x + w.width - (a.x + a.width)) < 24)
            return "r"
        return ""
    }

    function mismoEspacio(c) {
        if (c.onAllDesktops)
            return true
        const actual = Workspace.currentDesktop
        const lista = c.desktops
        if (!lista || !actual)
            return true
        for (let i = 0; i < lista.length; i++) {
            if (lista[i] && lista[i].id === actual.id)
                return true
        }
        return false
    }
    function mismaPantalla(a, b) {
        if (!a.output || !b.output)
            return true
        return a.output === b.output || a.output.name === b.output.name
    }

    // Margen de 8: KWin acomoda sin margen; se lo pone a todo el acomodo de esa pantalla
    function ponerMargen(t) {
        let r = t
        while (r.parent)
            r = r.parent
        if (r.padding !== raiz.margen)
            r.padding = raiz.margen
    }

    // Avisos en el registro mientras se prueba (journalctl … | grep borealis-acomodar)
    function aviso(texto) { console.warn("borealis-acomodar: " + texto) }

    function revisar(w) {
        const t = w.tile
        if (t)
            ponerMargen(t)
        const l = ladoDe(w)
        if (ayuda.visible && w === raiz.ventana && l !== raiz.lado) {
            cerrar(false)
            return
        }
        // La ayuda sale solo cuando la ventana LLEGA a un lado (no al cambiarle el tamaño con la línea)
        const id = String(w.internalId)
        const antes = raiz.ladosPrevios[id] || ""
        raiz.ladosPrevios[id] = l
        if (l === antes)
            return
        if (!l || raiz.ocupado || ayuda.visible || Workspace.activeWindow !== w)
            return

        // Siempre pregunta: también ofrece las maximizadas y las que ya ocupan el otro lado
        const candidatas = []
        const orden = Workspace.stackingOrder
        for (let i = orden.length - 1; i >= 0; i--) {
            const c = orden[i]
            if (c === w || !c.normalWindow || c.skipTaskbar || !c.caption || c.caption === ayuda.title || c.caption === mitad.title || c.caption === linea.title || !mismoEspacio(c) || !mismaPantalla(c, w))
                continue
            candidatas.push(c)
        }
        aviso("candidatas " + candidatas.length + " de " + orden.length)
        if (!candidatas.length)
            return

        raiz.ventana = w
        raiz.lado = l
        raiz.lista = candidatas
        raiz.area = areaDe(w)
        raiz.pantalla = rect(Workspace.clientArea(Workspace.FullScreenArea, w))
        if (raiz.pantalla.width <= 0)
            raiz.pantalla = raiz.area
        cuadricula.foco = 0
        ayuda.visible = true
        Qt.callLater(() => { if (ayuda.visible) mitad.visible = true })
    }

    function cerrar(volver) {
        if (!ayuda.visible)
            return
        mitad.visible = false
        ayuda.visible = false
        const w = raiz.ventana
        raiz.lista = []
        if (volver && w)
            Workspace.activeWindow = w
    }

    function elegir(c) {
        const l = raiz.lado
        cerrar(false)
        raiz.ocupado = true
        if (c.minimized)
            c.minimized = false
        Workspace.activeWindow = c
        if (l === "l")
            Workspace.slotWindowQuickTileRight()
        else
            Workspace.slotWindowQuickTileLeft()
        libre.restart()
    }
    Timer { id: libre; interval: 1500; onTriggered: raiz.ocupado = false }

    function vigilar(w) {
        if (!w || !w.normalWindow)
            return
        try { w.tileChanged.connect(() => espera.pedir(w)) } catch (e) { aviso("sin tileChanged: " + e) }
        try { w.quickTileModeChanged.connect(() => espera.pedir(w)) } catch (e) { aviso("sin quickTileModeChanged: " + e) }
    }
    // Un momento para que KWin termine de acomodar antes de mirar
    Timer {
        id: espera
        interval: 60
        property var cual: null
        function pedir(w) { cual = w; restart() }
        onTriggered: {
            if (!cual)
                return
            try {
                raiz.revisar(cual)
            } catch (e) {
                raiz.aviso("ERROR: " + e)
            }
        }
    }

    // Respaldo: mirar de qué lado está la ventana activa (por si KWin no avisa)
    property var ultima: null
    property string ultimoLado: ""
    Timer {
        interval: 250
        running: true
        repeat: true
        onTriggered: {
            const w = Workspace.activeWindow
            if (!w || !w.normalWindow) {
                raiz.ultima = w
                return
            }
            let l = ""
            try { l = raiz.ladoDe(w) } catch (e) { raiz.aviso("ERROR lado: " + e) }
            if (w !== raiz.ultima) {
                raiz.ultima = w
                raiz.ultimoLado = l
                return
            }
            if (l !== raiz.ultimoLado) {
                raiz.ultimoLado = l
                raiz.aviso("respaldo: " + w.caption + " lado=" + l)
                espera.pedir(w)
            }
        }
    }

    Component.onCompleted: {
        aviso("arrancó")
        const orden = Workspace.stackingOrder
        for (let i = 0; i < orden.length; i++)
            vigilar(orden[i])
    }
    Connections {
        target: Workspace
        function onWindowAdded(w) {
            if (w.caption === ayuda.title || w.caption === mitad.title || w.caption === linea.title)
                return
            raiz.vigilar(w)
        }
        function onWindowRemoved(w) {
            if (w === raiz.grupoL || w === raiz.grupoR)
                raiz.deshacerGrupo()
            if (!ayuda.visible)
                return
            if (w === raiz.ventana)
                raiz.cerrar(false)
            else
                raiz.lista = raiz.lista.filter(c => c !== w)
        }
        function onCurrentDesktopChanged() { raiz.cerrar(false) }
        // Respaldo del clic afuera: si otra ventana (o el escritorio) pasa a ser la activa, la ayuda se cierra
        function onWindowActivated(w) {
            // Grupo: al hacer clic en una, la otra sube con ella
            if (w && !raiz.soloUna && raiz.grupoL && raiz.grupoR && (w === raiz.grupoL || w === raiz.grupoR)) {
                const otra = w === raiz.grupoL ? raiz.grupoR : raiz.grupoL
                if (!otra.minimized) {
                    Workspace.raiseWindow(otra)
                    Workspace.raiseWindow(w)
                }
            }
            if (!ayuda.visible || raiz.ocupado || w === raiz.ventana)
                return
            raiz.aviso("otra ventana activa: " + (w ? w.caption : "ninguna"))
            raiz.cerrar(false)
        }
    }

    // --- Teclado: KWin no da el teclado a sus ventanas internas; mientras la ayuda está abierta,
    // "Esc", "Enter" y las flechas son atajos de KWin. Al cerrarla se sueltan.
    Loader {
        active: ayuda.visible
        sourceComponent: Item {
            ShortcutHandler { name: "Borealis acomodar: dejar libre"; text: "Acomodar: dejar este lado libre"; sequence: "Esc"; onActivated: raiz.cerrar(true) }
            ShortcutHandler { name: "Borealis acomodar: elegir"; text: "Acomodar: elegir la ventana"; sequence: "Return"; onActivated: cuadricula.elegirFoco() }
            ShortcutHandler { name: "Borealis acomodar: elegir 2"; text: "Acomodar: elegir la ventana (teclado numérico)"; sequence: "Enter"; onActivated: cuadricula.elegirFoco() }
            ShortcutHandler { name: "Borealis acomodar: izquierda"; text: "Acomodar: anterior"; sequence: "Left"; onActivated: cuadricula.mover(-1) }
            ShortcutHandler { name: "Borealis acomodar: derecha"; text: "Acomodar: siguiente"; sequence: "Right"; onActivated: cuadricula.mover(1) }
            ShortcutHandler { name: "Borealis acomodar: arriba"; text: "Acomodar: fila de arriba"; sequence: "Up"; onActivated: cuadricula.mover(-cuadricula.porFila) }
            ShortcutHandler { name: "Borealis acomodar: abajo"; text: "Acomodar: fila de abajo"; sequence: "Down"; onActivated: cuadricula.mover(cuadricula.porFila) }
        }
    }

    // --- Grupos de dos ventanas (ficha § 5) ---------------------------------------------------
    // Dos ventanas acomodadas lado a lado forman un grupo. Se deshace si una se arrastra,
    // se maximiza o se cierra (deja de estar en su lado).
    property var ladosPrevios: ({})
    property int correcciones: 0
    property var grupoL: null
    property var grupoR: null
    function deshacerGrupo() {
        if (grupoL || grupoR)
            aviso("grupo deshecho")
        restaurarMinimo()
        grupoL = null
        grupoR = null
    }

    // Ancho mínimo del grupo: KWin corre la división sin mirar el mínimo de cada app (Spotify, por
    // ejemplo, no se achica de cierto ancho y se salía de la pantalla). Mientras hay grupo, el acomodo
    // de esa pantalla usa como mínimo el de la más exigente de las dos (al menos 320).
    property var raizTiles: null
    property var minimoOriginal: null
    function raizDe(t) {
        let r = t
        while (r && r.parent)
            r = r.parent
        return r
    }
    function ajustarMinimo() {
        if (!grupoL || !grupoR || !grupoL.tile)
            return
        const r = raizDe(grupoL.tile)
        if (!r)
            return
        const pantalla = rect(Workspace.clientArea(Workspace.FullScreenArea, grupoL))
        if (pantalla.width <= 0)
            return
        const minL = grupoL.minSize ? grupoL.minSize.width : 0
        const minR = grupoR.minSize ? grupoR.minSize.width : 0
        const area = areaDe(grupoL)
        const ancho = Math.max(320, area.width / 3, minL, minR) + margen * 1.5 + 2
        const relativo = Math.min(0.49, ancho / pantalla.width)
        const actual = r.minimumSize
        if (raizTiles !== r) {
            raizTiles = r
            minimoOriginal = actual ? { width: actual.width, height: actual.height } : null
        }
        if (actual && Math.abs(actual.width - relativo) < 0.0005)
            return
        r.minimumSize = Qt.size(relativo, actual ? actual.height : 0)
        // Volver a repartir con el nuevo mínimo (si ya estaba desfasada, se corrige)
        grupoL.tile.resizeByPixels(-1, Qt.RightEdge)
        grupoL.tile.resizeByPixels(1, Qt.RightEdge)
        aviso("mínimo del grupo: " + Math.round(ancho) + " px")
    }
    // Ancho mínimo de cada ventana del grupo (decisión de Andrés): 1/3 de la pantalla, o el mínimo
    // de la app si es mayor. Al soltar el borde, si se pasó del límite o una quedó encima de la otra,
    // las dos vuelven al límite. Devuelve true si corrigió (se revisa de nuevo en la próxima vuelta).
    function corregirGrupo() {
        if (!grupoL.tile)
            return false
        const a = areaDe(grupoL)
        const pantalla = rect(Workspace.clientArea(Workspace.FullScreenArea, grupoL))
        if (a.width <= 0 || pantalla.width <= 0)
            return false
        const minL = Math.max(a.width / 3, grupoL.minSize ? grupoL.minSize.width : 0)
        const minR = Math.max(a.width / 3, grupoR.minSize ? grupoR.minSize.width : 0)
        const desde = a.x + margen + minL + margen / 2
        const hasta = a.x + a.width - margen - minR - margen / 2
        // Dónde está la división según KWin (el acomodo) y según las ventanas
        const rg = rect(grupoL.tile.relativeGeometry)
        const divisionTile = pantalla.x + (rg.x + rg.width) * pantalla.width
        const divisionVentanas = grupoL.x + grupoL.width + margen / 2
        const encima = grupoL.x + grupoL.width + margen > grupoR.x + 2
        const afuera = grupoR.x + grupoR.width > a.x + a.width - margen + 2
        let destino = Math.max(desde, Math.min(hasta, divisionVentanas))
        if (afuera)
            destino = Math.min(destino, a.x + a.width - margen - grupoR.width - margen / 2)
        destino = Math.max(desde, Math.min(hasta, destino))
        const fuera = Math.abs(destino - divisionTile) > 2 || Math.abs(destino - divisionVentanas) > 2
        if (!fuera && !encima && !afuera)
            return false
        const delta = destino - divisionTile
        if (Math.abs(delta) >= 1)
            grupoL.tile.resizeByPixels(delta, Qt.RightEdge)
        // Que las dos ventanas vuelvan a calzar en su lado
        grupoL.tile.resizeByPixels(-1, Qt.RightEdge)
        grupoL.tile.resizeByPixels(1, Qt.RightEdge)
        aviso("grupo corregido: división en " + Math.round(destino))
        return true
    }

    function restaurarMinimo() {
        if (raizTiles && minimoOriginal)
            raizTiles.minimumSize = Qt.size(minimoOriginal.width, minimoOriginal.height)
        raizTiles = null
        minimoOriginal = null
    }
    function revisarGrupo() {
        // Mientras se arrastra un borde no se toca nada; al soltar se revisa
        const orden = Workspace.stackingOrder
        for (let i = 0; i < orden.length; i++) {
            if (orden[i].resize && orden[i].normalWindow)
                return
        }
        // El grupo que manda: la ventana de más arriba de cada lado (en el Espacio actual)
        let l = null, r = null
        for (let i = orden.length - 1; i >= 0; i--) {
            const c = orden[i]
            if (!c.normalWindow || c.skipTaskbar || c.minimized || !c.caption || !mismoEspacio(c)
                    || c.caption === ayuda.title || c.caption === mitad.title || c.caption === linea.title)
                continue
            const lado = ladoGeom(c)
            if (lado === "l" && !l)
                l = c
            else if (lado === "r" && !r)
                r = c
        }
        if (l && r && mismaPantalla(l, r)) {
            if (l !== grupoL || r !== grupoR) {
                restaurarMinimo()
                grupoL = l
                grupoR = r
                correcciones = 0
                aviso("grupo: " + l.caption + " + " + r.caption)
            }
        } else if (grupoL && grupoR) {
            // Falta un lado: si es porque una del grupo está minimizada, el grupo se conserva
            const sigue = ladoGeom(grupoL) === "l" && ladoGeom(grupoR) === "r"
                && grupoL.maximizeMode === 0 && grupoR.maximizeMode === 0
                && (grupoL.minimized || grupoR.minimized)
            if (!sigue)
                deshacerGrupo()
            return
        } else {
            return
        }
        // Al soltar el borde: si se pasó del límite, se corrige (máx. 4 intentos seguidos)
        // (si tras 4 intentos no calza, se deja así hasta que cambie el grupo: nunca un bucle)
        if (correcciones < 4) {
            if (corregirGrupo()) {
                correcciones++
                return
            }
            correcciones = 0
        }
        ajustarMinimo()
    }
    Timer {
        interval: 300; running: true; repeat: true
        onTriggered: {
            try { raiz.revisarGrupo() } catch (e) { raiz.aviso("ERROR grupo: " + e) }
            try { raiz.publicarGrupo() } catch (e) { raiz.aviso("ERROR al avisar a la Barra: " + e) }
        }
    }

    // La Barra muestra el grupo al pasar el ratón por una ventana agrupada (ficha § 5): se le dice
    // qué dos ventanas lo forman (sus identificadores) en su configuración, a través de Plasma.
    property string grupoPublicado: "-"
    // Nombre de la app de una ventana (respuestas de diseño § 2.5): lo que va después de " — " en el
    // título ("Capturas — Dolphin" → "Dolphin"); si no hay, la clase de la app con mayúscula
    function nombreApp(c) {
        const t = String(c.caption || "")
        for (const sep of [" — ", " – ", " - "]) {
            const i = t.lastIndexOf(sep)
            if (i > 0)
                return t.substring(i + sep.length).trim()
        }
        const k = String(c.resourceClass || "").split(".").pop()
        return k ? k.charAt(0).toUpperCase() + k.slice(1) : t
    }
    function tituloSinApp(c) {
        const t = String(c.caption || "")
        const n = nombreApp(c)
        for (const sep of [" — ", " – ", " - "]) {
            if (t.endsWith(sep + n))
                return t.substring(0, t.length - sep.length - n.length).trim()
        }
        return t === n ? "" : t
    }
    function limpio(id) { return String(id).replace(/[{}]/g, "").toLowerCase() }
    function publicarGrupo() {
        const v = grupoL && grupoR ? limpio(grupoL.internalId) + " " + limpio(grupoR.internalId) : ""
        const firma = v + "|" + (grupoL ? grupoL.caption : "") + "|" + (grupoR ? grupoR.caption : "")
        if (firma === grupoPublicado)
            return
        grupoPublicado = firma
        avisarMarco.arguments = grupoL && grupoR ? [String(grupoL.caption), String(grupoR.caption)] : ["", ""]
        avisarMarco.call()
        avisarBarra.arguments = ["var p = panels(); for (var i = 0; i < p.length; i++) { var w = p[i].widgets('org.borealis.barra'); for (var j = 0; j < w.length; j++) { w[j].currentConfigGroup = ['General']; w[j].writeConfig('grupo', '" + v + "'); w[j].reloadConfig(); } }"]
        avisarBarra.call()
    }
    // El marco muestra "Mitad y mitad" en su menú solo en las ventanas del grupo (le avisamos sus títulos)
    DBusCall {
        id: avisarMarco
        service: "org.kde.KWin"
        path: "/BorealisMarco"
        dbusInterface: "org.borealis.Marco"
        method: "grupo"
    }
    ShortcutHandler {
        name: "Borealis acomodar: mitad y mitad"
        text: "Grupos: mitad y mitad"
        sequence: ""
        onActivated: {
            if (!raiz.grupoL || !raiz.grupoR || !raiz.grupoL.tile)
                return
            const a = raiz.areaGrupo
            raiz.grupoL.tile.resizeByPixels(a.x + a.width / 2 - raiz.division, Qt.RightEdge)
        }
    }
    DBusCall {
        id: avisarBarra
        service: "org.kde.plasmashell"
        path: "/PlasmaShell"
        dbusInterface: "org.kde.PlasmaShell"
        method: "evaluateScript"
    }
    // "Solo <app>" en la Barra: la próxima ventana del grupo que se active sube sola
    property bool soloUna: false
    ShortcutHandler {
        name: "Borealis acomodar: solo una"
        text: "Grupos: traer una ventana sin su compañera"
        sequence: ""
        onActivated: { raiz.soloUna = true; finSolo.restart() }
    }
    Timer { id: finSolo; interval: 1500; onTriggered: raiz.soloUna = false }

    // Dónde está la división entre las dos (en píxeles de la pantalla)
    readonly property real division: grupoL ? grupoL.x + grupoL.width + margen / 2 : 0
    readonly property var areaGrupo: grupoL ? areaDe(grupoL) : ({ x: 0, y: 0, width: 0, height: 0 })
    readonly property bool lineaVisible: !!grupoL && !!grupoR && !grupoL.minimized && !grupoR.minimized
        && (Workspace.activeWindow === grupoL || Workspace.activeWindow === grupoR)

    // La línea del medio: guía visual de 4 px del color de énfasis que se alarga al acercar el ratón
    // al borde compartido. El arrastre lo hace KWin con el borde de las ventanas (puntero de
    // redimensionar incluido): al estirar una ventana acomodada, la otra se ajusta sola.
    // (KWin no muestra punteros propios sobre sus ventanas internas: por eso la línea no recibe el ratón.)
    readonly property bool cercaDeLaLinea: {
        if (!lineaVisible)
            return false
        const p = Workspace.cursorPos
        const a = areaGrupo
        return Math.abs(p.x - division) <= 12 && p.y >= a.y && p.y <= a.y + a.height
    }
    QW.Window {
        id: linea
        transientParent: null
        flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint | Qt.WindowTransparentForInput
        color: "transparent"
        title: "Borealis: línea del medio"
        visible: raiz.lineaVisible && !ayuda.visible
        x: Math.round(raiz.division - 2)
        y: raiz.areaGrupo.y + raiz.margen
        width: 4
        height: Math.max(1, raiz.areaGrupo.height - 2 * raiz.margen)

        Rectangle {
            readonly property bool encendida: raiz.cercaDeLaLinea
            width: 4
            radius: 2
            color: "#b79cfe"
            opacity: encendida ? 1 : 0
            y: encendida ? parent.height * 0.08 : parent.height * 0.3
            height: parent.height - 2 * y
            Behavior on opacity { NumberAnimation { duration: 150 } }
            Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
        }
    }

    // --- La ayuda ------------------------------------------------------------------------------
    QW.Window {
        id: ayuda
        // Sin esto, Qt espera a que se muestre la pieza de afuera (que nunca se muestra)
        transientParent: null
        // Encima de todo (como la vista previa): si no, la ventana recién acomodada queda encima
        flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint
        // Casi invisible: así el clic afuera llega a la ayuda y no a la ventana de abajo
        color: Qt.rgba(0, 0, 0, 0.01)
        visible: false
        // Toda la pantalla, también la Barra: un clic en cualquier lugar fuera de la mitad cierra la ayuda
        x: raiz.pantalla.x
        y: raiz.pantalla.y
        width: raiz.pantalla.width
        height: raiz.pantalla.height
        title: "¿Qué ventana va aquí?"

        // Clic afuera: el lado queda libre
        MouseArea {
            anchors.fill: parent
            onPressed: raiz.aviso("clic afuera recibido")
            onClicked: raiz.cerrar(true)
        }
    }

    // La mitad libre, en su propia ventana para que KWin la desenfoque por detrás
    // (KWin desenfoca toda una ventana interna que lleva la marca "kwin_blur").
    QW.Window {
        id: mitad
        property bool kwin_blur: true
        transientParent: null
        flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint
        color: "transparent"
        visible: false
        title: "Borealis: la otra mitad"
        readonly property real ancho: raiz.area.width / 2
        x: raiz.area.x + (raiz.lado === "l" ? ancho + raiz.margen / 2 : raiz.margen)
        y: raiz.area.y + raiz.margen
        width: ancho - raiz.margen * 1.5
        height: raiz.area.height - 2 * raiz.margen

        Item {
            id: contenido
            focus: true
            anchors.fill: parent
            opacity: mitad.visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 150 } }

            Accessible.role: Accessible.Dialog
            Accessible.name: "¿Qué ventana va aquí? " + raiz.lista.length + (raiz.lista.length === 1 ? " ventana" : " ventanas")

            Keys.onEscapePressed: raiz.cerrar(true)
            Keys.onReturnPressed: cuadricula.elegirFoco()
            Keys.onEnterPressed: cuadricula.elegirFoco()
            Keys.onLeftPressed: cuadricula.mover(-1)
            Keys.onRightPressed: cuadricula.mover(1)
            Keys.onUpPressed: cuadricula.mover(-cuadricula.porFila)
            Keys.onDownPressed: cuadricula.mover(cuadricula.porFila)

            // Clic dentro de la mitad pero fuera de las tarjetas: también deja el lado libre
            MouseArea {
                anchors.fill: parent
                onClicked: raiz.cerrar(true)
            }

            // Fondo: Night 55 %, borde punteado blanco 25 %, radio 16
            Rectangle {
                anchors.fill: parent
                radius: 16
                color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.55)
            }
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: Qt.rgba(1, 1, 1, 0.25)
                    strokeWidth: 1
                    strokeStyle: ShapePath.DashLine
                    dashPattern: [4, 3]
                    fillColor: "transparent"
                    PathRectangle {
                        x: 0.5; y: 0.5
                        width: contenido.width - 1
                        height: contenido.height - 1
                        radius: 16
                    }
                }
            }

            // Tarjetas grandes en 2 columnas (pedido de Andrés): tan anchas como quepan, máx. 560
            readonly property int columnas: Math.min(2, Math.max(1, raiz.lista.length))
            readonly property int filas: Math.max(1, Math.ceil(raiz.lista.length / 2))
            readonly property real altoLibre: height - 48 - 30 - 20 - 32
            readonly property real anchoTarjeta: Math.max(160, Math.min(560,
                columnas === 1 ? width - 48 : (width - 48 - 16) / 2,
                ((altoLibre - (filas - 1) * 16) / filas - 50) / 0.6))

            Column {
                anchors.centerIn: parent
                width: parent.width - 48
                spacing: 16

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "¿Qué ventana va aquí?"
                    font.family: "Montserrat"
                    font.weight: Grosor.titulo
                    font.pixelSize: 20
                    color: "white"
                }

                Flow {
                    id: cuadricula
                    property int foco: 0
                    readonly property int porFila: contenido.columnas
                    function mover(d) {
                        if (!raiz.lista.length)
                            return
                        foco = Math.max(0, Math.min(raiz.lista.length - 1, foco + d))
                    }
                    function elegirFoco() {
                        if (raiz.lista[foco])
                            raiz.elegir(raiz.lista[foco])
                    }
                    width: contenido.columnas * contenido.anchoTarjeta + (contenido.columnas - 1) * spacing
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 16

                    Repeater {
                        model: raiz.lista
                        Item {
                            id: tarjeta
                            required property var modelData
                            required property int index
                            readonly property bool encendida: area.containsMouse || cuadricula.foco === index
                            width: contenido.anchoTarjeta
                            height: 52 + Math.round(contenido.anchoTarjeta * 0.6) + 10
                            readonly property string app: raiz.nombreApp(modelData)
                            readonly property string tituloVentana: raiz.tituloSinApp(modelData)

                            Accessible.role: Accessible.Button
                            Accessible.name: modelData.caption + (modelData.minimized ? ", minimizada" : "")

                            Rectangle {
                                anchors.fill: parent
                                radius: 16
                                color: "#1b181f"
                                border.width: 1
                                border.color: Qt.rgba(1, 1, 1, 0.16)
                            }
                            Row {
                                x: 12
                                width: parent.width - 24
                                height: 52
                                spacing: 10
                                Kirigami.Icon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 20
                                    height: 20
                                    source: tarjeta.modelData.icon
                                }
                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 30 - (minimizada.visible ? minimizada.width + 10 : 0)
                                    spacing: 1
                                    Text {
                                        width: parent.width
                                        text: tarjeta.app
                                        elide: Text.ElideRight
                                        font.family: "Montserrat"
                                        font.pixelSize: 14
                                        font.weight: Grosor.contenido
                                        color: "white"
                                    }
                                    Text {
                                        visible: tarjeta.tituloVentana !== "" && tarjeta.tituloVentana !== tarjeta.app
                                        width: parent.width
                                        text: tarjeta.tituloVentana
                                        elide: Text.ElideRight
                                        font.family: "Montserrat"
                                        font.pixelSize: 12
                                        font.weight: Grosor.contenido
                                        color: Qt.rgba(1, 1, 1, 0.6)
                                    }
                                }
                                Text {
                                    id: minimizada
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: tarjeta.modelData.minimized
                                    text: "· minimizada"
                                    font.family: "Montserrat"
                                    font.pixelSize: 12
                                    font.weight: Grosor.contenido
                                    color: Qt.rgba(1, 1, 1, 0.6)
                                }
                            }
                            Rectangle {
                                x: 10
                                y: 52
                                width: parent.width - 20
                                height: parent.height - 62
                                radius: 10
                                color: Qt.rgba(1, 1, 1, 0.06)
                                WindowThumbnail {
                                    anchors.fill: parent
                                    anchors.margins: 6
                                    client: tarjeta.modelData
                                }
                            }
                            Aro {
                                visible: tarjeta.encendida
                                radio: 16
                            }
                            MouseArea {
                                id: area
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: cuadricula.foco = tarjeta.index
                                onClicked: { raiz.aviso("clic en " + tarjeta.modelData.caption); raiz.elegir(tarjeta.modelData) }
                            }
                        }
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Clic afuera o \"Esc\" deja este lado libre"
                    font.family: "Montserrat"
                    font.pixelSize: 13
                    font.weight: Grosor.contenido
                    color: Qt.rgba(1, 1, 1, 0.65)
                }
            }
        }
    }
}
