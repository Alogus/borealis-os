/*
 * Borealis OS · La píldora de Aura (ficha os-aura § 3, § 11 y § 12).
 * Arriba: alto 52 · hora 22/700 · punto · fecha larga 16/500.
 * En la Barra: alto 46 · hora 17/700 · punto · fecha corta 15/500. Nunca más que hora y fecha.
 */
import QtQuick
import QtQuick.Shapes

Item {
    id: pildora

    property var aura
    property bool enBarra: false
    signal clic()

    readonly property bool vertical: aura.vertical
    readonly property int alto: enBarra ? 46 : 52
    readonly property int relleno: enBarra ? 18 : 24
    // Qué muestra arriba: saludo · No molestar · hora y fecha
    readonly property string modo: !enBarra && aura.saludo !== "" ? "saludo"
                                 : !enBarra && aura.noMolestar ? "noMolestar"
                                 : "base"

    implicitWidth: vertical ? 46 : contenido.implicitWidth + relleno * 2
    implicitHeight: vertical ? columna.implicitHeight + 20 : alto
    width: implicitWidth
    height: implicitHeight

    // El ancho se acomoda en 420 ms, curva de entrada, al cambiar lo que muestra
    Behavior on implicitWidth {
        enabled: !pildora.aura.sinMovimiento && !pildora.enBarra
        NumberAnimation { duration: 420; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
    }

    Rectangle {
        anchors.fill: parent
        radius: pildora.vertical ? 23 : height / 2
        color: pildora.aura.noMolestar && !pildora.enBarra ? "#2a2633"
             : pildora.enBarra ? Qt.rgba(1, 1, 1, 0.06)
             : Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.55)
        border.width: pildora.aura.noMolestar ? 1.5 : 1
        border.color: pildora.aura.noMolestar ? "#b79cfe"
                    : area.containsMouse ? Qt.rgba(1, 1, 1, 0.22)
                    : Qt.rgba(1, 1, 1, 0.14)
    }

    // Aro de progreso: tareas en curso
    Aro {
        anchors.fill: parent
        radio: pildora.vertical ? 23 : height / 2
        visible: pildora.aura.tareasActivas > 0
        progreso: pildora.aura.progreso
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
        color: "white"
        renderType: Text.NativeRendering
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    }

    // --- Horizontal (arriba o en la Barra de abajo/arriba) ---
    Item {
        id: contenido
        visible: !pildora.vertical
        anchors.fill: parent
        anchors.leftMargin: pildora.relleno
        anchors.rightMargin: pildora.relleno
        implicitWidth: pildora.modo === "saludo" ? filaSaludo.implicitWidth
                     : pildora.modo === "noMolestar" ? filaNoMolestar.implicitWidth
                     : filaBase.implicitWidth

        // Hora · fecha
        Row {
            id: filaBase
            anchors.verticalCenter: parent.verticalCenter
            spacing: pildora.enBarra ? 10 : 12
            opacity: pildora.modo === "base" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 200 } }

            Texto {
                text: pildora.aura.hora
                font.pixelSize: pildora.enBarra ? 17 : 22
                font.weight: Font.Bold
            }
            // Espacio de estado: lo que suena, en lugar del clima (máx. 200 px). En la Barra no cambia.
            Punto { visible: estado.visible }
            Row {
                id: estado
                visible: !pildora.enBarra && pildora.aura.hayMusica
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Barras {
                    anchors.verticalCenter: parent.verticalCenter
                    moviendo: pildora.aura.suena && !pildora.aura.sinMovimiento
                }
                Texto {
                    width: Math.min(implicitWidth, 200 - 22)
                    elide: Text.ElideRight
                    text: pildora.aura.queSuena
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                }
            }
            Punto {}
            Texto {
                text: pildora.enBarra ? pildora.aura.fechaCorta : pildora.aura.fechaLarga
                font.pixelSize: pildora.enBarra ? 15 : 16
                font.weight: Font.Medium
                color: Qt.rgba(1, 1, 1, 0.74)
            }
        }

        // "Buenos días, <nombre>"
        Row {
            id: filaSaludo
            anchors.verticalCenter: parent.verticalCenter
            opacity: pildora.modo === "saludo" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
            Texto {
                text: pildora.aura.saludo
                font.pixelSize: 18
                font.weight: Font.DemiBold
            }
        }

        // Luna · "No molestar · quedan 45 min" · punto · hora
        Row {
            id: filaNoMolestar
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12
            opacity: pildora.modo === "noMolestar" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 200 } }

            Luna { anchors.verticalCenter: parent.verticalCenter }
            Texto {
                text: "No molestar · " + pildora.aura.noMolestarQueda
                font.pixelSize: 15
                font.weight: Font.Medium
            }
            Punto {}
            Texto {
                text: pildora.aura.hora
                font.pixelSize: 22
                font.weight: Font.Bold
            }
        }
    }

    // --- Vertical (Barra a la izquierda o a la derecha): hora en dos líneas y fecha corta ---
    Column {
        id: columna
        visible: pildora.vertical
        anchors.centerIn: parent
        spacing: 2
        Texto {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: undefined
            text: pildora.aura.hora.split(":")[0]
            font.pixelSize: 15
            font.weight: Font.Bold
        }
        Texto {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: undefined
            text: pildora.aura.hora.split(":")[1]
            font.pixelSize: 15
            font.weight: Font.Bold
        }
        Texto {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: undefined
            text: pildora.aura.fechaCorta
            font.pixelSize: 11
            font.weight: Font.Medium
            color: Qt.rgba(1, 1, 1, 0.74)
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: pildora.clic()
    }
}
