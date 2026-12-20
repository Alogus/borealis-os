// Apoya a Borealis (§ 6): título con corazón que late (Peach), QR con aro que gira y corazones que
// suben, GITHUB SPONSORS + enlace (clic abre el navegador) y tres tarjetas. Pie: Atrás · Siguiente.
import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import "trazos.js" as Trazos

Pagina {
    id: apoya
    titulo: ""
    subtitulo: ""
    principal: bv.appConoce ? "Terminar" : bv.textos.siguiente     // en Conoce Borealis es el último paso

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 0
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10
            Linea {
                anchors.verticalCenter: parent.verticalCenter
                trazo: Trazos.corazon
                relleno: "#E99794"
                color: "transparent"
                lado: 28
                SequentialAnimation on scale {
                    running: !bv.reducir
                    loops: Animation.Infinite
                    NumberAnimation { to: 1.18; duration: 210 }
                    NumberAnimation { to: 1; duration: 210 }
                    NumberAnimation { to: 1.12; duration: 210 }
                    NumberAnimation { to: 1; duration: 770 }
                }
            }
            Text {
                text: "Apoya a Borealis"
                font.family: "Gloock"
                font.pixelSize: bv.tam(40)
                color: "white"
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 10
            width: Math.min(720, implicitWidth)
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: "Borealis es gratis y vive de donaciones voluntarias. Escanea el código o abre el enlace."
            font.family: "Montserrat"
            font.pixelSize: bv.tam(16)
            font.weight: bv.pesoContenido
            lineHeight: 1.4
            color: bv.blanco(0.78)
        }
        Item { width: 1; height: 16 }

        // QR con aro que gira y corazones que suben
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 160
            height: 160
            Item {
                x: -6
                y: -6
                width: 172
                height: 172
                layer.enabled: true
                layer.effect: MultiEffect { maskEnabled: true; maskSource: moldeAro }
                Shape {
                    x: (172 - 380) / 2
                    y: (172 - 380) / 2
                    width: 380
                    height: 380
                    RotationAnimation on rotation {
                        running: !bv.reducir
                        from: 0
                        to: 360
                        duration: 4000
                        loops: Animation.Infinite
                    }
                    ShapePath {
                        strokeColor: "transparent"
                        fillGradient: ConicalGradient {
                            centerX: 190; centerY: 190
                            angle: 90
                            GradientStop { position: 0; color: "#B79CFE" }
                            GradientStop { position: 0.33; color: "#E99794" }
                            GradientStop { position: 0.66; color: "#FE9565" }
                            GradientStop { position: 1; color: "#B79CFE" }
                        }
                        PathSvg { path: "M0 0H380V380H0Z" }
                    }
                }
            }
            Rectangle {
                id: moldeAro
                x: -6
                y: -6
                width: 172
                height: 172
                radius: 24
                visible: false
                layer.enabled: true
            }
            Rectangle {
                anchors.fill: parent
                radius: 18
                color: "white"
                Image {
                    anchors.fill: parent
                    anchors.margins: 13
                    source: "img/qr.svg"
                    sourceSize: Qt.size(268, 268)
                    smooth: false
                }
                Accessible.role: Accessible.Graphic
                Accessible.name: "Código QR de GitHub Sponsors"
            }
            Repeater {
                model: [-30, -14, 172, 188, -22, 180]
                Text {
                    id: corazon
                    required property int modelData
                    required property int index
                    property real vuelo: 0
                    visible: !bv.reducir
                    x: modelData
                    y: 160 - 10 - height - 150 * vuelo
                    text: "♥"
                    font.pixelSize: 15
                    color: "#E99794"
                    scale: 0.6 + 0.5 * vuelo
                    opacity: vuelo < 0.2 ? 0.9 * vuelo / 0.2 : 0.9 * (1 - (vuelo - 0.2) / 0.8)
                    SequentialAnimation {
                        running: !bv.reducir
                        PauseAnimation { duration: corazon.index * 550 }
                        NumberAnimation {
                            target: corazon
                            property: "vuelo"
                            from: 0
                            to: 1
                            duration: 3200
                            easing.type: Easing.OutQuad
                            loops: Animation.Infinite
                        }
                    }
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 14
            text: "GITHUB SPONSORS"
            font.family: "Montserrat"
            font.pixelSize: bv.tam(12)
            font.weight: 700
            font.letterSpacing: 1.7
            color: bv.blanco(0.6)
        }
        Enlace {
            anchors.horizontalCenter: parent.horizontalCenter
            texto: "github.com/sponsors/Alogus"
            colorTexto: "#B79CFE"
            tamano: 16
            onActivar: sistema.abrirEnlace("https://github.com/sponsors/Alogus")
        }
        Item { width: 1; height: 10 }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 12
            Repeater {
                model: [["Es voluntario", "Tú decides si apoyar\ny cuánto.", "#B79CFE"],
                        ["No desbloquea nada", "Borealis es igual\npara todos.", "#E99794"],
                        ["Ayuda a que siga", "Tiempo y mejoras\npara Borealis.", "#FE9565"]]
                Rectangle {
                    id: tarjeta
                    required property var modelData
                    width: 220
                    height: 74
                    radius: 18
                    color: Qt.rgba(1, 1, 1, 0.06)
                    Column {
                        id: col
                        y: 12
                        x: 14
                        width: 192
                        spacing: 4
                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: tarjeta.modelData[0]
                            font.family: "Montserrat"
                            font.pixelSize: bv.tam(15)
                            font.weight: 700
                            color: tarjeta.modelData[2]
                        }
                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WordWrap
                            text: tarjeta.modelData[1]
                            font.family: "Montserrat"
                            font.pixelSize: bv.tam(13)
                            font.weight: bv.pesoContenido
                            color: bv.blanco(0.72)
                        }
                    }
                }
            }
        }
    }
}
