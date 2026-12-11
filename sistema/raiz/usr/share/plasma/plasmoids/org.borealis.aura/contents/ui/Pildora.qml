/*
 * Borealis OS · La píldora de Aura (ficha os-aura v2 § 2 a § 7, § 11 y § 12).
 * La píldora nunca se transforma en otra cosa: cambia lo que dice ("la línea pasa").
 *   Escalón 1 · Un canal de la perilla: reposo · música · descarga · una app con avisos sin ver
 *   Escalón 2 · Línea: icono de la app · quién o qué (negrita) · mensaje con "…"
 * La rueda del ratón gira la perilla; los puntos de la derecha dicen en qué canal estás.
 * En el escritorio: tamaño fijo 470 × 52 (Compacto 400 × 40); lo que no cabe se corta con "…".
 * En la Barra: alto 46 (Compacto 38); el ancho cambia según lo que muestra (línea: máx. 420).
 */
import QtQuick
import Borealis.Texto
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

Item {
    id: pildora

    property var aura
    property bool enBarra: false
    // Aura mínima sobre pantalla completa: medidas de la Barra, alto 44, fondo 92 %
    property bool minima: false
    signal clic()

    readonly property bool vertical: aura.vertical
    readonly property bool compacto: aura.compacto
    readonly property int alto: minima ? 44 : enBarra ? (compacto ? 38 : 46) : (compacto ? 40 : 52)
    readonly property int relleno: enBarra ? 14 : (compacto ? 16 : 24)
    readonly property int tamanoHora: enBarra ? 17 : (compacto ? 16 : 22)
    readonly property int tamanoTexto: enBarra ? 14 : (compacto ? 13 : 16)
    readonly property int tamanoBoton: Math.min(32, alto - 14)
    // Qué dice ahora: saludo · línea de un aviso · el canal de la perilla
    readonly property string capa: aura.atiende && aura.saludo !== "" ? "saludo"
                                 : aura.atiende && aura.linea ? "linea"
                                 : aura.canal.startsWith("app:") ? "app"
                                 : aura.canal
    readonly property var app: aura.appDelCanal(aura.canal)
    // Los puntos de la perilla: solo con 2 canales o más y cuando no pasa una línea
    readonly property bool conPerilla: !vertical && !minima && aura.canales.length > 1
                                       && (capa === "reposo" || capa === "musica" || capa === "descarga" || capa === "app")
    readonly property int espacioPerilla: conPerilla ? (enBarra ? 24 : 30) : relleno

    // Ancho natural de la línea (sin recortar), para la Aura de la Barra
    readonly property real anchoLinea: 24 + 9 + quien.implicitWidth
                                       + (mensaje.text !== "" ? 9 + mensaje.implicitWidth : 0)
    readonly property real anchoContenido: capa === "linea" ? Math.min(420 - relleno * 2, anchoLinea)
                                         : capa === "saludo" ? textoSaludo.implicitWidth
                                         : capa === "musica" ? filaMusica.implicitWidth
                                         : capa === "descarga" ? filaDescarga.implicitWidth
                                         : capa === "app" ? filaApp.implicitWidth
                                         : filaReposo.implicitWidth
    // Privacidad: la cápsula va al inicio (ficha § 9). En la Aura mínima, sin línea, va sola.
    readonly property bool conCapsula: !vertical && aura.sensoresEnUso.length > 0
    readonly property real margenCapsula: (alto - 28) / 2
    readonly property bool soloCapsula: minima && conCapsula && capa !== "linea"
    readonly property real inicioContenido: conCapsula ? margenCapsula + capsula.width + 10 : relleno
    readonly property real anchoEnBarra: soloCapsula ? capsula.width + margenCapsula * 2
                                       : inicioContenido + anchoContenido + espacioPerilla

    width: vertical ? 46 : enBarra ? anchoEnBarra : (compacto ? 400 : 470)
    height: vertical ? columna.implicitHeight + 20 : alto
    // En la Barra es la misma píldora que se estira o se encoge mientras lo de adentro rueda
    // (260 ms, curva de entrada), nunca un salto.
    Behavior on width {
        enabled: pildora.enBarra && !pildora.vertical && !pildora.aura.sinMovimiento
        NumberAnimation { duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
    }

    // Aura nunca toma el foco: solo ratón. Pasar el ratón detiene el tiempo del aviso.
    // (Va primero para que los controles de música queden encima y reciban su clic.)
    MouseArea {
        id: area
        anchors.fill: parent
        onClicked: pildora.clic()
    }
    HoverHandler {
        id: encima
        onHoveredChanged: pildora.aura.ratonEnAura = hovered
    }
    // La rueda gira la perilla (abajo: siguiente canal; arriba: el anterior)
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            const d = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x
            if (Math.abs(d) < 15)
                return
            pildora.aura.girar(d < 0 ? 1 : -1)
        }
    }

    // --- Fondo ---------------------------------------------------------------------------
    Rectangle {
        anchors.fill: parent
        radius: pildora.vertical ? 23 : height / 2
        color: pildora.minima ? Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.92)
             : pildora.aura.noMolestar && !pildora.enBarra ? "#2a2633"
             : pildora.enBarra ? Qt.rgba(1, 1, 1, 0.06)
             : Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.55)
        border.width: 1
        border.color: encima.hovered ? Qt.rgba(1, 1, 1, 0.22)
                    : Qt.rgba(1, 1, 1, 0.14)
    }

    // --- El borde se usa para una cosa a la vez: el tiempo del aviso o el progreso ----------
    readonly property bool bordeTiempo: capa === "linea"
    Aro {
        anchors.fill: parent
        radio: pildora.vertical ? 23 : height / 2
        visible: pildora.bordeTiempo || pildora.aura.tareasActivas > 0
        grosor: pildora.bordeTiempo ? 3 : 2
        riel: pildora.bordeTiempo ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(1, 1, 1, 0.14)
        // Tiempo: se vacía desde el inicio (queda el tramo final). Progreso: se llena desde el inicio.
        progreso: pildora.bordeTiempo ? pildora.aura.tiempoRestante : pildora.aura.progreso
        inicio: pildora.bordeTiempo ? 1 - pildora.aura.tiempoRestante : 0
    }
    // No molestar: el borde Lily se vacía con el tiempo que queda (cuando no hay tiempo de aviso
    // ni progreso usando el borde)
    Aro {
        anchors.fill: parent
        radio: pildora.vertical ? 23 : height / 2
        visible: pildora.aura.noMolestar && !pildora.bordeTiempo && pildora.aura.tareasActivas === 0
        conRiel: false
        grosor: 2
        tinta: "#b79cfe"
        progreso: pildora.aura.noMolestarFraccion
        inicio: 1 - pildora.aura.noMolestarFraccion
    }
    // Un solo brillo: una pasada aurora por el borde cuando quedan avisos sin ver
    Aro {
        id: pasada
        anchors.fill: parent
        radio: pildora.vertical ? 23 : height / 2
        visible: animPasada.running
        conRiel: false
        grosor: 3
        progreso: 0.22
        SequentialAnimation {
            id: animPasada
            NumberAnimation { target: pasada; property: "inicio"; from: 0; to: 0.78; duration: 900; easing.type: Easing.InOutSine }
        }
    }
    // La cápsula de privacidad (encima del clic de la píldora: tiene su propio clic)
    Capsula {
        id: capsula
        visible: pildora.conCapsula
        z: 2
        x: pildora.margenCapsula
        anchors.verticalCenter: parent.verticalCenter
        sensores: pildora.aura.sensoresEnUso
        onEncima: si => pildora.aura.encimaCapsula(si, capsula)
        onClic: pildora.aura.abrirEnUso(capsula)
    }

    Connections {
        target: pildora.aura
        function onBrilla() { if (pildora.aura.atiende) animPasada.restart() }
    }

    component Punto: Rectangle {
        width: 4
        height: 4
        radius: 2
        color: Qt.rgba(1, 1, 1, 0.4)
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    }
    component Texto: Text {
        font.family: "Montserrat"
        font.weight: Grosor.contenido
        font.features: { "tnum": 1 }       // números tabulares: el ancho no salta cada segundo
        color: "white"
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    }
    // Botón redondo de la música (anterior · pausa · siguiente)
    component BotonMusica: Item {
        id: boton
        property string camino
        property string nombre
        property string accion
        property var aura
        property int lado: 32
        width: lado
        height: width
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
        Accessible.role: Accessible.Button
        Accessible.name: nombre
        Accessible.onPressAction: boton.aura.musica(boton.accion)
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: zonaBoton.containsMouse ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(1, 1, 1, 0.08)
        }
        Icono {
            anchors.centerIn: parent
            tamano: 14
            relleno: true
            camino: boton.camino
        }
        MouseArea {
            id: zonaBoton
            anchors.fill: parent
            hoverEnabled: true
            onClicked: boton.aura.musica(boton.accion)
        }
    }
    // Una capa de la píldora: lo nuevo entra desde abajo y lo de antes se va hacia arriba
    // (o al revés si la perilla gira hacia atrás). 260 ms, curva de entrada.
    component Capa: Item {
        id: unaCapa
        property bool activa: false
        property bool sinMovimiento: false
        property int direccion: 1
        width: parent ? parent.width : 0
        height: parent ? parent.height : 0
        opacity: activa ? 1 : 0
        visible: opacity > 0
        y: 0
        onActivaChanged: {
            if (sinMovimiento)
                return
            const dir = unaCapa.direccion
            if (activa) {
                salir.stop()
                y = dir * height
                entrar.start()
            } else {
                entrar.stop()
                salir.to = -dir * height
                salir.start()
            }
        }
        Behavior on opacity { NumberAnimation { duration: unaCapa.sinMovimiento ? 120 : 220 } }
        NumberAnimation {
            id: entrar
            target: unaCapa; property: "y"; to: 0; duration: 260
            easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1]
        }
        NumberAnimation {
            id: salir
            target: unaCapa; property: "y"; duration: 260
            easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1]
        }
    }

    // --- Lo que dice (horizontal) ----------------------------------------------------------
    Item {
        id: contenido
        visible: !pildora.vertical && !pildora.soloCapsula
        anchors.fill: parent
        anchors.leftMargin: pildora.inicioContenido
        anchors.rightMargin: pildora.espacioPerilla
        clip: true

        // Canal reposo
        Capa {
            activa: pildora.capa === "reposo"
            sinMovimiento: pildora.aura.sinMovimiento
            direccion: pildora.aura.direccion
            Row {
                id: filaReposo
                anchors.verticalCenter: parent.verticalCenter
                spacing: pildora.enBarra ? 9 : 12

                Texto {
                    text: pildora.aura.hora
                    font.pixelSize: pildora.tamanoHora
                    font.weight: Grosor.titulo
                }
                // Avisos sin ver: campana + número
                Rectangle {
                    visible: pildora.aura.sinVer > 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: filaSinVer.implicitWidth + 14
                    height: 22
                    radius: 11
                    color: Qt.rgba(1, 1, 1, 0.14)
                    Row {
                        id: filaSinVer
                        anchors.centerIn: parent
                        spacing: 4
                        Icono {
                            anchors.verticalCenter: parent.verticalCenter
                            tamano: 12
                            camino: "M6 9a6 6 0 0 1 12 0c0 5 2 6.5 2 6.5H4S6 14 6 9z M10 19a2 2 0 0 0 4 0"
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: pildora.aura.sinVer > 99 ? "99+" : pildora.aura.sinVer
                            font.family: "Montserrat"
                            font.pixelSize: 12
                            font.weight: Grosor.boton
                            color: "white"
                        }
                    }
                }
                // No molestar: hora → luna → tiempo que queda (en Lily)
                Luna {
                    visible: pildora.aura.noMolestar
                    anchors.verticalCenter: parent.verticalCenter
                }
                Texto {
                    visible: pildora.aura.noMolestar
                    text: pildora.aura.noMolestarQueda.replace("quedan ", "")
                    font.pixelSize: pildora.tamanoTexto
                    font.weight: Grosor.contenido
                    color: "#b79cfe"
                }
                Punto {}
                Texto {
                    text: pildora.aura.fecha
                    font.pixelSize: pildora.tamanoTexto
                    font.weight: Grosor.contenido
                    color: Qt.rgba(1, 1, 1, 0.74)
                }
            }
        }

        // Canal música: barras · título · artista + "1:36 / 6:52" · línea de reproducción · controles
        Capa {
            activa: pildora.capa === "musica"
            sinMovimiento: pildora.aura.sinMovimiento
            direccion: pildora.aura.direccion
            Row {
                id: filaMusica
                anchors.verticalCenter: parent.verticalCenter
                spacing: 11
                readonly property real anchoBloque: pildora.enBarra ? 230
                    : contenido.width - barrasMusica.width - controles.width - 11 - 12

                Barras {
                    id: barrasMusica
                    anchors.verticalCenter: parent.verticalCenter
                    moviendo: pildora.aura.suena && !pildora.aura.sinMovimiento
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: filaMusica.anchoBloque
                    spacing: 5
                    Item {
                        width: parent.width
                        height: tituloMusica.implicitHeight
                        Text {
                            id: tituloMusica
                            anchors.left: parent.left
                            anchors.right: tiempoMusica.left
                            anchors.rightMargin: 10
                            elide: Text.ElideRight
                            textFormat: Text.StyledText
                            text: "<font color=\"#ffffff\"><b>" + escapar(pildora.aura.cancion) + "</b></font>"
                                  + (pildora.aura.artista ? " · " + escapar(pildora.aura.artista) : "")
                            font.family: "Montserrat"
                            font.pixelSize: pildora.enBarra ? 13 : 14
                            font.weight: Grosor.contenido
                            color: Qt.rgba(1, 1, 1, 0.82)
                            function escapar(t) {
                                return String(t || "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
                            }
                        }
                        Text {
                            id: tiempoMusica
                            anchors.right: parent.right
                            anchors.baseline: tituloMusica.baseline
                            visible: pildora.aura.duracion > 0
                            text: pildora.aura.minutos(pildora.aura.posicion) + " / " + pildora.aura.minutos(pildora.aura.duracion)
                            font.family: "Montserrat"
                            font.features: { "tnum": 1 }
                            font.pixelSize: 11
                            font.weight: Grosor.contenido
                            color: Qt.rgba(1, 1, 1, 0.6)
                        }
                    }
                    // Línea de reproducción: 3 px, riel 16 % y el degradado
                    Rectangle {
                        width: parent.width
                        height: 3
                        radius: 2
                        color: Qt.rgba(1, 1, 1, 0.16)
                        Rectangle {
                            width: pildora.aura.duracion > 0 ? parent.width * pildora.aura.posicion / pildora.aura.duracion : 0
                            height: parent.height
                            radius: 2
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: Tema.uno }
                                GradientStop { position: 0.5; color: Tema.medio }
                                GradientStop { position: 1; color: Tema.dos }
                            }
                        }
                    }
                }
                Row {
                    id: controles
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    leftPadding: 1
                    BotonMusica {
                        aura: pildora.aura
                        lado: pildora.tamanoBoton
                        nombre: "Anterior"
                        accion: "anterior"
                        camino: "M18 6.4v11.2a.8.8 0 0 1-1.2.7l-8.4-5.6a.8.8 0 0 1 0-1.4l8.4-5.6a.8.8 0 0 1 1.2.7z M5.6 6h1.8v12H5.6z"
                    }
                    BotonMusica {
                        aura: pildora.aura
                        lado: pildora.tamanoBoton
                        nombre: pildora.aura.suena ? "Pausar" : "Reproducir"
                        accion: "pausa"
                        camino: pildora.aura.suena ? "M8 5.5h2.4v13H8zM13.6 5.5H16v13h-2.4z" : "M8 5.4v13.2l10.5-6.6z"
                    }
                    BotonMusica {
                        aura: pildora.aura
                        lado: pildora.tamanoBoton
                        nombre: "Siguiente"
                        accion: "siguiente"
                        camino: "M6 6.4v11.2a.8.8 0 0 0 1.2.7l8.4-5.6a.8.8 0 0 0 0-1.4L7.2 5.7A.8.8 0 0 0 6 6.4z M16.6 6h1.8v12h-1.8z"
                    }
                }
            }
        }

        // Canal descarga: "Descargando · nombre · 62 % · quedan 4 min" (el borde se llena)
        Capa {
            activa: pildora.capa === "descarga"
            sinMovimiento: pildora.aura.sinMovimiento
            direccion: pildora.aura.direccion
            Row {
                id: filaDescarga
                anchors.verticalCenter: parent.verticalCenter
                width: pildora.enBarra ? implicitWidth : parent.width
                spacing: 9
                readonly property var d: pildora.aura.descarga || ({ nombre: "", porcentaje: 0, queda: "" })
                // Descarga: flecha hacia abajo · copiar o mover: dos hojas
                CajaIcono { camino: (filaDescarga.d.verbo || "Descargando") === "Descargando" ? "M12 3.5v10.5M7.5 9.5L12 14l4.5-4.5M5 19.5h14"
                                    : "M9 9h10v10H9zM5 15V5h10" }
                Texto {
                    id: tituloDescarga
                    text: filaDescarga.d.verbo || "Descargando"
                    font.pixelSize: 15
                    font.weight: Grosor.titulo
                }
                Texto {
                    text: (filaDescarga.d.nombre ? filaDescarga.d.nombre + " · " : "") + filaDescarga.d.porcentaje + " %"
                          + (filaDescarga.d.queda ? " · " + filaDescarga.d.queda : "")
                    font.pixelSize: 14
                    font.weight: Grosor.contenido
                    color: Qt.rgba(1, 1, 1, 0.82)
                    elide: Text.ElideLeft
                    width: pildora.enBarra ? Math.min(implicitWidth, 330)
                                           : Math.max(0, Math.min(implicitWidth, filaDescarga.width - 24 - tituloDescarga.width - 18))
                }
            }
        }

        // Canal de una app: sus avisos sin ver ("Correo · 3 nuevos" · el último)
        Capa {
            activa: pildora.capa === "app"
            sinMovimiento: pildora.aura.sinMovimiento
            direccion: pildora.aura.direccion
            Row {
                id: filaApp
                anchors.verticalCenter: parent.verticalCenter
                width: pildora.enBarra ? implicitWidth : parent.width
                spacing: 9
                readonly property var a: pildora.app || ({ nombre: "", icono: "", cuantos: 0, ultimo: "" })
                CajaIcono { icono: filaApp.a.icono }
                Texto {
                    id: tituloApp
                    text: filaApp.a.nombre + (filaApp.a.cuantos > 1 ? " · " + filaApp.a.cuantos + " nuevos" : "")
                    font.pixelSize: 15
                    font.weight: Grosor.titulo
                }
                Texto {
                    text: filaApp.a.ultimo
                    font.pixelSize: 14
                    font.weight: Grosor.contenido
                    color: Qt.rgba(1, 1, 1, 0.82)
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    width: pildora.enBarra ? Math.min(implicitWidth, 200)
                                           : Math.max(0, Math.min(implicitWidth, filaApp.width - 24 - tituloApp.width - 18))
                }
            }
        }

        // Escalón 2 · Línea: icono · quién o qué · mensaje
        Capa {
            activa: pildora.capa === "linea"
            sinMovimiento: pildora.aura.sinMovimiento
            direccion: pildora.aura.direccion
            Row {
                id: filaLinea
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                spacing: 9
                readonly property var linea: pildora.aura.linea || ({ quien: "", mensaje: "", icono: "", camino: "" })

                CajaIcono {
                    id: cajaIcono
                    icono: filaLinea.linea.icono || ""
                    camino: filaLinea.linea.camino || ""
                    emblema: filaLinea.linea.emblema || ""
                }
                Texto {
                    id: quien
                    text: filaLinea.linea.quien
                    font.pixelSize: 15
                    font.weight: Grosor.titulo
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, filaLinea.width - cajaIcono.width - 9)
                }
                Texto {
                    id: mensaje
                    visible: text !== ""
                    text: filaLinea.linea.mensaje
                    font.pixelSize: 14
                    font.weight: Grosor.contenido
                    color: Qt.rgba(1, 1, 1, 0.82)
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    textFormat: Text.PlainText
                    width: Math.max(0, Math.min(implicitWidth, filaLinea.width - cajaIcono.width - quien.width - 18))
                }
            }
        }

        // Saludo: Montserrat 700, 18 (Compacto 14) (tipografía, 2026-11-29; antes Gloock 22/16)
        Capa {
            activa: pildora.capa === "saludo"
            sinMovimiento: pildora.aura.sinMovimiento
            direccion: pildora.aura.direccion
            Text {
                id: textoSaludo
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, parent.width)
                elide: Text.ElideRight
                text: pildora.aura.saludo
                font.family: "Montserrat"
                font.weight: Grosor.titulo
                font.pixelSize: pildora.compacto || pildora.enBarra ? 14 : 18
                color: "white"
            }
        }
    }

    // --- Los puntos de la perilla: el actual largo al 100 %, vecinos 55 %, luego 30 %, extremos 18 %
    Column {
        visible: pildora.conPerilla
        anchors.right: parent.right
        anchors.rightMargin: pildora.enBarra ? 11 : 15
        anchors.verticalCenter: parent.verticalCenter
        spacing: 3
        Repeater {
            model: pildora.aura.canales
            Rectangle {
                required property int index
                required property string modelData
                readonly property int distancia: Math.abs(index - Math.max(0, pildora.aura.canales.indexOf(pildora.aura.canal)))
                width: 4
                height: distancia === 0 ? 10 : 4
                radius: 2
                color: "white"
                opacity: distancia === 0 ? 1 : distancia === 1 ? 0.55 : distancia === 2 ? 0.3 : 0.18
                Behavior on height { NumberAnimation { duration: 200 } }
                Behavior on opacity { NumberAnimation { duration: 200 } }
            }
        }
    }

    // --- Vertical (Barra a la izquierda o a la derecha): hora en dos líneas y fecha ---------
    Column {
        id: columna
        visible: pildora.vertical
        anchors.centerIn: parent
        spacing: 2
        Repeater {
            model: pildora.aura.hora.split(/[: ]/).slice(0, 2)
            Texto {
                required property string modelData
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: undefined
                text: modelData
                font.pixelSize: 15
                font.weight: Grosor.titulo
            }
        }
        Texto {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: undefined
            text: pildora.aura.ahora.getDate()
            font.pixelSize: 11
            font.weight: Grosor.contenido
            color: Qt.rgba(1, 1, 1, 0.74)
        }
    }
}
