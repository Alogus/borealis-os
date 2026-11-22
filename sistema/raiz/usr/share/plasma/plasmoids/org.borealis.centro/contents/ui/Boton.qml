/*
 * Borealis OS · Un botón del Centro rápido (ficha os-centro-rapido § 3).
 * Alto 64, radio 20. Encendido: icono pleno + fondo suave de su color, sin borde.
 * Apagado: icono al 45 % (con raya si la tiene), borde fino blanco 14 %.
 */
import QtQuick

Item {
    id: boton
    property string nombre
    property string estado
    property bool encendido: false
    property bool habilitado: true
    property var caminos: []
    property color tinta: "white"                     // color del icono encendido
    property color suave: Qt.rgba(1, 1, 1, 0.14)      // fondo encendido
    readonly property bool resaltado: (area.containsMouse && habilitado) || activeFocus
    signal clic()

    height: 64
    activeFocusOnTab: true
    opacity: habilitado ? 1 : 0.5
    Accessible.role: Accessible.CheckBox
    Accessible.checkable: true
    Accessible.checked: encendido
    Accessible.name: nombre + ", interruptor, " + (encendido ? "encendido" : "apagado") + (estado ? ", " + estado : "")
    Accessible.onPressAction: if (habilitado) clic()

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: boton.encendido ? boton.suave : (area.containsMouse && boton.habilitado ? Qt.rgba(1, 1, 1, 0.05) : "transparent")
        border.width: boton.encendido ? 0 : 1
        border.color: Qt.rgba(1, 1, 1, 0.14)
        Behavior on color { ColorAnimation { duration: 180 } }
    }

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        Icono {
            anchors.verticalCenter: parent.verticalCenter
            tamano: 22
            caminos: boton.caminos
            color: boton.encendido ? boton.tinta : Qt.rgba(1, 1, 1, 0.45)
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 34
            spacing: 2
            Text {
                width: parent.width
                text: boton.nombre
                elide: Text.ElideRight
                font.family: "Montserrat"
                font.pixelSize: 14
                font.weight: boton.encendido ? Font.Bold : Font.DemiBold
                color: boton.encendido ? "white" : Qt.rgba(1, 1, 1, 0.62)
            }
            Text {
                width: parent.width
                visible: text.length > 0
                text: boton.estado
                elide: Text.ElideRight
                font.family: "Montserrat"
                font.pixelSize: 12
                font.weight: Font.Medium
                color: boton.encendido ? Qt.rgba(1, 1, 1, 0.78) : Qt.rgba(1, 1, 1, 0.45)
            }
        }
    }

    Aro { visible: boton.resaltado; radio: 20 }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: boton.habilitado ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (boton.habilitado) boton.clic()
    }
    Keys.onPressed: (e) => {
        if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) && boton.habilitado) {
            boton.clic()
            e.accepted = true
        }
    }
}
