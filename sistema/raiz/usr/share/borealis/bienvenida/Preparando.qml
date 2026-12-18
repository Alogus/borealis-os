// Preparando tu PC (v3 § 4): sin ventana, sobre el fondo oscurecido. Isotipo de 130 con la animación de
// espera, barra de 520 × 8 y una frase que cambia (entra subiendo 10 px). Mínimo 4,2 s; al terminar pasa
// directo a "Tu PC está listo" (🆕 sin la pantalla intermedia). La carga es real (bv.aplicar): si tarda
// más que las 4 frases, la barra espera en 90 %. En el ensayo no se cambia nada.
// En repetir (recorrido de la v2.1) sigue igual que antes: "Tu PC está listo." y a los 1,7 s, Conoce.
import QtQuick
import "datos.js" as Datos
import "trazos.js" as Trazos

Item {
    id: prep
    property bool listo: false
    property bool aplicado: false
    property bool frasesDichas: false
    property int frase: 0
    Component.onCompleted: Qt.callLater(bv.aplicar)
    Connections {
        target: bv
        function onAplicado() {
            prep.aplicado = true
            prep.terminar()
        }
    }
    function terminar() {
        if (!aplicado || !frasesDichas || listo)
            return
        barra.width = 520
        if (bv.modo === "repetir") {
            listo = true
            pasar.start()
        } else {
            alListo.start()
        }
    }
    readonly property var frases: ["Acomodando tus apps…",
                                   bv.red !== "" ? "Trayendo el clima de " + Datos.ciudades[bv.ciudad][0] + "…" : "Dejando todo a tu gusto…",
                                   "Poniendo tu nombre en la puerta…",
                                   "Encendiendo la aurora…"]
    Accessible.role: Accessible.Pane
    Accessible.name: listo ? "Tu PC está listo." : "Preparando tu PC"

    Timer {
        id: reloj
        property int vuelta: 0
        interval: 1050
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (vuelta < 4) {
                prep.frase = vuelta
                // La última frase llena la barra solo si ya se aplicó todo; si no, espera en 90 %
                barra.width = vuelta < 3 ? 520 * (vuelta + 1) / 4 : (prep.aplicado ? 520 : 468)
                textoFrase.entrar()
                vuelta++
            } else {
                stop()
                prep.frasesDichas = true
                prep.terminar()
            }
        }
    }
    Timer {
        id: pasar
        interval: 1700
        onTriggered: bv.ir("c1")
    }
    Timer {
        id: alListo                              // deja ver la barra llena un momento
        interval: bv.ms(350)
        onTriggered: bv.ir("listo")
    }

    Column {
        anchors.centerIn: parent
        visible: !prep.listo
        Isotipo {
            anchors.horizontalCenter: parent.horizontalCenter
            lado: 130
            modo: "espera"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 10
            text: "Preparando tu PC"
            font.family: "Gloock"
            font.pixelSize: bv.tam(52)
            color: "white"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 10
            text: "Estamos aplicando lo que elegiste."
            font.family: "Montserrat"
            font.pixelSize: bv.tam(20)
            font.weight: bv.pesoContenido
            color: bv.blanco(0.78)
        }
        Item { width: 1; height: 30 }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 520
            height: 8
            radius: 4
            color: Qt.rgba(1, 1, 1, 0.2)
            clip: true
            Item {
                id: barra
                width: 0
                height: 8
                clip: true
                Behavior on width { NumberAnimation { duration: bv.ms(1000) } }
                Rectangle { width: 520; height: 8; radius: 4; gradient: Degradado {} }
            }
        }
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 520
            height: 42
            Text {
                id: textoFrase
                property real corrida: 0
                anchors.horizontalCenter: parent.horizontalCenter
                y: 16 + corrida
                text: prep.frases[prep.frase]
                font.family: "Montserrat"
                font.pixelSize: bv.tam(17)
                font.weight: bv.pesoBoton
                color: "white"
                function entrar() { entrada.restart() }
                ParallelAnimation {
                    id: entrada
                    NumberAnimation { target: textoFrase; property: "corrida"; from: 10; to: 0; duration: bv.ms(380); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
                    NumberAnimation { target: textoFrase; property: "opacity"; from: 0; to: 1; duration: bv.ms(380) }
                }
            }
        }
    }

    // Tu PC está listo.
    Column {
        anchors.centerIn: parent
        visible: prep.listo
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 64
            height: 64
            radius: 32
            gradient: Degradado {}
            scale: prep.listo ? 1 : 0.3
            opacity: prep.listo ? 1 : 0
            Behavior on scale { NumberAnimation { duration: bv.ms(320); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
            Behavior on opacity { NumberAnimation { duration: bv.ms(320) } }
            Linea { anchors.centerIn: parent; trazo: Trazos.check; color: "#171519"; lado: 34; grosor: 3 }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 18
            text: "Tu PC está listo."
            font.family: "Gloock"
            font.pixelSize: bv.tam(52)
            color: "white"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 10
            text: "Ahora, lo mejor."
            font.family: "Montserrat"
            font.pixelSize: bv.tam(20)
            font.weight: bv.pesoContenido
            color: bv.blanco(0.78)
        }
    }
}
