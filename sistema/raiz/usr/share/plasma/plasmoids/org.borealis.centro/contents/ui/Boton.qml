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
    property bool conFlecha: false                    // Wi‑Fi y Bluetooth: flecha → subpanel
    readonly property alias flecha: botonFlecha
    readonly property bool resaltado: (area.containsMouse && habilitado && !areaFlecha.containsMouse) || activeFocus
    signal clic()
    signal abrirFlecha()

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
        anchors.rightMargin: boton.conFlecha ? 44 : 14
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

    // Un solo aro, alrededor del botón entero (también cuando la flecha tiene el foco)
    Aro { visible: boton.resaltado || botonFlecha.resaltada; radio: 20 }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: boton.habilitado ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (boton.habilitado) boton.clic()
    }
    // Flecha "más": 36 de ancho a la derecha del botón, con su raya a la izquierda
    Item {
        id: botonFlecha
        visible: boton.conFlecha && boton.habilitado
        anchors.right: parent.right
        width: 36
        height: parent.height
        activeFocusOnTab: visible
        Accessible.role: Accessible.Button
        Accessible.name: "Ver " + boton.nombre
        readonly property bool resaltada: areaFlecha.containsMouse || activeFocus
        Rectangle {
            anchors.fill: parent
            color: botonFlecha.resaltada ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
            radius: 20
            // solo las esquinas de la derecha redondas
            Rectangle { width: 20; height: parent.height; color: parent.color }
        }
        Rectangle { width: 1; height: parent.height; color: Qt.rgba(1, 1, 1, 0.12) }
        Icono {
            anchors.centerIn: parent
            tamano: 16
            caminos: [{ d: "M9 6l6 6-6 6" }]
            color: Qt.rgba(1, 1, 1, 0.7)
        }
        MouseArea {
            id: areaFlecha
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: boton.abrirFlecha()
        }
        Keys.onPressed: (e) => {
            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
                boton.abrirFlecha()
                e.accepted = true
            }
        }
    }

    Keys.onPressed: (e) => {
        if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) && boton.habilitado) {
            boton.clic()
            e.accepted = true
        }
    }
}
