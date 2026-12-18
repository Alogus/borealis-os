// Tu PC está listo (v3 § 5): sobre el fondo oscurecido, tres pantallas (la central con el escritorio en
// miniatura: Aura con "Buenos días, <nombre>" y la Barra; las de los lados inclinadas ±8° con otros
// fondos), "Tu PC está listo", el texto y "Ir al escritorio". Confeti y serpentinas del launcher.
// "Ir al escritorio" cierra la Bienvenida y Aura saluda (en el ensayo solo cierra).
// En repetir (recorrido de la v2.1) sigue siendo "¡<nombre>, todo listo!" con "Empezar".
import QtQuick
import QtQuick.Effects
import "datos.js" as Datos

Item {
    id: listo
    readonly property bool v21: bv.modo === "repetir"
    readonly property string titulo: v21 ? (bv.nombre.trim() ? "¡" + bv.nombre.trim() + ", todo listo!" : "¡Todo listo!")
                                         : "Tu PC está listo"
    readonly property string texto: v21 ? "Ya puedes empezar a usar tu PC. Disfruta Borealis."
                                        : "Ya puedes usarlo. En tu escritorio te esperamos para conocer Borealis."
    function alPrincipal() { bv.terminar() }
    Accessible.role: Accessible.Pane
    Accessible.name: titulo + ". " + texto
    Component.onCompleted: empezar.forceActiveFocus()

    Column {
        anchors.centerIn: parent
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 640
            height: 230
            Pantallita { x: 20; y: 40; width: 230; height: 130; rotation: -8; indice: (bv.fondo + 1) % Datos.fondos.length }
            Pantallita { x: 390; y: 40; width: 230; height: 130; rotation: 8; indice: (bv.fondo + 2) % Datos.fondos.length }
            Pantallita {
                id: central
                x: 160
                y: 10
                width: 320
                height: 180
                indice: bv.fondo
                scale: 0.3
                opacity: 0
                Component.onCompleted: { scale = 1; opacity = 1 }
                Behavior on scale { NumberAnimation { duration: bv.ms(500); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
                Behavior on opacity { NumberAnimation { duration: bv.ms(500) } }
                Rectangle {
                    x: 8
                    y: 8
                    height: 22
                    radius: 11
                    width: saludo.implicitWidth + 18
                    color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.88)
                    Text {
                        id: saludo
                        anchors.centerIn: parent
                        text: bv.saludo
                        font.family: "Montserrat"
                        font.pixelSize: 9
                        font.weight: 600
                        color: "white"
                    }
                }
                Rectangle {
                    x: 5
                    width: parent.width - 10
                    y: parent.height - 5 - 20
                    height: 20
                    radius: 10
                    color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.88)
                    Row {
                        x: 5
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4
                        Rectangle { width: 13; height: 13; radius: 6.5; gradient: Degradado {} }
                        Repeater {
                            model: ["#B79CFE", "#E99794", "#FE9565"]
                            Rectangle { required property string modelData; width: 13; height: 13; radius: 4; color: modelData }
                        }
                    }
                    Rectangle {
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        width: 40
                        height: 14
                        radius: 7
                        color: Qt.rgba(1, 1, 1, 0.1)
                    }
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 6
            text: listo.titulo
            font.family: "Gloock"
            font.pixelSize: bv.tam(52)
            color: "white"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 10
            text: listo.texto
            font.family: "Montserrat"
            font.pixelSize: bv.tam(20)
            font.weight: bv.pesoContenido
            color: bv.blanco(0.82)
        }
        Item { width: 1; height: 26 }
        Boton {
            id: empezar
            anchors.horizontalCenter: parent.horizontalCenter
            principal: true
            texto: listo.v21 ? "Empezar" : "Ir al escritorio"
            onActivar: bv.terminar()
        }
    }

    Confeti {
        anchors.fill: parent
        visible: !bv.reducir
    }

    component Pantallita: Item {
        property alias indice: mini.indice
        Rectangle {
            anchors.fill: parent
            radius: 14
            color: "black"
            layer.enabled: true
            layer.effect: MultiEffect { shadowEnabled: true; shadowColor: Qt.rgba(0, 0, 0, 0.5); shadowBlur: 1; blurMax: 40; shadowVerticalOffset: 18 }
        }
        Miniatura { id: mini; anchors.fill: parent; radio: 14 }
    }
}
