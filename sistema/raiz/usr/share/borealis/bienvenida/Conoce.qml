// Conoce Borealis OS (§ 5): 4 pantallas; la persona avanza cuando quiere. Etiqueta "CONOCE BOREALIS ·
// <n> DE 4" (13/700 Lily), título Gloock 38, texto 17 y una animación en bucle de 640 × 240 con el
// fondo elegido y una Barra de Borealis en miniatura. Bajo el pie: "Saltar recorrido" (va a Apoya).
// v3: la app Conoce Borealis (bv.appConoce) usa estas mismas 4 pantallas sin la etiqueta, sin los
// segmentos y sin "Saltar recorrido" (el avance vive en su lateral).
import QtQuick
import "trazos.js" as Trazos

Pagina {
    id: conoce
    readonly property int n: parseInt(bv.mostrado.slice(1)) || 1
    segmento: bv.appConoce ? 0 : n
    tamTitulo: 38
    tamSubtitulo: 17
    arriba: 8
    entre: 8
    titulo: ["Aura te cuenta lo que pasa", "Tus apps, a la mano", "Escribe y encuentra", "Siempre puedes volver"][n - 1]
    subtitulo: ["La hora, tus avisos y lo que suena viven aquí. Haz clic para verla completa.",
                "Con el \"+\" de la Barra fijas tus favoritas. Clic derecho sobre una para moverla o quitarla.",
                "Pulsa la tecla del logo y escribe: apps, ajustes y archivos aparecen al instante.",
                "Si algo deja de funcionar tras actualizar, vuelve a como estaba en Ajustes › Sistema."][n - 1]
    principal: n === 4 && !bv.appConoce ? "Continuar" : "Siguiente"
    cabeza: bv.appConoce ? null : etiqueta
    debajo: bv.appConoce ? null : saltar
    Component {
        id: etiqueta
        Text {
            topPadding: 14
            text: "CONOCE BOREALIS · " + conoce.n + " DE 4"
            font.family: "Montserrat"
            font.pixelSize: bv.tam(13)
            font.weight: 700
            font.letterSpacing: 1
            color: "#B79CFE"
        }
    }
    Component {
        id: saltar
        Enlace {
            texto: "Saltar recorrido"
            onActivar: bv.ir("apoya")
        }
    }

    // El tiempo de la escena (0 a 1, en bucle). Con "Reducir movimiento", una imagen quieta.
    readonly property int duracion: [6000, 9000, 7000, 9000][n - 1]
    property real t: 0
    NumberAnimation on t {
        running: !bv.reducir
        from: 0
        to: 1
        duration: conoce.duracion
        loops: Animation.Infinite
    }
    Component.onCompleted: if (bv.reducir) t = [0.4, 0.9, 0.7, 0.2][n - 1]
    // Valor en el momento t según puntos [[momento, valor], …], con un paso suave entre ellos
    function v(puntos, desfase) {
        let x = t - (desfase || 0)
        if (x < 0) x += 1
        if (x <= puntos[0][0]) return puntos[0][1]
        for (let i = 1; i < puntos.length; i++) {
            if (x <= puntos[i][0]) {
                const a = puntos[i - 1], b = puntos[i]
                const u = (x - a[0]) / Math.max(0.0001, b[0] - a[0])
                const s = u * u * (3 - 2 * u)
                return a[1] + (b[1] - a[1]) * s
            }
        }
        return puntos[puntos.length - 1][1]
    }

    Miniatura {
        id: escena
        anchors.horizontalCenter: parent.horizontalCenter
        y: 18
        width: 640
        height: 240
        radio: 20
        indice: bv.fondo

        // ── 1 · Aura con la hora recibe un aviso y vuelve a la hora (6 s) ──
        Rectangle {
            visible: conoce.n === 1
            x: 16
            y: 14
            height: 34
            radius: 17
            width: conoce.v([[0, 150], [0.12, 150], [0.22, 330], [0.58, 330], [0.68, 150], [1, 150]])
            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.88)
            clip: true
            Text {
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                opacity: conoce.v([[0, 1], [0.14, 1], [0.2, 0], [0.6, 0], [0.7, 1], [1, 1]])
                text: "7:07 · Sáb 14 Nov"
                font.family: "Montserrat"
                font.pixelSize: 13
                font.weight: 600
                color: "white"
            }
            Row {
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                opacity: conoce.v([[0, 0], [0.14, 0], [0.24, 1], [0.56, 1], [0.64, 0], [1, 0]])
                Rectangle { width: 18; height: 18; radius: 9; color: "#E99794"; anchors.verticalCenter: parent.verticalCenter }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Laura · ¿Almorzamos hoy?"
                    font.family: "Montserrat"
                    font.pixelSize: 13
                    font.weight: 600
                    color: "white"
                }
            }
        }

        // ── 2 · Tres apps pasan de la cuadrícula a la Barra, en el lugar del "+" (9 s) ──
        Rectangle {
            visible: conoce.n === 2
            x: 170
            y: 22
            width: 300
            height: 120
            radius: 16
            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.8)
            Grid {
                x: 16
                y: 16
                columns: 5
                columnSpacing: 22
                rowSpacing: 12
                Repeater {
                    model: ["#B79CFE", "#E99794", "#FE9565", "#7DB8FF", "#7FE3B0", "#FE9565", "#7FE3B0", "#7DB8FF", "#E99794", "#B79CFE"]
                    Rectangle {
                        id: app
                        required property string modelData
                        required property int index
                        // Cuándo se elige (aro blanco y pulsación): apps 4, 7 y 9
                        readonly property real inicio: index === 3 ? 0.04 : index === 6 ? 0.30 : index === 8 ? 0.56 : -1
                        readonly property real aro: inicio < 0 ? 0 : conoce.v([[0, 0], [inicio, 0], [inicio + 0.02, 1], [inicio + 0.08, 1], [inicio + 0.11, 0], [1, 0]])
                        width: 34
                        height: 34
                        radius: 8
                        color: modelData
                        scale: inicio < 0 ? 1 : conoce.v([[0, 1], [inicio + 0.06, 1], [inicio + 0.08, 0.88], [inicio + 0.11, 1], [1, 1]])
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: -3
                            radius: 11
                            color: "transparent"
                            border.width: 3
                            border.color: "white"
                            opacity: app.aro
                        }
                    }
                }
            }
        }

        // ── 3 · Todas las apps: se escribe "fon" y aparecen los resultados (7 s) ──
        Item {
            visible: conoce.n === 3
            anchors.fill: parent
            Rectangle { anchors.fill: parent; radius: 20; color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.72) }
            Rectangle {
                x: 170
                y: 14
                width: 300
                height: 36
                radius: 18
                color: Qt.rgba(1, 1, 1, 0.14)
                Row {
                    x: 14
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    Linea { anchors.verticalCenter: parent.verticalCenter; trazo: Trazos.lupa; lado: 15; grosor: 2; color: Qt.rgba(1, 1, 1, 0.7) }
                    Item {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 240
                        height: 18
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            opacity: conoce.t < 0.15 || conoce.t > 0.97 ? 1 : 0
                            text: "Busca apps, ajustes y archivos"
                            font.family: "Montserrat"
                            font.pixelSize: 14
                            font.weight: 500
                            color: Qt.rgba(1, 1, 1, 0.5)
                        }
                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: conoce.t < 0.15 || conoce.t > 0.97 ? "" : conoce.t < 0.26 ? "f" : conoce.t < 0.36 ? "fo" : "fon"
                                font.family: "Montserrat"
                                font.pixelSize: 14
                                font.weight: 600
                                color: "white"
                            }
                            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 2; height: 16; color: "#B79CFE" }
                        }
                    }
                }
            }
            Grid {
                x: 92
                y: 66
                width: 456
                columns: 8
                rowSpacing: 14
                opacity: conoce.v([[0, 1], [0.36, 1], [0.42, 0], [0.94, 0], [1, 1]])
                Repeater {
                    model: ["#B79CFE", "#E99794", "#FE9565", "#7DB8FF", "#7FE3B0", "#FE9565", "#B79CFE", "#E99794",
                            "#7DB8FF", "#E99794", "#7FE3B0", "#B79CFE", "#FE9565", "#7DB8FF", "#E99794", "#B79CFE"]
                    Column {
                        required property string modelData
                        width: 57
                        spacing: 5
                        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 32; height: 32; radius: 10; color: parent.modelData }
                        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 26; height: 4; radius: 2; color: Qt.rgba(1, 1, 1, 0.3) }
                    }
                }
            }
            Repeater {
                model: [["Fondo del escritorio", "Ajuste", "#B79CFE"], ["Fondos de viaje", "Carpeta", "#E99794"], ["Fonoteca", "App", "#FE9565"]]
                Rectangle {
                    id: resultado
                    required property var modelData
                    required property int index
                    readonly property real ver: conoce.v([[0, 0], [0.42, 0], [0.5, 1], [0.92, 1], [0.96, 0], [1, 0]], index * 0.1 / 7)
                    x: 170
                    y: 62 + index * 42 + 8 * (1 - ver)
                    width: 300
                    height: 36
                    radius: 18
                    color: Qt.rgba(1, 1, 1, 0.1)
                    opacity: ver
                    Row {
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10
                        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18; radius: 6; color: resultado.modelData[2] }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: resultado.modelData[0]
                            font.family: "Montserrat"
                            font.pixelSize: 13
                            font.weight: 600
                            color: "white"
                        }
                    }
                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: resultado.modelData[1]
                        font.family: "Montserrat"
                        font.pixelSize: 11
                        font.weight: 600
                        color: Qt.rgba(1, 1, 1, 0.55)
                    }
                }
            }
        }

        // ── 4 · Volver a la versión anterior: tres momentos (9 s) ──
        Item {
            visible: conoce.n === 4
            anchors.fill: parent
            Rectangle { anchors.fill: parent; radius: 20; color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.45) }
            Rectangle {
                x: 120
                y: 28
                width: 400
                height: 184
                radius: 20
                color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.92)
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.14)
                // Actualizaste a la 0.7 · y algo dejó de funcionar
                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 18
                    opacity: conoce.v([[0, 1], [0.34, 1], [0.38, 0], [1, 0]])
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 38; height: 38; radius: 19
                        color: "#FE9565"
                        Linea { anchors.centerIn: parent; trazo: Trazos.aviso; lado: 22; grosor: 2.6; color: "#171519" }
                    }
                    Texto4 { topPadding: 8; text: "Actualizaste a la nueva versión"; tam: 17; peso: 700 }
                    Texto4 { topPadding: 4; text: "y algo dejó de funcionar"; tam: 13; color: Qt.rgba(1, 1, 1, 0.72) }
                    Item { width: 1; height: 12 }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        height: 36
                        radius: 18
                        width: volver.implicitWidth + 32
                        gradient: Degradado {}
                        scale: conoce.v([[0, 1], [0.24, 1], [0.28, 1.06], [0.32, 0.95], [0.34, 1], [1, 1]])
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: -6
                            radius: 24
                            color: "transparent"
                            border.width: 6
                            border.color: Qt.rgba(1, 1, 1, 0.25)
                            opacity: conoce.v([[0, 0], [0.24, 0], [0.28, 1], [0.32, 0], [1, 0]])
                        }
                        Text {
                            id: volver
                            anchors.centerIn: parent
                            text: "Volver a la versión anterior"
                            font.family: "Montserrat"
                            font.pixelSize: 13
                            font.weight: 700
                            color: "#171519"
                        }
                    }
                }
                // Reiniciando en la 0.6…
                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 18
                    opacity: conoce.v([[0, 0], [0.36, 0], [0.4, 1], [0.56, 1], [0.6, 0], [1, 0]])
                    Texto4 { topPadding: 42; text: "Volviendo a tu versión anterior…"; tam: 17; peso: 700 }
                    Item { width: 1; height: 14 }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 240
                        height: 6
                        radius: 3
                        color: Qt.rgba(1, 1, 1, 0.2)
                        clip: true
                        Item {
                            height: 6
                            clip: true
                            width: 240 * Math.max(0, Math.min(1, (conoce.t - 0.38) / 0.18))
                            Rectangle { width: 240; height: 6; radius: 3; gradient: Degradado {} }
                        }
                    }
                }
                // Volviste a la 0.6
                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 18
                    opacity: conoce.v([[0, 0], [0.58, 0], [0.63, 1], [0.96, 1], [1, 0]])
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 38; height: 38; radius: 19
                        gradient: Degradado {}
                        Linea { anchors.centerIn: parent; trazo: Trazos.check; lado: 22; grosor: 3; color: "#171519" }
                    }
                    Texto4 { topPadding: 8; text: "Volviste a tu versión anterior"; tam: 17; peso: 700 }
                    Texto4 { topPadding: 4; text: "Todo funciona como antes.\nTus archivos, apps y ajustes siguen igual."; tam: 13; color: Qt.rgba(1, 1, 1, 0.72) }
                }
            }
        }

        // La Barra de Borealis en miniatura (escenas 1, 2 y 3)
        Rectangle {
            visible: conoce.n !== 4
            x: 10
            width: parent.width - 20
            y: parent.height - 9 - 40
            height: 40
            radius: 20
            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.88)
            Row {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Rectangle { width: 26; height: 26; radius: 13; gradient: Degradado {} }
                Repeater {
                    model: ["#B79CFE", "#E99794", "#FE9565"]
                    Rectangle { required property string modelData; width: 26; height: 26; radius: 8; color: modelData }
                }
                // Escena 2: las apps que se fijan aparecen aquí, donde está el "+"
                Repeater {
                    model: conoce.n === 2 ? [["#7DB8FF", 0.12], ["#7FE3B0", 0.38], ["#E99794", 0.64]] : []
                    Rectangle {
                        id: nueva
                        required property var modelData
                        readonly property real ver: conoce.v([[0, 0], [modelData[1], 0], [modelData[1] + 0.05, 1], [1, 1]])
                        anchors.verticalCenter: parent.verticalCenter
                        width: 26 * ver
                        height: 26
                        radius: 8
                        color: modelData[0]
                        scale: 0.4 + 0.6 * ver
                        opacity: ver * conoce.v([[0, 1], [0.93, 1], [0.98, 0], [1, 0]])
                    }
                }
                Rectangle {
                    width: 26
                    height: 26
                    radius: 8
                    color: Qt.rgba(1, 1, 1, 0.14)
                    Text { anchors.centerIn: parent; text: "+"; font.family: "Montserrat"; font.pixelSize: 15; font.weight: 700; color: "white" }
                }
            }
            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                height: 28
                radius: 14
                width: iconos.width + 20
                color: Qt.rgba(1, 1, 1, 0.1)
                Row {
                    id: iconos
                    anchors.centerIn: parent
                    spacing: 8
                    Linea { trazo: Trazos.wifi; lado: 14; grosor: 2 }
                    Linea { trazo: Trazos.sonido; lado: 14; grosor: 2 }
                    Linea { trazo: Trazos.bateria; lado: 14; grosor: 2 }
                }
            }
        }
    }

    component Texto4: Text {
        property int tam: 13
        property int peso: 500
        anchors.horizontalCenter: parent.horizontalCenter
        horizontalAlignment: Text.AlignHCenter
        font.family: "Montserrat"
        font.pixelSize: tam
        font.weight: peso
        lineHeight: 1.3
        color: "white"
    }
}
