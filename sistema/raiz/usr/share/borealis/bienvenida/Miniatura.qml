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
        // Al cambiar, la nueva aparece con un fundido sobre la anterior
        Image {
            id: anterior
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            smooth: true
            mipmap: true
        }
        Image {
            id: actual
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            smooth: true
            mipmap: true
            onStatusChanged: if (status === Image.Ready) aparecer.restart()
            NumberAnimation on opacity { id: aparecer; running: false; to: 1; duration: bv.ms(320); easing.type: Easing.InOutQuad }
        }
    }
    onCarpetaChanged: {
        aparecer.stop()
        anterior.source = actual.source
        actual.opacity = 0
        actual.source = sistema.miniatura(carpeta)
        if (actual.status === Image.Ready)
            aparecer.restart()
    }
    Component.onCompleted: actual.source = sistema.miniatura(carpeta)
    Rectangle {
        id: molde
        anchors.fill: parent
        radius: mini.radio
        visible: false
        layer.enabled: true
    }
}
