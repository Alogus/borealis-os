/*
 * Borealis OS · Conoce Borealis (ficha os-bienvenida v3, parte 2 · §§ 6 a 11). La app para personalizar y
 * conocer Borealis a su ritmo.
 * Ventana del kit de apps, forma N2: 1010 × 604, el cristal de la Bienvenida, la pastilla de ventana
 * arriba a la derecha y un lateral de 236 (a 12 del borde, radio 18, blanco 4 %) con el avance
 * "<n> de 10", la barra con el degradado de la mezcla y los pasos en grupos (PERSONALIZA · CONOCE ·
 * Apoya), cada uno con su check. Se puede ir a cualquier paso desde el lateral.
 * Un paso queda hecho al pulsar su botón principal (verlo desde el lateral no lo marca). El avance y el
 * último paso visto se guardan al instante (sistema.guardarEstado → ~/.config/borealis/conoce.json).
 * Contenido: el mismo molde de la Bienvenida (Pagina) y varias de sus piezas (recorrido, privacidad,
 * Apoya): por eso esta ventana se llama "bv" y ofrece lo mismo que la Bienvenida (tam, ms, blanco…).
 * La mezcla (Tu color) se ve al instante en el lateral, los checks, la barra de avance y los botones.
 * Entrega C: el icono anclado en la Barra con el aro de avance, el aviso de Aura al cerrar a mitad, el
 * recordatorio diario y desanclarse al terminar.
 */
import QtQuick
import QtQuick.Window
import Borealis.Texto
import org.kde.kirigami as Kirigami
import "../bienvenida"
import "../comun"
import "../bienvenida/datos.js" as Datos
import "../bienvenida/trazos.js" as Trazos

Window {
    id: bv
    title: "Conoce Borealis"
    color: "transparent"
    width: 1010
    height: 604
    minimumWidth: 1010
    minimumHeight: 604
    visible: true

    // ── Lo que esperan las piezas de la Bienvenida ──
    readonly property bool appConoce: true
    property bool teclado: false
    readonly property bool reducir: false
    readonly property int pesoContenido: Grosor.contenido
    readonly property int pesoBoton: Grosor.boton
    readonly property var textos: Datos.textos.es
    readonly property int totalPasos: 0
    function tam(n) { return Math.round(n) }
    function ms(n) { return reducir ? 0 : n }
    function blanco(a) { return Qt.rgba(1, 1, 1, a) }
    // La mezcla elegida pinta el degradado (Degradado, Aro, Interruptor de la Bienvenida)
    readonly property color mezclaUno: Tema.uno
    readonly property color mezclaMedio: Tema.medio
    readonly property color mezclaDos: Tema.dos
    readonly property color mezclaBase: Tema.base

    // ── Los pasos (§ 6) ──
    readonly property var pasos: [
        { id: "fondo", grupo: "personaliza", nombre: "Tu fondo", archivo: "TuFondo.qml" },
        { id: "color", grupo: "personaliza", nombre: "Tu color", archivo: "TuColor.qml" },
        { id: "barra", grupo: "personaliza", nombre: "Tu Barra", archivo: "TuBarra.qml" },
        { id: "escritorio", grupo: "personaliza", nombre: "Tu escritorio", archivo: "TuEscritorio.qml" },
        { id: "c1", grupo: "conoce", nombre: "Aura", archivo: "../bienvenida/Conoce.qml" },
        { id: "c2", grupo: "conoce", nombre: "Tus apps a la mano", archivo: "../bienvenida/Conoce.qml" },
        { id: "c3", grupo: "conoce", nombre: "Escribe y encuentra", archivo: "../bienvenida/Conoce.qml" },
        { id: "c4", grupo: "conoce", nombre: "Siempre puedes volver", archivo: "../bienvenida/Conoce.qml" },
        { id: "privacidad", grupo: "conoce", nombre: "Tu privacidad", archivo: "../bienvenida/Paso6.qml" },
        { id: "apoya", grupo: "apoya", nombre: "Apoya a Borealis", archivo: "../bienvenida/Apoya.qml" }
    ]
    function indice(id) { return pasos.findIndex(p => p.id === id) }
    function archivo(id) { return id === "fin" ? "Fin.qml" : pasos[indice(id)].archivo }

    // ── El avance (guardado al instante) ──
    property var hechos: []
    property bool terminado: false
    property var estadoGuardado: ({})
    readonly property int cuantosHechos: hechos.filter(h => indice(h) >= 0).length
    function hecho(id) { return hechos.indexOf(id) >= 0 }
    function guardar() {
        // Los pasos hechos van como texto ("fondo,color,…"): un arreglo dentro del objeto llegaba vacío a C++
        // (el recordatorio y "No recordar más" los lleva el programa: aquí no se tocan)
        sistema.guardarEstado({ hechos: hechos.join(","), ultimo: actual, terminado: terminado })
    }
    // El aro de avance del icono en la Barra (-1 al terminar: sin aro)
    function publicarAvance() {
        if (typeof sistema.avance === "function")
            sistema.avance(terminado ? -1 : cuantosHechos)
    }
    onCuantosHechosChanged: publicarAvance()
    onTerminadoChanged: publicarAvance()

    // Al cerrar (✕, la pastilla o "Empezar a usar Borealis"), sin preguntar nada (ficha § 8 y § 9):
    // - Terminada: se quita de la Barra y Aura dice "¡Ya conoces Borealis!…" (una sola vez).
    // - A mitad: Aura avisa que el avance quedó guardado; el icono sigue en la Barra con su aro.
    property bool despedida: false
    onClosing: {
        if (sistema.capturas !== "" || typeof sistema.avisar !== "function")
            return
        guardar()
        if (terminado) {
            if (!despedida) {
                sistema.barra("quitar")
                sistema.avisar("¡Ya conoces Borealis! La app queda en Todas las apps.")
                sistema.guardarEstado({ despedida: true })
            }
        } else {
            sistema.avisar("Guardamos tu avance · te faltan " + (10 - cuantosHechos) + ". Sigue cuando quieras desde la Barra.")
        }
    }

    // ── Lo que la persona elige en Personaliza (se aplica al instante en el escritorio) ──
    property string nombre: sistema.nombre
    property int fondo: 0                        // índice en Datos.fondos
    property bool fondoPropio: false             // tiene un fondo que no está en la lista (una imagen suya…)
    property string tamano: "normal"
    property bool estePC: false
    property bool miCarpeta: false
    function elegirFondo(i) {
        fondo = i
        fondoPropio = false
        ponerFondo.restart()                     // al pasar rápido por el carrusel, solo el último
    }
    Timer {
        id: ponerFondo
        interval: 220
        onTriggered: sistema.ejecutar("borealis-fondo", [Datos.fondos[bv.fondo].carpeta])
    }
    function elegirTamano(t) {
        if (t === tamano)
            return
        tamano = t
        sistema.ejecutar("borealis-barra", [t])
    }
    function elegirMezcla(m) {
        if (m !== Tema.mezcla)
            Tema.mezcla = m
    }
    function ponerIcono(cual, si) {
        if (cual === "pc") {
            estePC = si
            sistema.ejecutar("borealis-escritorio", ["este-pc", si ? "si" : "no"])
        } else {
            miCarpeta = si
            sistema.ejecutar("borealis-escritorio", ["mi-carpeta", si ? "si" : "no"])
        }
    }

    Component.onCompleted: {
        const e = sistema.estado()
        estadoGuardado = e
        if (!sistema.desdeCero) {
            // Los pasos hechos vienen como texto "fondo,color,…" (o como lista, si los guardó otra versión)
            const h = e.hechos
            if (typeof h === "string")
                hechos = h.split(",").filter(x => x !== "")
            else
                hechos = h && h.length !== undefined ? Array.prototype.slice.call(h).map(String) : []
            terminado = !!e.terminado
            despedida = !!e.despedida
        } else {
            // Repetir la bienvenida: de nuevo con su aro y, al terminar, otra despedida
            sistema.guardarEstado({ despedida: false })
        }
        // Lo que tiene ahora: su fondo, su Barra y sus iconos del escritorio
        const f = sistema.leer("borealisrc", "Apariencia", "Fondo", Datos.predeterminado)
        const i = Datos.fondos.findIndex(x => x.carpeta === f)
        fondo = Math.max(0, i)
        fondoPropio = i < 0
        const t = sistema.leer("borealisrc", "Escritorio", "Tamano", "")
        tamano = t ? (t.toLowerCase() === "compacto" ? "compacto" : "normal") : (Screen.width < 1440 ? "compacto" : "normal")
        const d = sistema.escritorio()
        estePC = !!d.estePC
        miCarpeta = !!d.miCarpeta
        // Abre en el último paso visto (o desde el primero)
        const ultimo = sistema.desdeCero ? "fondo" : (e.ultimo || "fondo")
        actual = mostrado = (ultimo === "fin" || indice(ultimo) >= 0) ? ultimo : "fondo"
        guardar()
        publicarAvance()
        pagina.source = archivo(mostrado)
        Qt.callLater(enfocarPagina)
    }
    Connections {
        target: sistema
        // Abrirla con la ventana ya abierta: se va al frente
        function onPedido() {
            if (bv.visibility === Window.Minimized)
                bv.showNormal()
            bv.raise()
            bv.requestActivate()
        }
    }

    // ── Moverse entre pasos ──
    property string actual: "fondo"
    property string mostrado: "fondo"
    function ir(id) {
        if (id === actual && !cambio.running)
            return
        actual = id
        guardar()
        cambio.restart()
    }
    // El botón principal de un paso: queda hecho y pasa al siguiente (Apoya → Todo listo)
    function siguiente() {
        if (actual === "fin")
            return empezar()
        if (!hecho(actual))
            hechos = hechos.concat([actual])
        const i = indice(actual)
        if (i < pasos.length - 1) {
            ir(pasos[i + 1].id)
        } else {
            terminado = true
            ir("fin")
        }
    }
    function atras() {
        const i = indice(actual)
        if (i > 0)
            ir(pasos[i - 1].id)
    }
    // "Empezar a usar Borealis": cierra (desanclar y el aviso de Aura llegan con la entrega C)
    function empezar() {
        terminado = true
        guardar()
        bv.close()
    }

    // Cambio de paso: sale bajando 12 px (200 ms) y entra subiendo 12 px (380 ms), como la Bienvenida
    SequentialAnimation {
        id: cambio
        ParallelAnimation {
            NumberAnimation { target: capa; property: "opacity"; to: 0; duration: bv.ms(200); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.4, 0, 0.2, 1, 1, 1] }
            NumberAnimation { target: capa; property: "corrida"; to: 12; duration: bv.ms(200); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.4, 0, 0.2, 1, 1, 1] }
        }
        ScriptAction {
            script: {
                bv.mostrado = bv.actual
                pagina.source = ""
                pagina.source = bv.archivo(bv.mostrado)
                capa.corrida = 12
                bv.enfocarPagina()
            }
        }
        ParallelAnimation {
            NumberAnimation { target: capa; property: "opacity"; to: 1; duration: bv.ms(380); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
            NumberAnimation { target: capa; property: "corrida"; to: 0; duration: bv.ms(380); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
        }
    }
    function enfocarPagina() {
        const p = pagina.item
        if (p && p.primerFoco)
            p.primerFoco.forceActiveFocus()
        else
            raiz.forceActiveFocus()
    }

    FocusScope {
        id: raiz
        anchors.fill: parent
        focus: true

        Keys.onPressed: (e) => {
            if (e.key === Qt.Key_Tab || e.key === Qt.Key_Backtab || e.key === Qt.Key_Up || e.key === Qt.Key_Down) {
                bv.teclado = true
                return
            }
            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                bv.teclado = true
                e.accepted = true
                if (!cambio.running && pagina.item && typeof pagina.item.alPrincipal === "function")
                    pagina.item.alPrincipal()
            } else if (e.key === Qt.Key_Escape) {
                bv.teclado = true
                e.accepted = true
                // "Esc" no hace nada en Tu fondo ni en Todo listo (§ 11)
                if (bv.actual !== "fondo" && bv.actual !== "fin")
                    bv.atras()
            }
        }

        // El cristal de la Bienvenida ; sin desenfoque, 100 % como Ajustes y Archivos: nunca se lee lo de atrás
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, !sistema.hayDesenfoque ? 1 : bv.visibility === Window.Maximized ? 0.9 : 0.78)
        }

        // Arrastrar el espacio libre de arriba mueve la ventana; la pastilla de ventana a la derecha
        Cabecera {
            id: cabecera
            ventana: bv
            acento: Tema.base
            z: 1
        }

        // ── Lateral (§ 6) ──
        Rectangle {
            id: lateral
            z: 2
            x: 12
            y: 12
            width: 236
            height: parent.height - 24
            radius: 18
            color: Qt.rgba(1, 1, 1, 0.04)
            Accessible.role: Accessible.List
            Accessible.name: "Pasos de Conoce Borealis. " + bv.cuantosHechos + " de 10 hechos."

            Flickable {
                anchors.fill: parent
                anchors.topMargin: 14
                anchors.bottomMargin: 14
                contentHeight: columnaLateral.height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                Column {
                    id: columnaLateral
                    x: 10
                    width: parent.width - 20
                    // Cabecera: el icono de la app (22) y "Conoce Borealis" (13/600)
                    Row {
                        x: 6
                        spacing: 9
                        bottomPadding: 12
                        Kirigami.Icon {
                            width: 22
                            height: 22
                            source: "borealis-conoce"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: "Conoce Borealis"
                            font.family: "Montserrat"
                            font.pixelSize: 13
                            font.weight: 600
                            color: "white"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    // Avance: "<n> de 10" (12,5 → 13/600) y la barra de 6 con el degradado
                    Text {
                        x: 6
                        text: bv.cuantosHechos + " de 10"
                        font.family: "Montserrat"
                        font.pixelSize: 13
                        font.weight: 600
                        color: Qt.rgba(1, 1, 1, 0.75)
                    }
                    Item { width: 1; height: 6 }
                    Rectangle {
                        x: 6
                        width: parent.width - 12
                        height: 6
                        radius: 3
                        color: Qt.rgba(1, 1, 1, 0.12)
                        clip: true
                        Rectangle {
                            height: 6
                            radius: 3
                            width: parent.width * bv.cuantosHechos / 10
                            gradient: Degradado {}
                            Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
                        }
                    }
                    Item { width: 1; height: 4 }

                    GrupoLateral { titulo: "PERSONALIZA"; tinta: "#FE9565"; grupo: "personaliza" }
                    GrupoLateral { titulo: "CONOCE"; tinta: "#B79CFE"; grupo: "conoce" }
                    Rectangle { x: 6; width: parent.width - 12; height: 1; color: Qt.rgba(1, 1, 1, 0.12) }
                    Item { width: 1; height: 10 }
                    GrupoLateral { titulo: ""; grupo: "apoya" }
                }
            }
        }

        // ── Contenido: a la derecha del lateral (relleno 24 34 22, desde 268) ──
        Item {
            id: contenido
            x: 268
            y: 24
            width: parent.width - 268 - 34
            height: parent.height - 24 - 22

            Item {
                id: capa
                property real corrida: 0
                y: corrida
                width: parent.width
                height: pie.y - 10
                Loader {
                    id: pagina
                    anchors.fill: parent
                }
            }

            // Pie: "Atrás" · "Enter" · acción · botón principal
            Item {
                id: pie
                y: parent.height - 30 - 52
                width: parent.width
                height: 52
                opacity: capa.opacity
                visible: !!pagina.item
                Boton {
                    visible: !!pagina.item && bv.actual !== "fondo" && bv.actual !== "fin" && pagina.item.secundario !== ""
                    texto: pagina.item ? pagina.item.secundario : ""
                    onActivar: bv.atras()
                }
                Rectangle {
                    anchors.centerIn: parent
                    visible: bv.teclado
                    height: 34
                    radius: 17
                    width: filaEnter.implicitWidth + 28
                    color: Qt.rgba(1, 1, 1, 0.08)
                    Row {
                        id: filaEnter
                        anchors.centerIn: parent
                        spacing: 6
                        Text { text: "\"Enter\""; color: "white"; font.family: "Montserrat"; font.pixelSize: 13; font.weight: 700 }
                        Text { text: "· " + (pagina.item ? pagina.item.principal : ""); color: bv.blanco(0.74); font.family: "Montserrat"; font.pixelSize: 13; font.weight: bv.pesoContenido }
                    }
                }
                Boton {
                    anchors.right: parent.right
                    principal: true
                    texto: pagina.item ? pagina.item.principal : ""
                    onActivar: pagina.item.alPrincipal()
                }
            }
            // Bajo el pie (13/400, blanco 55 %) o un enlace
            Item {
                y: parent.height - 24
                width: parent.width
                height: 24
                opacity: capa.opacity
                Text {
                    anchors.centerIn: parent
                    visible: !!pagina.item && pagina.item.debajoTexto !== ""
                    text: pagina.item ? pagina.item.debajoTexto : ""
                    font.family: "Montserrat"
                    font.pixelSize: 13
                    font.weight: bv.pesoContenido
                    color: bv.blanco(0.55)
                }
                Loader {
                    anchors.centerIn: parent
                    sourceComponent: pagina.item ? pagina.item.debajo : null
                }
            }
        }

        // Solo para revisar en GitHub (BOREALIS_CAPTURAS): recorre los pasos con "Siguiente" (los checks se
        // van llenando), saca una foto de cada uno (y de Tu color con Venus) y se cierra
        Timer {
            id: capturador
            property int i: 0
            property bool conVenus: false
            interval: 2600
            running: sistema.capturas !== ""
            repeat: true
            onTriggered: {
                // La foto primero; recién cuando está guardada se avanza (si no, salía a mitad del cambio)
                stop()
                const id = conVenus ? "color-venus" : bv.actual
                const nombre = sistema.capturas + "/" + (i < 10 ? "0" : "") + i + "-" + id + ".png"
                bv.contentItem.grabToImage(r => {
                    r.saveToFile(nombre)
                    capturador.i++
                    if (bv.actual === "fin") {
                        salirCapturas.start()
                        return
                    }
                    if (bv.actual === "color" && !capturador.conVenus) {
                        capturador.conVenus = true
                        bv.elegirMezcla("Venus")
                    } else {
                        if (capturador.conVenus) {
                            capturador.conVenus = false
                            bv.elegirMezcla("Borealis")
                        }
                        bv.siguiente()
                    }
                    capturador.start()
                })
            }
        }
        Timer { id: salirCapturas; interval: 800; onTriggered: Qt.quit() }

        // Al usar el ratón se quitan los aros de teclado
        HoverHandler {
            onPointChanged: if (bv.teclado && point.velocity.x !== 0) bv.teclado = false
        }
        PointHandler {
            acceptedButtons: Qt.AllButtons
            onActiveChanged: if (active) bv.teclado = false
        }
    }

    // Un grupo del lateral: título (12/700) y sus filas (30 de alto, 8 de separación, radio 15, 14/500),
    // check de 20 (vacío: borde blanco 30 %; hecho: degradado con check oscuro). Fila actual: el color
    // base de la mezcla al 18 % y el texto en ese color (600).
    component GrupoLateral: Column {
        id: grupoLateral
        property string titulo: ""
        property color tinta: "white"
        property string grupo: ""
        width: parent.width
        Text {
            visible: grupoLateral.titulo !== ""
            x: 6
            topPadding: 14
            bottomPadding: 6
            text: grupoLateral.titulo
            font.family: "Montserrat"
            font.pixelSize: 12
            font.weight: 700
            font.letterSpacing: 0.7
            color: Tema.deSeccion(grupoLateral.tinta, Tema.mezcla)
        }
        Repeater {
            model: bv.pasos.filter(p => p.grupo === grupoLateral.grupo)
            Item {
                id: filaLateral
                required property var modelData
                readonly property bool esActual: bv.actual === modelData.id
                readonly property bool esHecho: bv.hecho(modelData.id) || (bv.actual === "fin" && bv.terminado)
                width: grupoLateral.width
                height: 38
                activeFocusOnTab: true
                Accessible.role: Accessible.ListItem
                Accessible.name: modelData.nombre + ", " + (esHecho ? "hecho" : "pendiente")
                Accessible.onPressAction: bv.ir(modelData.id)
                Keys.onReturnPressed: bv.ir(modelData.id)
                Keys.onEnterPressed: bv.ir(modelData.id)
                Keys.onSpacePressed: bv.ir(modelData.id)
                Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus()
                Keys.onDownPressed: nextItemInFocusChain(true).forceActiveFocus()
                Rectangle {
                    id: fondoFila
                    width: parent.width
                    height: 30
                    radius: 15
                    color: filaLateral.esActual ? Qt.rgba(bv.mezclaBase.r, bv.mezclaBase.g, bv.mezclaBase.b, 0.18)
                                                : (zonaFila.containsMouse ? Qt.rgba(1, 1, 1, 0.06) : "transparent")
                    Row {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 9
                        Rectangle {
                            width: 20
                            height: 20
                            radius: 10
                            color: "transparent"
                            border.width: filaLateral.esHecho ? 0 : 1.5
                            border.color: Qt.rgba(1, 1, 1, 0.3)
                            gradient: filaLateral.esHecho ? degradadoCheck : null
                            Degradado { id: degradadoCheck }
                            Linea {
                                anchors.centerIn: parent
                                visible: filaLateral.esHecho
                                trazo: Trazos.check
                                color: "#171519"
                                lado: 12
                                grosor: 3
                            }
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: filaLateral.modelData.nombre
                            font.family: "Montserrat"
                            font.pixelSize: 14
                            font.weight: filaLateral.esActual ? 600 : 500
                            color: filaLateral.esActual ? bv.mezclaBase : "white"
                        }
                    }
                    Aro { visible: filaLateral.activeFocus && bv.teclado; radio: 15 }
                    MouseArea {
                        id: zonaFila
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: bv.ir(filaLateral.modelData.id)
                    }
                }
            }
        }
    }
}
