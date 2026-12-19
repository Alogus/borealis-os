// 6 · ¿Cómo lo ves mejor? (v3 § 3 › 6): tres tarjetas de 250 (Más espacio · Recomendada · Más grande),
// cada una con una miniatura de 222 × 125 (el fondo, una ventana y la Barra a ese tamaño). Viene elegida
// "Recomendada": la escala que la pantalla tiene ahora (la que KDE eligió). Más espacio es un escalón
// (25 %) abajo y Más grande uno arriba. Siempre salen las tres (Andrés, 2026-12-19; la ficha ocultaba
// "Más espacio" al 100 %: ahí baja a 75 %). Cambia de verdad al
// instante (bv.elegirEscala): la ventana se desvanece, cambia la escala y vuelve con su tamaño nuevo
// (en el ensayo se simula creciendo o encogiéndose desde su centro).
import QtQuick
import "trazos.js" as Trazos

Pagina {
    id: paso
    paso: 6
    titulo: "¿Cómo lo ves mejor?"
    subtitulo: "El tamaño de todo lo que hay en la pantalla. Cambia al instante: mira esta misma ventana."
    debajoTexto: "Puedes cambiarlo después en Ajustes › Pantalla y sonido."
    primerFoco: null
    Component.onCompleted: {
        bv.leerEscala()
        primerFoco = opciones.itemAt(1)
    }

    readonly property var todas: [[-1, "Más espacio", "Cabe más en la pantalla", 0.9],
                                  [0, "Recomendada", "La mejor para tu pantalla", 1],
                                  [1, "Más grande", "Todo se lee más fácil", 1.12]]
    readonly property var lista: todas
    function enfocarElegida() {
        for (let i = 0; i < lista.length; i++)
            if (lista[i][0] === bv.escala)
                opciones.itemAt(i).forceActiveFocus()
    }
    function mover(i) {
        const j = Math.max(0, Math.min(lista.length - 1, i))
        bv.elegirEscala(lista[j][0])
        opciones.itemAt(j).forceActiveFocus()
    }

    Row {
        anchors.centerIn: parent
        spacing: 22
        Repeater {
            id: opciones
            model: paso.lista
            Rectangle {
                id: op
                required property var modelData
                required property int index
                readonly property bool elegida: bv.escala === modelData[0]
                readonly property real v: modelData[3]
                width: 250
                height: columna.height + 28
                radius: 20
                color: elegida ? "#3c3448" : Qt.rgba(1, 1, 1, 0.07)
                activeFocusOnTab: true
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData[1] + ". " + modelData[2]
                Accessible.checked: elegida
                Keys.onSpacePressed: bv.elegirEscala(modelData[0])
                Keys.onLeftPressed: paso.mover(index - 1)
                Keys.onRightPressed: paso.mover(index + 1)
                Column {
                    id: columna
                    x: 14
                    y: 14
                    width: 222
                    spacing: 8
                    // El escritorio en miniatura: una ventana y la Barra a ese tamaño
                    Miniatura {
                        width: 222
                        height: 125
                        radio: 12
                        indice: bv.fondo
                        Rectangle {
                            x: Math.round(parent.width * 0.14)
                            y: Math.round(parent.height * 0.14)
                            width: Math.round(parent.width * 0.46 * op.v)
                            height: Math.round(parent.height * 0.48 * op.v)
                            radius: 8
                            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.88)
                        }
                        Rectangle {
                            x: Math.round(parent.width * 0.06)
                            width: parent.width - 2 * x
                            height: Math.round(parent.height * 0.12 * op.v)
                            y: parent.height - Math.round(parent.height * 0.06) - height
                            radius: 8
                            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.88)
                        }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: op.modelData[1]
                        font.family: "Montserrat"
                        font.pixelSize: bv.tam(17)
                        font.weight: 700
                        color: "white"
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        topPadding: -4
                        text: op.modelData[2]
                        font.family: "Montserrat"
                        font.pixelSize: bv.tam(13)
                        font.weight: bv.pesoContenido
                        color: bv.blanco(0.65)
                    }
                }
                // Check de la elegida (26, degradado)
                Rectangle {
                    x: parent.width - 18 - 26
                    y: 18
                    width: 26
                    height: 26
                    radius: 13
                    gradient: Degradado {}
                    opacity: op.elegida ? 1 : 0
                    scale: op.elegida ? 1 : 0.6
                    Behavior on opacity { NumberAnimation { duration: bv.ms(180) } }
                    Behavior on scale { NumberAnimation { duration: bv.ms(220); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
                    Linea { anchors.centerIn: parent; trazo: Trazos.check; color: "#171519"; lado: 14; grosor: 3 }
                }
                Aro { visible: zona.containsMouse || (op.activeFocus && bv.teclado); radio: 20 }
                MouseArea {
                    id: zona
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: bv.elegirEscala(op.modelData[0])
                }
            }
        }
    }
}
