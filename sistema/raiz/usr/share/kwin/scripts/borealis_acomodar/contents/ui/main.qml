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
        const a = areaDe(w)
        if (a.width <= 0)
            return ""
        if (w.height < a.height - 40 || w.y > a.y + 24)
            return ""
        if (w.width < a.width * 0.3 || w.width > a.width * 0.7)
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
        aviso("revisar " + w.caption + " tile=" + (t ? "sí" : "ninguno") + " activa=" + (Workspace.activeWindow === w) + " ocupado=" + raiz.ocupado + " visible=" + ayuda.visible)
        if (t)
            ponerMargen(t)
        const l = ladoDe(w)
        if (ayuda.visible && w === raiz.ventana && l !== raiz.lado) {
            cerrar(false)
            return
        }
        if (!l || raiz.ocupado || ayuda.visible || Workspace.activeWindow !== w)
            return

        // Siempre pregunta: también ofrece las maximizadas y las que ya ocupan el otro lado
        const candidatas = []
        const orden = Workspace.stackingOrder
        for (let i = orden.length - 1; i >= 0; i--) {
            const c = orden[i]
            aviso("  " + c.caption + " normal=" + c.normalWindow + " skip=" + c.skipTaskbar + " espacio=" + mismoEspacio(c) + " pantalla=" + mismaPantalla(c, w))
            if (c === w || !c.normalWindow || c.skipTaskbar || !c.caption || c.caption === ayuda.title || !mismoEspacio(c) || !mismaPantalla(c, w))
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
        aviso("ayuda en " + ayuda.x + "," + ayuda.y + " " + ayuda.width + "x" + ayuda.height + " lado " + l)
    }

    function cerrar(volver) {
        if (!ayuda.visible)
            return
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
    property string ultimaFirma: ""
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
            const firma = w.caption + " " + Math.round(w.x) + "," + Math.round(w.y) + " " + Math.round(w.width) + "x" + Math.round(w.height)
            if (firma !== raiz.ultimaFirma) {
                raiz.ultimaFirma = firma
                let area = ""
                try { area = JSON.stringify(raiz.areaDe(w)) + " crudo=" + String(Workspace.clientArea(Workspace.MaximizeArea, w)) } catch (e) { area = "ERROR " + e }
                raiz.aviso("ve " + firma + " lado=" + l + " tile=" + (w.tile ? "sí" : "no") + " area=" + area)
            }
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
            if (w.caption === ayuda.title)
                return
            raiz.vigilar(w)
        }
        function onWindowRemoved(w) {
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

        Item {
            id: contenido
            focus: true
            readonly property real mitad: raiz.area.width / 2
            x: raiz.area.x - raiz.pantalla.x + (raiz.lado === "l" ? mitad + raiz.margen / 2 : raiz.margen)
            y: raiz.area.y - raiz.pantalla.y + raiz.margen
            width: mitad - raiz.margen * 1.5
            height: raiz.area.height - 2 * raiz.margen
            opacity: ayuda.visible ? 1 : 0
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

            // El clic dentro de la mitad (fuera de las miniaturas) no cierra
            MouseArea { anchors.fill: parent }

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

            Column {
                anchors.centerIn: parent
                width: parent.width - 40
                spacing: 16

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "¿Qué ventana va aquí?"
                    font.family: "Gloock"
                    font.pixelSize: 24
                    color: "white"
                }

                Flow {
                    id: cuadricula
                    property int foco: 0
                    readonly property int porFila: Math.max(1, Math.floor((width + spacing) / (190 + spacing)))
                    function mover(d) {
                        if (!raiz.lista.length)
                            return
                        foco = Math.max(0, Math.min(raiz.lista.length - 1, foco + d))
                    }
                    function elegirFoco() {
                        if (raiz.lista[foco])
                            raiz.elegir(raiz.lista[foco])
                    }
                    // Centrado: el ancho justo de las tarjetas que caben por fila
                    width: Math.min(parent.width, Math.min(raiz.lista.length, Math.max(1, Math.floor((parent.width + 14) / 204))) * 204 - 14)
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 14

                    Repeater {
                        model: raiz.lista
                        Item {
                            id: tarjeta
                            required property var modelData
                            required property int index
                            readonly property bool encendida: area.containsMouse || cuadricula.foco === index
                            width: 190
                            height: 30 + 96 + 8

                            Accessible.role: Accessible.Button
                            Accessible.name: modelData.caption + (modelData.minimized ? ", minimizada" : "")

                            Rectangle {
                                anchors.fill: parent
                                radius: 14
                                color: "#1b181f"
                                border.width: 1
                                border.color: Qt.rgba(1, 1, 1, 0.16)
                            }
                            Row {
                                x: 10
                                width: parent.width - 20
                                height: 30
                                spacing: 8
                                Kirigami.Icon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 16
                                    height: 16
                                    source: tarjeta.modelData.icon
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 24 - (minimizada.visible ? minimizada.width + 8 : 0)
                                    text: tarjeta.modelData.caption
                                    elide: Text.ElideRight
                                    font.family: "Montserrat"
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                    color: "white"
                                }
                                Text {
                                    id: minimizada
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: tarjeta.modelData.minimized
                                    text: "· minimizada"
                                    font.family: "Montserrat"
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                    color: Qt.rgba(1, 1, 1, 0.6)
                                }
                            }
                            Rectangle {
                                x: 8
                                y: 30
                                width: parent.width - 16
                                height: 96
                                radius: 8
                                color: Qt.rgba(1, 1, 1, 0.06)
                                WindowThumbnail {
                                    anchors.fill: parent
                                    anchors.margins: 6
                                    client: tarjeta.modelData
                                }
                            }
                            Aro {
                                visible: tarjeta.encendida
                                radio: 14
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
                    font.weight: Font.Medium
                    color: Qt.rgba(1, 1, 1, 0.65)
                }
            }
        }
    }
}
