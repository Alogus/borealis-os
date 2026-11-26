/*
 * Borealis OS · Vista previa al acomodar una ventana (ficha os-ventanas § 4).
 * Recuadro con radio 16, borde de 2 px del color de énfasis y relleno del mismo color al 18 %.
 * Sale desde la ventana y llega a su lugar con la curva de entrada (160 ms, prototipo).
 * Basado en la vista previa de KWin (outline.qml, GPL-2.0-only OR GPL-3.0-only).
 */
import QtQuick
import QtQuick.Window as QuickWindow

QuickWindow.Window {
    id: ventana

    readonly property color enfasis: "#b79cfe"
    property bool animar: false

    flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint
    color: "transparent"

    // "outline" lo pone KWin
    x: outline.unifiedGeometry.x
    y: outline.unifiedGeometry.y
    width: outline.unifiedGeometry.width
    height: outline.unifiedGeometry.height
    visible: outline.active

    onVisibleChanged: {
        if (!visible)
            return
        if (outline.visualParentGeometry.width > 0 && outline.visualParentGeometry.height > 0) {
            ventana.animar = false
            recuadro.ubicar(outline.visualParentGeometry)
            ventana.animar = true
            recuadro.ubicar(outline.geometry)
        } else {
            ventana.animar = false
            recuadro.ubicar(outline.geometry)
            ventana.animar = true
        }
    }

    Connections {
        target: outline
        function onUnifiedGeometryChanged() {
            if (ventana.visible) {
                ventana.animar = false
                recuadro.ubicar(outline.geometry)
                ventana.animar = true
            }
        }
        function onGeometryChanged() {
            if (ventana.visible)
                recuadro.ubicar(outline.geometry)
        }
    }

    Rectangle {
        id: recuadro
        function ubicar(g) {
            x = g.x - outline.unifiedGeometry.x
            y = g.y - outline.unifiedGeometry.y
            width = g.width
            height = g.height
        }
        radius: 16
        color: Qt.rgba(ventana.enfasis.r, ventana.enfasis.g, ventana.enfasis.b, 0.18)
        border.width: 2
        border.color: ventana.enfasis

        Behavior on x { enabled: ventana.animar; NumberAnimation { duration: 160; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
        Behavior on y { enabled: ventana.animar; NumberAnimation { duration: 160; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
        Behavior on width { enabled: ventana.animar; NumberAnimation { duration: 160; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
        Behavior on height { enabled: ventana.animar; NumberAnimation { duration: 160; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
    }
}
