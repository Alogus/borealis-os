// Botón de la tarjeta: alto 36, radio 18, 13/600. El principal (el último) lleva el degradado.
import QtQuick

Item {
    id: boton
    property string texto
    property bool principal: false
    signal clic()

    width: etiqueta.implicitWidth + 32
    height: 36
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: texto
    Accessible.onPressAction: clic()
    Keys.onReturnPressed: clic()
    Keys.onSpacePressed: clic()

    Rectangle {
        anchors.fill: parent
        radius: 18
        visible: !boton.principal
        color: zona.containsMouse ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.08)
    }
    Rectangle {
        anchors.fill: parent
        radius: 18
        visible: boton.principal
        opacity: zona.containsMouse ? 0.9 : 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#b79cfe" }
            GradientStop { position: 0.55; color: "#e99794" }
            GradientStop { position: 1; color: "#fe9565" }
        }
    }
    // Anillo de foco: 3 px, degradado, con aire
    Rectangle {
        visible: boton.activeFocus
        anchors.fill: parent
        anchors.margins: -5
        radius: 23
        color: "transparent"
        border.width: 3
        border.color: "#b79cfe"
    }
    Text {
        id: etiqueta
        anchors.centerIn: parent
        text: boton.texto
        font.family: "Montserrat"
        font.pixelSize: 13
        font.weight: boton.principal ? Font.Bold : Font.DemiBold
        color: boton.principal ? "#171519" : "white"
    }
    MouseArea {
        id: zona
        anchors.fill: parent
        hoverEnabled: true
        onClicked: boton.clic()
    }
}
