/*
 * Borealis OS · La píldora de Aura (ficha os-aura v2 § 2 a § 6, § 11 y § 12).
 * La píldora nunca se transforma en otra cosa: cambia lo que dice ("la línea pasa").
 *   Escalón 1 · Reposo: hora · (avisos sin ver) · fecha
 *   Escalón 2 · Línea: icono de la app · quién o qué (negrita) · mensaje con "…"
 * En el escritorio: tamaño fijo 470 × 52 (Compacto 400 × 40); lo que no cabe se corta con "…".
 * En la Barra: alto 46 (Compacto 38); el ancho cambia según lo que muestra (línea: máx. 420).
 */
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

Item {
    id: pildora

    property var aura
    property bool enBarra: false
    signal clic()

    readonly property bool vertical: aura.vertical
    readonly property bool compacto: aura.compacto
    readonly property int alto: enBarra ? (compacto ? 38 : 46) : (compacto ? 40 : 52)
    readonly property int relleno: enBarra ? 14 : (compacto ? 16 : 24)
    readonly property int tamanoHora: enBarra ? 17 : (compacto ? 16 : 22)
    readonly property int tamanoTexto: enBarra ? 14 : (compacto ? 13 : 16)
    // Qué dice ahora: saludo · línea de un aviso · reposo
    readonly property string capa: aura.atiende && aura.saludo !== "" ? "saludo"
                                 : aura.atiende && aura.linea ? "linea"
                                 : "reposo"
    // Ancho natural de la línea (sin recortar), para la Aura de la Barra
    readonly property real anchoLinea: 24 + 9 + quien.implicitWidth
                                       + (mensaje.text !== "" ? 9 + mensaje.implicitWidth : 0)
    onCapaChanged: console.warn("AuraBorealis " + (enBarra ? "[barra]" : "[arriba]") + " la píldora dice: " + capa
                                + " visible=" + visible + " opacidad=" + opacity + " ancho=" + width)
    readonly property real anchoEnBarra: capa === "linea" ? Math.min(420, anchoLinea + relleno * 2)
                                       : capa === "saludo" ? textoSaludo.implicitWidth + relleno * 2
                                       : filaReposo.implicitWidth + relleno * 2

    width: vertical ? 46 : enBarra ? anchoEnBarra : (compacto ? 400 : 470)
    height: vertical ? columna.implicitHeight + 20 : alto

    // --- Fondo ---------------------------------------------------------------------------
    Rectangle {
        anchors.fill: parent
        radius: pildora.vertical ? 23 : height / 2
        color: pildora.aura.noMolestar && !pildora.enBarra ? "#2a2633"
             : pildora.enBarra ? Qt.rgba(1, 1, 1, 0.06)
             : Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.55)
        border.width: 1
        border.color: pildora.aura.noMolestar ? "#b79cfe"
                    : area.containsMouse ? Qt.rgba(1, 1, 1, 0.22)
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
        font.features: { "tnum": 1 }       // números tabulares: el ancho no salta cada segundo
        color: "white"
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    }
    // Una capa de la píldora: entra desde abajo y se va hacia arriba (260 ms, curva de entrada)
    component Capa: Item {
        id: unaCapa
        property bool activa: false
        property bool sinMovimiento: false
        width: parent ? parent.width : 0
        height: parent ? parent.height : 0
        opacity: activa ? 1 : 0
        visible: opacity > 0
        y: 0
        onActivaChanged: {
            if (sinMovimiento)
                return
            if (activa) {
                salir.stop()
                y = height
                entrar.start()
            } else {
                entrar.stop()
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
            target: unaCapa; property: "y"; to: -unaCapa.height; duration: 260
            easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1]
        }
    }

    // --- Lo que dice (horizontal) ----------------------------------------------------------
    Item {
        id: contenido
        visible: !pildora.vertical
        anchors.fill: parent
        anchors.leftMargin: pildora.relleno
        anchors.rightMargin: pildora.relleno
        clip: true

        // Escalón 1 · Reposo
        Capa {
            activa: pildora.capa === "reposo"
            sinMovimiento: pildora.aura.sinMovimiento
            Row {
                id: filaReposo
                anchors.verticalCenter: parent.verticalCenter
                spacing: pildora.enBarra ? 9 : 12

                Texto {
                    text: pildora.aura.hora
                    font.pixelSize: pildora.tamanoHora
                    font.weight: Font.Bold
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
                            font.weight: Font.Bold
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
                    font.weight: Font.DemiBold
                    color: "#b79cfe"
                }
                Punto {}
                Texto {
                    text: pildora.aura.fecha
                    font.pixelSize: pildora.tamanoTexto
                    font.weight: Font.Medium
                    color: Qt.rgba(1, 1, 1, 0.74)
                }
            }
        }

        // Escalón 2 · Línea: icono · quién o qué · mensaje
        Capa {
            activa: pildora.capa === "linea"
            sinMovimiento: pildora.aura.sinMovimiento
            Row {
                id: filaLinea
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                spacing: 9
                readonly property var linea: pildora.aura.linea || ({ quien: "", mensaje: "", icono: "" })

                // Icono de la app, tal como viene; sin app: icono neutro
                Rectangle {
                    id: cajaIcono
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    height: 24
                    radius: 7
                    color: Qt.rgba(1, 1, 1, 0.09)
                    Kirigami.Icon {
                        visible: filaLinea.linea.icono !== ""
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        source: filaLinea.linea.icono
                    }
                    Icono {
                        visible: filaLinea.linea.icono === ""
                        anchors.centerIn: parent
                        tamano: 15
                        camino: "M6 9a6 6 0 0 1 12 0c0 5 2 6.5 2 6.5H4S6 14 6 9z M10 19a2 2 0 0 0 4 0"
                    }
                }
                Texto {
                    id: quien
                    text: filaLinea.linea.quien
                    font.pixelSize: 15
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, filaLinea.width - cajaIcono.width - 9)
                }
                Texto {
                    id: mensaje
                    visible: text !== ""
                    text: filaLinea.linea.mensaje
                    font.pixelSize: 14
                    font.weight: Font.Medium
                    color: Qt.rgba(1, 1, 1, 0.82)
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    textFormat: Text.PlainText
                    width: Math.max(0, Math.min(implicitWidth, filaLinea.width - cajaIcono.width - quien.width - 18))
                }
            }
        }

        // Saludo: Gloock 22 (Compacto 16)
        Capa {
            activa: pildora.capa === "saludo"
            sinMovimiento: pildora.aura.sinMovimiento
            Text {
                id: textoSaludo
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, parent.width)
                elide: Text.ElideRight
                text: pildora.aura.saludo
                font.family: "Gloock"
                font.pixelSize: pildora.compacto || pildora.enBarra ? 16 : 22
                color: "white"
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
                font.weight: Font.Bold
            }
        }
        Texto {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: undefined
            text: pildora.aura.ahora.getDate()
            font.pixelSize: 11
            font.weight: Font.Medium
            color: Qt.rgba(1, 1, 1, 0.74)
        }
    }

    // Aura nunca toma el foco: solo ratón. Pasar el ratón detiene el tiempo del aviso.
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onContainsMouseChanged: pildora.aura.ratonEnAura = containsMouse
        onClicked: pildora.clic()
    }
}
