// 2 · ¿Dónde estás? (§ 3 › 2). Izquierda: la tarjeta del lugar (cielo según la hora local, hora en
// Gloock 46, ciudad y país). Derecha: CIUDAD (búsqueda local, sin internet) · IDIOMA · TECLADO (con
// buscador). Elegir la ciudad propone idioma, teclado y hora; cambiar el idioma cambia la Bienvenida
// al instante. En el ensayo nada de esto toca el sistema.
import QtQuick
import QtQuick.Effects
import "datos.js" as Datos
import "trazos.js" as Trazos

Pagina {
    id: paso
    paso: 2
    titulo: bv.textos.t
    subtitulo: bv.textos.s
    primerFoco: null

    readonly property var lugar: Datos.ciudades[bv.ciudad]
    property var hora: sistema.horaEn(lugar[2])
    property string abierta: ""          // ciudad · idioma · teclado
    Timer {
        interval: 20000
        running: true
        repeat: true
        onTriggered: paso.hora = sistema.horaEn(paso.lugar[2])
    }
    onLugarChanged: hora = sistema.horaEn(lugar[2])

    function textoHora() {
        const h = hora.hora, m = String(hora.minuto).padStart(2, "0")
        if (bv.idioma === "es")
            return (h % 12 || 12) + ":" + m + " " + (h < 12 ? "a. m." : "p. m.")
        if (bv.idioma === "en")
            return (h % 12 || 12) + ":" + m + " " + (h < 12 ? "AM" : "PM")
        return String(h).padStart(2, "0") + ":" + m
    }
    readonly property string cielo: {
        const h = hora.hora
        if (h >= 6 && h < 17) return "dia"
        if ((h >= 17 && h < 19) || h === 5) return "tarde"
        return "noche"
    }
    function elegirCiudad(i) {
        const c = Datos.ciudades[i]
        bv.ciudad = i
        bv.idioma = c[3]
        bv.distribucion = c[4]
        campoCiudad.texto = c[0]
        cerrar()
    }
    function cerrar() {
        abierta = ""
        listaCiudad.visible = false
        listaIdioma.visible = false
        listaTeclado.visible = false
    }
    function sugerencias() {
        const v = campoCiudad.texto.trim().toLowerCase()
        const r = []
        for (let i = 0; i < Datos.ciudades.length; i++) {
            const c = Datos.ciudades[i]
            if (!v || c[0].toLowerCase().indexOf(v) >= 0 || c[1].toLowerCase().indexOf(v) >= 0)
                r.push({ valor: i, texto: c[0], chico: c[1] })
        }
        return r
    }
    // Pone la lista bajo su campo o botón
    function colocar(l, ancla) {
        const p = ancla.mapToItem(paso.zona, 0, ancla.height + 8)
        l.x = p.x
        l.y = p.y
    }
    function abrirCiudad() {
        if (abierta !== "ciudad") {
            cerrar()
            abierta = "ciudad"
        }
        colocar(listaCiudad, campoCiudad)
        listaCiudad.opciones = sugerencias()
        listaCiudad.abrir()
        listaCiudad.resaltado = listaCiudad.opciones.length && campoCiudad.texto.trim() !== "" ? 0 : -1
    }

    // Un clic fuera de una lista abierta la cierra
    MouseArea {
        anchors.fill: parent
        enabled: paso.abierta !== ""
        z: 20
        onPressed: paso.cerrar()
    }

    Column {
        anchors.centerIn: parent
        spacing: 16
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 34

            // ── La tarjeta del lugar (380 × 214, radio 24) ──
            Item {
                id: tarjeta
                width: 380
                height: 214
                anchors.verticalCenter: parent.verticalCenter
                Rectangle {
                    anchors.fill: parent
                    radius: 24
                    color: "black"
                    layer.enabled: true
                    layer.effect: MultiEffect { shadowEnabled: true; shadowColor: Qt.rgba(0, 0, 0, 0.4); shadowBlur: 1; blurMax: 34; shadowVerticalOffset: 14 }
                }
                Item {
                    id: cieloCaja
                    anchors.fill: parent
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        maskEnabled: true
                        maskSource: moldeTarjeta
                    }
                    Rectangle {
                        anchors.fill: parent
                        gradient: Gradient {
                            orientation: paso.cielo === "dia" ? Gradient.Horizontal : Gradient.Vertical
                            GradientStop { position: 0; color: paso.cielo === "dia" ? "#6f5bb5" : paso.cielo === "tarde" ? "#3b2f6b" : "#15121f" }
                            GradientStop { position: paso.cielo === "dia" ? 0.6 : 0.68; color: paso.cielo === "dia" ? "#c9807f" : paso.cielo === "tarde" ? "#a5565e" : "#2c2552" }
                            GradientStop { position: 1; color: paso.cielo === "dia" ? "#f29a6c" : paso.cielo === "tarde" ? "#f29a6c" : "#4a3a6e" }
                        }
                    }
                    // Sol (día y atardecer) o luna y estrellas (noche)
                    Rectangle {
                        visible: paso.cielo !== "noche"
                        x: 380 - 30 - 58
                        y: paso.cielo === "tarde" ? 70 : 26
                        width: 58
                        height: 58
                        radius: 29
                        color: "#ffe9b0"
                        layer.enabled: true
                        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: Qt.rgba(1, 220 / 255, 150 / 255, 0.7); shadowBlur: 1; blurMax: 40 }
                    }
                    Rectangle {
                        visible: paso.cielo === "noche"
                        x: 380 - 34 - 46
                        y: 26
                        width: 46
                        height: 46
                        radius: 23
                        color: "#f3eeff"
                        layer.enabled: true
                        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: Qt.rgba(200 / 255, 190 / 255, 1, 0.5); shadowBlur: 1; blurMax: 30 }
                    }
                    Repeater {
                        model: paso.cielo === "noche" ? [[60, 30], [120, 60], [200, 24], [250, 80], [90, 110], [300, 40]] : []
                        Rectangle {
                            required property var modelData
                            x: modelData[0]
                            y: modelData[1]
                            width: 3
                            height: 3
                            radius: 1.5
                            color: "white"
                            opacity: 0.7
                        }
                    }
                    // Montañas al fondo (Night 28 %)
                    Canvas {
                        y: 214 - 70
                        width: 380
                        height: 70
                        opacity: 0.28
                        onPaint: {
                            const c = getContext("2d")
                            c.fillStyle = "#171519"
                            c.beginPath()
                            c.moveTo(0, 70)
                            const p = [[0, 44], [40, 22], [74, 40], [120, 6], [170, 36], [208, 20], [260, 46], [304, 16], [380, 50], [380, 70]]
                            p.forEach(q => c.lineTo(q[0], q[1]))
                            c.closePath()
                            c.fill()
                        }
                    }
                    Column {
                        x: 24
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 22
                        Text {
                            text: paso.textoHora()
                            font.family: "Gloock"
                            font.pixelSize: bv.tam(46)
                            color: "white"
                        }
                        Text {
                            topPadding: 8
                            text: paso.lugar[0]
                            font.family: "Montserrat"
                            font.pixelSize: bv.tam(18)
                            font.weight: 700
                            color: "white"
                        }
                        Text {
                            text: paso.lugar[1]
                            font.family: "Montserrat"
                            font.pixelSize: bv.tam(14)
                            font.weight: bv.pesoContenido
                            color: Qt.rgba(1, 1, 1, 0.85)
                        }
                    }
                }
                Rectangle {
                    id: moldeTarjeta
                    anchors.fill: parent
                    radius: 24
                    visible: false
                    layer.enabled: true
                }
            }

            // ── Ciudad · Idioma · Teclado ──
            Column {
                id: columna
                width: 380
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    leftPadding: 4
                    bottomPadding: 6
                    text: bv.textos.c.toUpperCase()
                    font.family: "Montserrat"
                    font.pixelSize: bv.tam(13)
                    font.weight: 700
                    font.letterSpacing: 0.8
                    color: "#E99794"
                }
                Campo {
                    id: campoCiudad
                    width: 380
                    texto: paso.lugar[0]
                    marcador: bv.textos.c
                    atrapaEnter: paso.abierta === "ciudad"
                    atrapaEsc: paso.abierta === "ciudad"
                    onEnfocado: {
                        entrada.selectAll()
                        paso.abrirCiudad()
                    }
                    onEscrito: paso.abrirCiudad()
                    onTeclaAbajo: if (paso.abierta === "ciudad") listaCiudad.abajo(); else paso.abrirCiudad()
                    onTeclaArriba: if (paso.abierta === "ciudad") listaCiudad.arriba()
                    onAceptado: if (!listaCiudad.elegirResaltado()) paso.cerrar()
                    onTeclaEsc: { paso.cerrar(); texto = paso.lugar[0] }
                }
                Etiqueta { texto: bv.textos.l }
                Desplegable {
                    id: botonIdioma
                    texto: Datos.idiomas.find(l => l[0] === bv.idioma)[1]
                    abierta: paso.abierta === "idioma"
                    onActivar: {
                        paso.cerrar()
                        paso.abierta = "idioma"
                        paso.colocar(listaIdioma, botonIdioma)
                        listaIdioma.abrir()
                    }
                }
                Etiqueta { texto: bv.textos.k }
                Desplegable {
                    id: botonTeclado
                    texto: bv.distribucion
                    abierta: paso.abierta === "teclado"
                    onActivar: {
                        paso.cerrar()
                        paso.abierta = "teclado"
                        paso.colocar(listaTeclado, botonTeclado)
                        listaTeclado.abrir()
                    }
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: bv.textos.n
            font.family: "Montserrat"
            font.pixelSize: bv.tam(13)
            font.weight: bv.pesoContenido
            color: bv.blanco(0.55)
        }
    }

    // Las listas, sobre todo lo demás (bajo su campo o botón)
    Lista {
        id: listaCiudad
        z: 30
        elegido: null
        vacio: bv.textos.nada
        onElegir: (v) => paso.elegirCiudad(v)
        onCerrar: paso.cerrar()
    }
    Lista {
        id: listaIdioma
        z: 30
        opciones: Datos.idiomas.map(l => ({ valor: l[0], texto: l[1] }))
        elegido: bv.idioma
        onElegir: (v) => { bv.idioma = v; paso.cerrar(); botonIdioma.forceActiveFocus() }
        onCerrar: { paso.cerrar(); botonIdioma.forceActiveFocus() }
    }
    Lista {
        id: listaTeclado
        z: 30
        opciones: Datos.teclados.map(k => ({ valor: k, texto: k }))
        elegido: bv.distribucion
        conBuscador: true
        vacio: "—"
        onElegir: (v) => { bv.distribucion = v; paso.cerrar(); botonTeclado.forceActiveFocus() }
        onCerrar: { paso.cerrar(); botonTeclado.forceActiveFocus() }
    }
    // Las listas sin buscador se manejan con las flechas desde su botón
    Keys.onPressed: (e) => {
        const l = paso.abierta === "idioma" ? listaIdioma : null
        if (!l)
            return
        if (e.key === Qt.Key_Down) { l.abajo(); e.accepted = true }
        else if (e.key === Qt.Key_Up) { l.arriba(); e.accepted = true }
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { l.elegirResaltado(); e.accepted = true }
        else if (e.key === Qt.Key_Escape) { paso.cerrar(); e.accepted = true }
    }

    component Etiqueta: Text {
        property string texto
        leftPadding: 4
        topPadding: 12
        bottomPadding: 6
        text: texto.toUpperCase()
        font.family: "Montserrat"
        font.pixelSize: bv.tam(13)
        font.weight: 700
        font.letterSpacing: 0.8
        color: bv.blanco(0.55)
    }
    component Desplegable: Rectangle {
        id: boton
        property string texto
        property bool abierta: false
        signal activar()
        width: 380
        height: 48
        radius: 24
        color: zonaD.containsMouse ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.12)
        activeFocusOnTab: true
        Accessible.role: Accessible.ComboBox
        Accessible.name: texto
        Keys.onSpacePressed: activar()
        Keys.onReturnPressed: (e) => { if (!abierta) activar(); else e.accepted = false }
        Keys.onDownPressed: (e) => { if (!abierta) activar(); else e.accepted = false }
        Text {
            x: 20
            anchors.verticalCenter: parent.verticalCenter
            text: boton.texto
            font.family: "Montserrat"
            font.pixelSize: bv.tam(16)
            font.weight: bv.pesoBoton
            color: "white"
        }
        Linea {
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            trazo: Trazos.abajo
            lado: 16
            grosor: 2.2
            color: Qt.rgba(1, 1, 1, 0.8)
            rotation: boton.abierta ? 180 : 0
        }
        Aro { visible: zonaD.containsMouse || (boton.activeFocus && bv.teclado) || boton.abierta; radio: 24 }
        MouseArea {
            id: zonaD
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: boton.abierta ? paso.cerrar() : boton.activar()
        }
    }
}
