// Tu avatar: la foto que elegiste, o tu inicial en Montserrat 700, con el aro de la mezcla (Lily → Peach con Borealis)
import QtQuick
import Borealis.Texto
import QtQuick.Effects

Item {
    id: avatar
    property real lado: 32
    width: lado
    height: lado
    Rectangle {
        anchors.fill: parent
        radius: width / 2
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Tema.uno }       // Borealis: Lily → Peach, como siempre
            GradientStop { position: 1; color: Tema.medio }
        }
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: Math.max(2, avatar.lado / 30)
        radius: width / 2
        color: "#171519"
        Text {
            visible: !foto.visible
            anchors.centerIn: parent
            text: sistema.nombre.charAt(0).toUpperCase()
            font.family: "Montserrat"
            font.weight: Grosor.titulo
            font.pixelSize: avatar.lado * 0.42
            color: "white"
        }
        Image {
            id: foto
            anchors.fill: parent
            source: sistema.avatar
            visible: sistema.avatar !== "" && status === Image.Ready
            fillMode: Image.PreserveAspectCrop
            layer.enabled: true
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: mascara
            }
        }
        Rectangle { id: mascara; anchors.fill: parent; radius: width / 2; visible: false; layer.enabled: true }
    }
}
