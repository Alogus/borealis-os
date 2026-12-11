/*
 * Borealis OS · Vista previa al acomodar una ventana (ficha os-ventanas § 4).
 * Recuadro con radio 16, borde de 2 px del color de énfasis y relleno del mismo color al 18 %,
 * con desenfoque detrás (KWin desenfoca toda la ventana que lleva la marca "kwin_blur").
 * Para que el desenfoque coincida con el recuadro, la ventana ocupa justo el lugar de destino
 * y aparece con un fundido (160 ms, curva de entrada) en vez de crecer desde la ventana.
 * Basado en la vista previa de KWin (outline.qml, GPL-2.0-only OR GPL-3.0-only).
 */
import QtQuick
import Borealis.Texto
import QtQuick.Window as QuickWindow

QuickWindow.Window {
    id: ventana

    property bool kwin_blur: true
    readonly property color enfasis: Tema.base

    flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint
    color: "transparent"

    // "outline" lo pone KWin
    x: outline.geometry.x
    y: outline.geometry.y
    width: outline.geometry.width
    height: outline.geometry.height
    visible: outline.active

    onVisibleChanged: {
        if (visible) {
            recuadro.opacity = 0
            entrada.restart()
        }
    }

    Rectangle {
        id: recuadro
        anchors.fill: parent
        radius: 16
        color: Qt.rgba(ventana.enfasis.r, ventana.enfasis.g, ventana.enfasis.b, 0.18)
        border.width: 2
        border.color: ventana.enfasis

        NumberAnimation on opacity {
            id: entrada
            running: false
            from: 0
            to: 1
            duration: 160
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1]
        }
    }
}
