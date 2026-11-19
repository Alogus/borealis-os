/*
 * Borealis OS · Desplegable "EN USO AHORA" (ficha os-aura v2 § 9).
 * 340 de ancho, radio 22, fondo de panel. Una fila por app y sensor: icono del sensor en un
 * círculo de 28 del color elegido y "Videollamada usa la cámara" 13/500.
 * Clic en la fila: lleva a esa app (trae su ventana al frente).
 */
import QtQuick

Item {
    id: enUso

    property var aura
    property bool mostrar: false
    property bool haciaArriba: false
    property color tinta: "#fe9565"
    readonly property bool encima: zona.hovered

    width: 340
    height: columna.implicitHeight + 32
    function medir() {
        columna.forceLayout()
        return height
    }

    opacity: mostrar ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 160 } }
    transform: Translate {
        y: enUso.mostrar ? 0 : (enUso.haciaArriba ? 8 : -8)
        Behavior on y { NumberAnimation { duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] } }
    }

    HoverHandler { id: zona }

    Rectangle {
        anchors.fill: parent
        radius: 22
        color: Qt.rgba(23 / 255, 21 / 255, 25 / 255, 0.93)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)
    }

    Column {
        id: columna
        x: 16
        y: 16
        width: parent.width - 32
        spacing: 6

        Text {
            bottomPadding: 4
            text: "EN USO AHORA"
            font.family: "Montserrat"
            font.pixelSize: 12
            font.weight: Font.Bold
            font.letterSpacing: 12 * 0.08
            color: enUso.tinta
        }
        Repeater {
            model: enUso.aura ? enUso.aura.enUso : []
            Item {
                id: filaUso
                required property var modelData
                width: columna.width
                height: 40
                Accessible.role: Accessible.Button
                Accessible.name: textoUso.text
                Accessible.onPressAction: enUso.aura.irALaApp(modelData)
                Rectangle {
                    anchors.fill: parent
                    radius: 12
                    color: zonaFila.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
                }
                Rectangle {
                    x: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 28
                    height: 28
                    radius: 14
                    color: enUso.tinta
                    Icono {
                        anchors.centerIn: parent
                        tamano: 16
                        grosor: 2.4
                        color: "#171519"
                        camino: filaUso.modelData.sensor === "camara"
                                ? "M3.5 7.5h11v9h-11zM14.5 10.5l6-3v9l-6-3"
                                : "M12 3.5a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0v-5a3 3 0 0 1 3-3zM6 11.5a6 6 0 0 0 12 0M12 17.5v3"
                    }
                }
                Text {
                    id: textoUso
                    x: 6 + 28 + 10
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - x - 6
                    elide: Text.ElideRight
                    text: filaUso.modelData.app + (filaUso.modelData.sensor === "camara" ? " usa la cámara" : " usa el micrófono")
                    font.family: "Montserrat"
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    color: "white"
                }
                MouseArea {
                    id: zonaFila
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: enUso.aura.irALaApp(filaUso.modelData)
                }
            }
        }
    }
}
