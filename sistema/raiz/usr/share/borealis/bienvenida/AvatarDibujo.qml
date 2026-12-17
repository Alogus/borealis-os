// Un avatar en círculo: uno de los 19 del launcher, o uno de los 8 de color con el isotipo blanco
import QtQuick
import QtQuick.Effects
import "datos.js" as Datos

Item {
    id: dibujo
    property int indice: 0
    readonly property bool deColor: indice >= Datos.avatares.length
    Item {
        anchors.fill: parent
        layer.enabled: true
        layer.effect: MultiEffect { maskEnabled: true; maskSource: molde }
        Rectangle {
            anchors.fill: parent
            color: dibujo.deColor ? Datos.coloresAvatar[dibujo.indice - Datos.avatares.length] : "#2a2430"
        }
        Image {
            visible: !dibujo.deColor
            anchors.fill: parent
            source: dibujo.deColor ? "" : "img/av/" + Datos.avatares[dibujo.indice] + ".png"
            fillMode: Image.PreserveAspectCrop
            sourceSize: Qt.size(256, 256)
            smooth: true
            mipmap: true
        }
        Image {
            visible: dibujo.deColor
            width: parent.width * 0.64
            height: width
            x: (parent.width - width) / 2
            y: parent.height * 0.46 - height / 2
            source: "img/logo-w.svg"
            sourceSize: Qt.size(width * 2, height * 2)
        }
    }
    Rectangle {
        id: molde
        anchors.fill: parent
        radius: width / 2
        visible: false
        layer.enabled: true
    }
}
