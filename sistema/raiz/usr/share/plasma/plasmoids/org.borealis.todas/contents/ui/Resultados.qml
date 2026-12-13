/*
 * Borealis OS · Resultados de la búsqueda (ficha os-todas-las-apps v2 § 6; prototipo manda).
 * En este orden, solo las secciones con algo: APPS (Lily, fichas, máx. 8, con las ocultas
 * marcadas "oculta") · ARCHIVOS (Melon, píldoras, máx. 5 + "Ver todos en Archivos ›") ·
 * RESPUESTA RÁPIDA (cuentas y conversiones hechas en el PC; clic copia).
 * AJUSTES llega con los Ajustes de Borealis. Todo se busca en el PC: nada sale a internet.
 */
import QtQuick

import Borealis.Texto
Flickable {
    id: res
    property var vista
    property var centro
    property string q: ""
    property int foco: 0                     // índice del resultado con el foco (el primero al escribir)
    property int columnas: 8
    property int ficha: 64
    property bool circular: false
    property bool soloApps: false            // modo fijar: solo apps, sin las ocultas, todas las que coincidan

    contentHeight: columna.height + 24
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    opacity: q ? 1 : 0
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: 150 } }

    onQChanged: foco = 0

    function sinTildes(t) { return t.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase() }
    readonly property var apps: {
        if (!q)
            return []
        const n = sinTildes(q)
        if (soloApps)
            return centro.apps.filter(a => !centro.ocultas.includes(a.id) && sinTildes(a.nombre).includes(n))
        return centro.apps.filter(a => sinTildes(a.nombre).includes(n)).slice(0, 8)
    }
    readonly property var archivos: !soloApps && centro.consulta === q ? centro.archivos.slice(0, 5) : []

    // --- Respuesta rápida: cuentas y conversiones, calculadas aquí -------------------------------
    function numero(v) {
        const r = Math.round(v * 10000) / 10000
        return String(r).replace(".", ",")
    }
    function rapida(texto) {
        const t = texto.trim().replace(/,/g, ".").replace(/[×x]/g, "*").replace(/÷/g, "/")
        const conv = [
            [/^(\d+(?:\.\d+)?)\s*km$/i, v => v + " km = " + numero(v * 0.621371) + " mi"],
            [/^(\d+(?:\.\d+)?)\s*mi$/i, v => v + " mi = " + numero(v * 1.609344) + " km"],
            [/^(\d+(?:\.\d+)?)\s*kg$/i, v => v + " kg = " + numero(v * 2.204623) + " lb"],
            [/^(\d+(?:\.\d+)?)\s*lb$/i, v => v + " lb = " + numero(v * 0.453592) + " kg"],
            [/^(\d+(?:\.\d+)?)\s*cm$/i, v => v + " cm = " + numero(v / 2.54) + " in"],
            [/^(\d+(?:\.\d+)?)\s*(?:in|pulgadas?)$/i, v => v + " in = " + numero(v * 2.54) + " cm"],
            [/^(-?\d+(?:\.\d+)?)\s*°?\s*c$/i, v => v + " °C = " + numero(v * 9 / 5 + 32) + " °F"],
            [/^(-?\d+(?:\.\d+)?)\s*°?\s*f$/i, v => v + " °F = " + numero((v - 32) * 5 / 9) + " °C"]
        ]
        for (const [re, f] of conv) {
            const m = t.match(re)
            if (m)
                return f(parseFloat(m[1])).replace(/\./g, ",")
        }
        // Cuentas: solo números, operaciones y paréntesis
        if (/^[\d\s+\-*/().%^]+$/.test(t) && /[+\-*/%^]/.test(t) && /\d/.test(t)) {
            try {
                const v = Function("return (" + t.replace(/\^/g, "**") + ")")()
                if (typeof v === "number" && isFinite(v))
                    return texto.trim() + " = " + numero(v)
            } catch (e) {}
        }
        return ""
    }
    readonly property string respuesta: q && !soloApps ? rapida(q) : ""

    // Todos los resultados en orden, para el teclado ("Enter" abre el que tiene el foco)
    readonly property var lista: {
        const l = []
        apps.forEach(a => l.push({ tipo: "app", app: a }))
        archivos.forEach(r => l.push({ tipo: "archivo", ruta: r }))
        if (archivos.length)
            l.push({ tipo: "ver" })
        if (respuesta)
            l.push({ tipo: "rapida" })
        if (!l.length && q && centro.consulta === q && !soloApps)
            l.push({ tipo: "web" })
        return l
    }
    readonly property bool vacio: !!q && (soloApps || centro.consulta === q) && apps.length === 0 && archivos.length === 0 && !respuesta

    function indice(tipo, i) {
        let n = 0
        for (let k = 0; k < lista.length; k++) {
            if (lista[k].tipo === tipo) {
                if (n === i)
                    return k
                n++
            }
        }
        return -1
    }
    function mover(tecla) {
        if (!lista.length)
            return
        const enFichas = lista[foco] && lista[foco].tipo === "app"
        if (tecla === Qt.Key_Down || (tecla === Qt.Key_Right && enFichas))
            foco = Math.min(lista.length - 1, foco + 1)
        else if (tecla === Qt.Key_Up || (tecla === Qt.Key_Left && enFichas))
            foco = Math.max(0, foco - 1)
    }
    function activar(i) {
        const r = lista[i === undefined ? foco : i]
        if (!r)
            return
        if (r.tipo === "app" && soloApps)
            centro.alternarFijada(r.app)
        else if (r.tipo === "app")
            centro.abrirApp(r.app)
        else if (r.tipo === "archivo")
            centro.abrirArchivo(r.ruta)
        else if (r.tipo === "ver")
            centro.verTodos(q)
        else if (r.tipo === "rapida")
            copiar(respuesta.split(" = ").pop())
        else if (r.tipo === "web")
            centro.buscarEnNavegador(q)
    }

    // Copiar al portapapeles (sin salir del PC)
    TextEdit { id: portapapeles; visible: false }
    function copiar(texto) {
        portapapeles.text = texto
        portapapeles.selectAll()
        portapapeles.copy()
        centro.decir("Copiado: " + texto)
        copiado.visible = true
        finCopiado.restart()
    }
    Timer { id: finCopiado; interval: 1500; onTriggered: copiado.visible = false }

    function carpetaDe(ruta) {
        const casa = centro.casa
        let d = ruta.substring(0, ruta.lastIndexOf("/"))
        if (casa && d.startsWith(casa))
            d = d.substring(casa.length)
        d = d.replace(/^\//, "")
        return d ? d.split("/").join(" › ") : "Tu carpeta"
    }
    function nombreDe(ruta) { return ruta.substring(ruta.lastIndexOf("/") + 1) }
    // Iconos de tipo de archivo (los del prototipo)
    function dibujoDe(ruta) {
        const e = ruta.toLowerCase().split(".").pop()
        if (["png", "jpg", "jpeg", "gif", "webp", "svg", "heic", "bmp"].includes(e))
            return "M6 4h12a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zM4 16l4.5-4.5 4 4 2.5-2.5 5 5M15.5 6.6l0.64 1.36 1.36 0.64-1.36 0.64-0.64 1.36-0.64-1.36-1.36-0.64 1.36-0.64z"
        if (["iso", "img"].includes(e))
            return "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 13.7a1.7 1.7 0 1 0 0-3.4 1.7 1.7 0 0 0 0 3.4zM7.3 12A4.7 4.7 0 0 1 12 7.3"
        return "M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8zM14 3v5h5M9 13h6M9 16.5h4"
    }

    Column {
        id: columna
        x: 8
        y: 8
        width: res.width - 16
        spacing: 18

        // APPS
        Column {
            visible: res.apps.length > 0
            width: parent.width
            spacing: 6
            Etiqueta { texto: "Apps"; tinta: Tema.deSeccion("#b79cfe", Tema.mezcla) }
            Flow {
                width: parent.width
                Repeater {
                    model: res.apps
                    Celda {
                        id: celdaResultado
                        width: (columna.width) / res.columnas
                        height: res.ficha + 38
                        app: modelData
                        ficha: res.ficha
                        circular: res.circular
                        conCheck: res.soloApps && res.centro.fijadas.length >= 0 && res.centro.estaFijada(modelData)
                        arrastrable: !res.soloApps
                        atenuada: conCheck
                        oculta: !res.soloApps && res.centro.ocultas.includes(modelData.id)
                        resaltada: res.foco === res.indice("app", index)
                        Accessible.name: modelData.nombre + (oculta ? ", oculta" : "")
                        onAbrir: res.soloApps ? res.centro.alternarFijada(modelData) : res.centro.abrirApp(modelData)
                        onPedirMenu: res.vista.abrirMenu(modelData, celdaResultado)
                    }
                }
            }
        }

        // ARCHIVOS
        Column {
            visible: res.archivos.length > 0
            width: parent.width
            spacing: 4
            Etiqueta { texto: "Archivos"; tinta: Tema.deSeccion("#fe9565", Tema.mezcla) }
            Repeater {
                model: res.archivos
                Fila {
                    id: filaArchivo
                    caminos: [{ d: res.dibujoDe(modelData) }]
                    tinta: "#fe9565"
                    principal: res.nombreDe(modelData)
                    secundario: res.carpetaDe(modelData)
                    resaltada: res.foco === res.indice("archivo", index)
                    onClic: res.centro.abrirArchivo(modelData)
                    onPedirMenu: res.vista.menuArchivo(modelData, filaArchivo)
                }
            }
            Fila {
                height: 40
                secundario: "Ver todos en Archivos ›"
                resaltada: res.foco === res.indice("ver", 0)
                onClic: res.centro.verTodos(res.q)
            }
        }

        // RESPUESTA RÁPIDA
        Column {
            visible: !!res.respuesta
            width: parent.width
            spacing: 4
            Etiqueta { texto: "Respuesta rápida"; tinta: "white" }
            Fila {
                caminos: [{ d: "M10 9h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-8a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2zM5 15H4.8A1.8 1.8 0 0 1 3 13.2V5a2 2 0 0 1 2-2h8.2A1.8 1.8 0 0 1 15 4.8V5" }]
                principal: res.respuesta
                tamanoPrincipal: 20
                secundario: copiado.visible ? "Copiado" : "Clic para copiar"
                resaltada: res.foco === res.indice("rapida", 0)
                onClic: res.copiar(res.respuesta.split(" = ").pop())
                Item { id: copiado; visible: false }
            }
        }

        // Sin resultados
        Column {
            visible: res.vacio
            width: parent.width
            spacing: 16
            topPadding: 82
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: res.soloApps ? "No hay apps con «" + res.q + "»." : "No encontramos «" + res.q + "». Prueba con otra palabra."
                font.family: "Montserrat"
                font.pixelSize: 16
                font.weight: Grosor.contenido
                color: Qt.rgba(1, 1, 1, 0.74)
            }
            Item {
                id: web
                visible: !res.soloApps
                anchors.horizontalCenter: parent.horizontalCenter
                width: textoWeb.implicitWidth + 36
                height: 40
                Accessible.role: Accessible.Button
                Accessible.name: "Buscar en el navegador"
                readonly property bool encendido: areaWeb.containsMouse || res.foco === res.indice("web", 0)
                Rectangle { anchors.fill: parent; radius: 20; color: web.encendido ? "#26212b" : Qt.rgba(1, 1, 1, 0.1) }
                Text {
                    id: textoWeb
                    anchors.centerIn: parent
                    text: "Buscar en el navegador"
                    font.family: "Montserrat"
                    font.pixelSize: 14
                    font.weight: Grosor.contenido
                    color: "white"
                }
                Aro { visible: web.encendido; radio: 20 }
                MouseArea { id: areaWeb; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: res.centro.buscarEnNavegador(res.q) }
            }
        }
    }
}
