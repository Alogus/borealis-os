/*
 * Borealis OS · Todas las apps (docs/fichas/os-todas-las-apps.md v2), entrega 1.
 * En la Barra: el logo (círculo de 46, isotipo de 30; Compacto 38 y 24). Clic o tecla del logo:
 * Todas las apps a pantalla completa, encima del escritorio y sin tapar la Barra.
 * Reemplaza al lanzador provisional de Plasma.
 * Las apps fijadas viven en la Barra (una sola fuente): aquí solo se leen y se le piden cambios.
 */
import QtQuick
import Borealis.Texto
import QtQuick.Layouts
import QtQuick.Window
import QtCore
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.layershell as LayerShell
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: raiz

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    readonly property bool compacto: Plasmoid.configuration.compacto
    readonly property var ocultas: Plasmoid.configuration.ocultas || []
    // Distribución (cuántas caben) y forma (cómo se ven): la forma nunca cambia cuántas caben
    readonly property var distribuciones: ({ amplia: { columnas: 6, ficha: 72 },
                                             equilibrada: { columnas: 8, ficha: 64 },
                                             compacta: { columnas: 10, ficha: 56 } })
    readonly property var distribucion: distribuciones[Plasmoid.configuration.distribucion] || distribuciones.equilibrada
    readonly property bool circular: Plasmoid.configuration.forma === "circular"
    readonly property rect pantalla: Plasmoid.containment.screenGeometry

    property var apps: []
    readonly property string casa: StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace("file://", "")
    property var fijadas: []                  // como las guarda la Barra: "applications:<id>"
    property string fondo: ""

    function decir(texto) {
        if (typeof raiz.Accessible.announce === "function")
            raiz.Accessible.announce(texto)
    }

    // --- Datos: apps instaladas, apps fijadas y fondo (todo del PC) ----------------------------
    readonly property string cmdApps: "/usr/libexec/borealis-apps lista"
    readonly property string cmdFondo: "/usr/libexec/borealis-apps fondo"
    readonly property string cmdFijadas: "/usr/bin/borealis-barra fijadas"
    P5Support.DataSource {
        id: comandos
        engine: "executable"
        connectedSources: []
        onNewData: (fuente, datos) => {
            disconnectSource(fuente)
            const salida = (datos["stdout"] || "").trim()
            if (fuente === raiz.cmdApps) {
                try { raiz.apps = JSON.parse(salida) } catch (e) {}
            } else if (fuente === raiz.cmdFondo) {
                raiz.fondo = salida
            } else if (fuente.indexOf("baloosearch6") === 0 && fuente === raiz.cmdArchivos) {
                raiz.archivos = salida.split("\n").filter(x => x.startsWith("/"))
                raiz.consulta = raiz.consultaPedida
            } else if (fuente === raiz.cmdFijadas) {
                raiz.fijadas = salida ? salida.split("\n").filter(x => x) : []
            }
        }
    }
    function correr(cmd) { comandos.connectSource(cmd) }
    function comillas(t) { return "'" + String(t).replace(/'/g, "'\\''") + "'" }
    function leer() {
        correr(cmdApps)
        correr(cmdFondo)
        leerFijadas()
    }
    // Al arrancar está cerrada: si la sesión anterior terminó con Todas abierta, Aura no debe quedarse en la Barra
    Component.onCompleted: {
        avisarAura(false)
        Qt.callLater(leer)
    }

    // --- Búsqueda de archivos: el índice local de Plasma (nada sale a internet) -------------------
    property string consulta: ""             // la búsqueda a la que corresponden "archivos"
    property string consultaPedida: ""
    property string cmdArchivos: ""
    property var archivos: []
    Timer {
        id: esperarTecleo
        interval: 150
        onTriggered: {
            if (!raiz.consultaPedida) {
                raiz.archivos = []
                raiz.consulta = ""
                return
            }
            raiz.cmdArchivos = "baloosearch6 -l 6 -- " + raiz.comillas(raiz.consultaPedida)
            raiz.correr(raiz.cmdArchivos)
        }
    }
    function buscarArchivos(q) {
        consultaPedida = q
        esperarTecleo.restart()
    }
    function abrirArchivo(ruta) {
        correr("kioclient exec " + comillas(ruta))
        cerrar()
    }
    // Archivos todavía no busca en todo el equipo: "Ver todos" sigue con Dolphin (oculto en Todas las apps)
    function verTodos(q) {
        correr("kstart dolphin " + comillas("baloosearch:?json=" + encodeURIComponent(JSON.stringify({ searchString: q }))))
        cerrar()
    }
    // Solo cuando la persona lo pide. Hasta que Ajustes deje elegir el buscador: DuckDuckGo
    function buscarEnNavegador(q) {
        correr("xdg-open " + comillas("https://duckduckgo.com/?q=" + encodeURIComponent(q)))
        cerrar()
    }

    function estaFijada(app) {
        return !!app && !app.tv && fijadas.some(f => f === "applications:" + app.id || f.endsWith("/" + app.id))
    }

    // --- Lo que se hace con una app ------------------------------------------------------------
    function abrirApp(app) {
        correr("kioclient exec " + comillas(app.ruta))
        cerrar()
    }
    // Fijar y quitar los hace la Barra (ella avisa si está llena o si es la última app)
    // Por el archivo compartido de Borealis (la Barra vive en el mismo Plasma y lo revisa al instante)
    function pedirALaBarra(que, app) {
        compartido.setValue("barraPedido", Date.now() + " " + que + " applications:" + app.id)
        volverALeer.restart()
    }
    function leerFijadas() {
        const v = String(compartido.value("fijadas", ""))
        fijadas = v ? v.split("\n").filter(x => x) : []
    }
    Timer { id: volverALeer; interval: 400; onTriggered: raiz.leerFijadas() }
    // Modo fijar: clic = fijar o quitar (la Barra avisa si está llena o si es la última app).
    // El check cambia al instante y se confirma con la Barra medio segundo después.
    function alternarFijada(app) {
        if (estaFijada(app)) {
            if (fijadas.length > 1)
                fijadas = fijadas.filter(f => !(f === "applications:" + app.id || f.endsWith("/" + app.id)))
            pedirALaBarra("quitar", app)
            decir(app.nombre + " ya no está en la Barra")
        } else {
            fijadas = fijadas.concat(["applications:" + app.id])
            pedirALaBarra("fijar", app)
            decir(app.nombre + " fijada en la Barra")
        }
    }
    function accion(que, app) {
        if (que === "fijar" || que === "quitar") {
            pedirALaBarra(que, app)
            decir(app.nombre + (que === "fijar" ? " fijada en la Barra" : " ya no está en la Barra"))
        } else if (que === "ocultar") {
            // Como el prototipo: al ocultarla también deja de estar fijada
            Plasmoid.configuration.ocultas = ocultas.concat([app.id])
            if (estaFijada(app))
                pedirALaBarra("quitar", app)
            decir(app.nombre + " oculta")
        } else if (que === "mostrar") {
            Plasmoid.configuration.ocultas = ocultas.filter(x => x !== app.id)
            decir(app.nombre + " vuelve a la A a la Z")
        } else if (que === "carpeta") {
            correr("setsid -f borealis-archivos " + comillas(app.ruta))     // su carpeta, con el archivo elegido
            cerrar()
        } else if (que === "permisos") {
            // Hasta que exista Ajustes › Apps, responde Plasma
            correr("kstart systemsettings kcm_flatpak")
            cerrar()
        } else if (que === "desinstalar") {
            // Hasta que exista la Tienda, su ficha en Discover (allí se confirma)
            correr("kstart plasma-discover " + comillas("appstream://" + (app.flatpak || app.id.replace(/\.desktop$/, ""))))
            cerrar()
        }
    }

    // --- Aura baja a la Barra mientras Todas las apps está abierta -------------------------------
    Settings {
        id: compartido
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/borealis-aura.conf"
        category: "Aura"
    }
    function avisarAura(si) {
        compartido.setValue("todasAbierta", si)
        compartido.sync()
    }

    // --- Abrir y cerrar ---------------------------------------------------------------------
    readonly property bool abierta: ventana.visible
    property real cerradaEn: 0
    function abrir(modo) {
        leer()
        ventana.visible = true
        ventana.requestActivate()
        contenido.abrir(modo)
        avisarAura(true)
    }
    function cerrar() {
        if (ventana.visible && contenido.abierto) {
            cerradaEn = Date.now()
            contenido.cerrar()
            avisarAura(false)
        }
    }
    function alternar() {
        // El clic en el logo que la cerró (al salir de ella) no la vuelve a abrir
        if (contenido.abierto || Date.now() - cerradaEn < 300)
            cerrar()
        else
            abrir()
    }
    // Tecla del logo
    // El "+" de la Barra pide el modo fijar ("Tus apps a la mano") por el archivo compartido
    Plasmoid.onActivated: {
        const pedido = String(compartido.value("todasPedido", "")).split(" ")
        if (pedido[0] === "fijar" && Date.now() - Number(pedido[1]) < 3000) {
            compartido.setValue("todasPedido", "")
            abrir("fijar")
            return
        }
        alternar()
    }

    // A pantalla completa, sin tapar la Barra (respeta su espacio reservado)
    Window {
        id: ventana
        visible: false
        color: "transparent"
        flags: Qt.FramelessWindowHint
        LayerShell.Window.scope: "borealis-todas"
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
                raiz.cerrar()          // abrir otra cosa (o hacer clic en la Barra) la cierra
        }

        Todas {
            id: contenido
            anchors.fill: parent
            centro: raiz
            focus: true
            onCerrada: ventana.visible = false
        }
    }

    // --- En la Barra: el logo ------------------------------------------------------------------
    fullRepresentation: Item {
        id: pieza
        readonly property int lado: raiz.compacto ? 38 : 46
        Layout.preferredWidth: lado
        Layout.minimumWidth: lado
        Layout.maximumWidth: lado
        Layout.fillHeight: true

        Item {
            id: logo
            anchors.centerIn: parent
            width: pieza.lado
            height: pieza.lado
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: "Todas las apps"
            readonly property bool resaltado: areaLogo.containsMouse || activeFocus

            // Círculo, fondo blanco 8 %; abierta (o ratón encima): #26212B
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: logo.resaltado || raiz.abierta ? "#26212b" : Qt.rgba(1, 1, 1, 0.08)
            }
            // Abierta: anillo de 2 px con el degradado (prototipo)
            Rectangle {
                visible: raiz.abierta && !logo.resaltado
                anchors.fill: parent
                anchors.margins: -5
                radius: width / 2
                color: "transparent"
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Tema.uno }
                    GradientStop { position: 0.55; color: Tema.medio }
                    GradientStop { position: 1; color: Tema.dos }
                }
                Rectangle { anchors.fill: parent; anchors.margins: 2; radius: width / 2; color: "#1c1920" }
                z: -1
            }
            // El isotipo Fusión, a color (nunca dibujado a mano: viene de docs/marca/)
            Kirigami.Icon {
                anchors.centerIn: parent
                width: raiz.compacto ? 24 : 30
                height: width
                source: "borealis-logo"
            }
            Aro { visible: logo.resaltado; radio: logo.width / 2 }

            MouseArea {
                id: areaLogo
                anchors.fill: parent
                hoverEnabled: true
                onClicked: raiz.alternar()
            }
            Keys.onPressed: (e) => {
                if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                    raiz.alternar()
                    e.accepted = true
                }
            }
        }
    }
}
