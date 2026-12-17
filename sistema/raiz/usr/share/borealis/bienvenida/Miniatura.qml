// La miniatura de un fondo (el screenshot.png de su paquete), recortada con esquinas redondas
import QtQuick
import QtQuick.Effects
import "datos.js" as Datos

Item {
    id: mini
    property int indice: 0
    property string carpeta: Datos.fondos[indice].carpeta
    property real radio: 12
    Item {
        anchors.fill: parent
        layer.enabled: true
        layer.effect: MultiEffect { maskEnabled: true; maskSource: molde }
        Rectangle { anchors.fill: parent; color: "#2a2430" }
        Image {
            anchors.fill: parent
            source: sistema.miniatura(mini.carpeta)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            smooth: true
            mipmap: true
        }
    }
    Rectangle {
        id: molde
        anchors.fill: parent
        radius: mini.radio
        visible: false
        layer.enabled: true
    }
}
