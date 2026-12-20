// Conoce Borealis · Tu Barra (v3 § 7): las dos miniaturas de la v2.1, Normal ("Cómodo en pantallas
// grandes") · Compacto ("Deja más espacio en pantallas pequeñas"), con el fondo elegido. La Barra real,
// abajo, cambia al instante (borealis-barra). Viene elegido el tamaño que tiene; si nunca lo eligió,
// Compacto cuando el ancho lógico de la pantalla es menor a 1440 (os-parche-proporciones).
import QtQuick
import "../bienvenida"
import "../bienvenida/trazos.js" as Trazos

Pagina {
    id: paso
    titulo: "Tu Barra"
    subtitulo: "Elige el tamaño y mira la Barra de abajo cambiar."
    primerFoco: null
    Component.onCompleted: primerFoco = opciones.itemAt(bv.tamano === "compacto" ? 1 : 0)

    Row {
        anchors.centerIn: parent
        spacing: 28
        Repeater {
            id: opciones
            model: [["normal", "Normal", "Cómodo en pantallas grandes"],
                    ["compacto", "Compacto", "Deja más espacio en pantallas pequeñas"]]
            Rectangle {
                id: op
                required property var modelData
                required property int index
                readonly property bool elegida: bv.tamano === modelData[0]
                readonly property bool c: modelData[0] === "compacto"
                width: 330
                height: columna.height + 28
                radius: 20
                color: elegida ? "#3c3448" : Qt.rgba(1, 1, 1, 0.07)
                activeFocusOnTab: true
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData[1] + ". " + modelData[2]
                Accessible.checked: elegida
                Keys.onSpacePressed: bv.elegirTamano(modelData[0])
                Keys.onLeftPressed: { bv.elegirTamano("normal"); opciones.itemAt(0).forceActiveFocus() }
                Keys.onRightPressed: { bv.elegirTamano("compacto"); opciones.itemAt(1).forceActiveFocus() }
                Column {
                    id: columna
                    x: 14
                    y: 14
                    width: 302
                    spacing: 10
                    // El escritorio en miniatura
                    Miniatura {
                        width: 302
                        height: 170
                        radio: 12
                        indice: bv.fondo
                        Rectangle {
                            x: op.c ? 6 : 8
                            y: op.c ? 6 : 8
                            height: op.c ? 16 : 22
                            width: op.c ? 92 : 126
                            radius: 11
                            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.9)
                            Text {
                                x: 8
                                anchors.verticalCenter: parent.verticalCenter
                                text: "7:07 · Sáb 14 Nov"
                                font.family: "Montserrat"
                                font.pixelSize: op.c ? 8 : 11
                                font.weight: 700
                                color: "white"
                            }
                        }
                        Rectangle {
                            x: op.c ? 6 : 8
                            width: parent.width - 2 * x
                            y: parent.height - height - (op.c ? 6 : 7)
                            height: op.c ? 20 : 28
                            radius: 14
                            color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.9)
                            Row {
                                x: op.c ? 6 : 8
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: op.c ? 5 : 7
                                Image {
                                    width: op.c ? 11 : 16
                                    height: width
                                    source: "../bienvenida/img/logo.svg"
                                    sourceSize: Qt.size(32, 32)
                                }
                                Repeater {
                                    model: ["#B79CFE", "#E99794", "#FE9565", "#7DB8FF"]
                                    Rectangle {
                                        required property string modelData
                                        width: op.c ? 11 : 16
                                        height: width
                                        radius: 4
                                        color: modelData
                                    }
                                }
                            }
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
                    x: parent.width - 20 - 26
                    y: 20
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
                    onClicked: bv.elegirTamano(op.modelData[0])
                }
            }
        }
    }
}
