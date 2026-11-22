// Borealis OS · Botón de texto de la confirmación de apagado: alto 38, radio 19.
// Principal: degradado Borealis con texto oscuro.
import QtQuick

Item {
    id: pastilla
    property string texto
    property bool principal: false
    readonly property bool resaltada: area.containsMouse || activeFocus
    signal clic()

    width: etiqueta.implicitWidth + 32
    height: 38
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: texto
    Accessible.onPressAction: clic()

    Rectangle {
        anchors.fill: parent
        radius: 19
        color: pastilla.principal ? "transparent" : (pastilla.resaltada ? "#26212b" : Qt.rgba(1, 1, 1, 0.08))
        gradient: pastilla.principal ? borealis : null
        Gradient {
            id: borealis
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#b79cfe" }
            GradientStop { position: 0.55; color: "#e99794" }
            GradientStop { position: 1; color: "#fe9565" }
        }
    }
    Text {
        id: etiqueta
        anchors.centerIn: parent
        text: pastilla.texto
        font.family: "Montserrat"
        font.pixelSize: 13
        font.weight: pastilla.principal ? Font.Bold : Font.DemiBold
        color: pastilla.principal ? "#171519" : "white"
    }
    Aro { visible: pastilla.resaltada; radio: 19 }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: pastilla.clic()
    }
    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
            pastilla.clic()
            e.accepted = true
        }
    }
}
