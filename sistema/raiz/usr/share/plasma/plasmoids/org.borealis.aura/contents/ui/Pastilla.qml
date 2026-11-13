// Pastilla con acción (alto 36, fill-pill, 13/600). "principal" = degradado Borealis con texto Night.
import QtQuick
import QtQuick.Shapes

Item {
    id: pastilla

    property string texto
    property string atajo: ""          // p. ej. "Esc": va aparte, entre comillas visuales
    property bool principal: false
    property int alto: 36
    signal clic()

    implicitWidth: fila.implicitWidth + 28
    implicitHeight: alto
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: texto
    Accessible.onPressAction: clic()

    scale: area.pressed ? 0.96 : 1
    Behavior on scale { NumberAnimation { duration: 100 } }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: pastilla.principal ? "transparent"
             : area.containsMouse || pastilla.activeFocus ? "#26212b" : Qt.rgba(1, 1, 1, 0.08)
        gradient: pastilla.principal ? degradado : null
    }
    Gradient {
        id: degradado
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: "#b79cfe" }
        GradientStop { position: 0.55; color: "#e99794" }
        GradientStop { position: 1; color: "#fe9565" }
    }
    // Aro de foco de teclado: borde Lily
    Rectangle {
        visible: pastilla.activeFocus
        anchors.fill: parent
        anchors.margins: -4
        radius: height / 2
        color: "transparent"
        border.width: 2
        border.color: "#b79cfe"
    }

    Row {
        id: fila
        anchors.centerIn: parent
        spacing: 8
        Rectangle {
            visible: pastilla.atajo !== ""
            anchors.verticalCenter: parent.verticalCenter
            width: tecla.implicitWidth + 12
            height: 22
            radius: 6
            color: Qt.rgba(1, 1, 1, 0.12)
            Text {
                id: tecla
                anchors.centerIn: parent
                text: pastilla.atajo
                font.family: "Montserrat"
                font.pixelSize: 12
                font.weight: Font.Bold
                color: "white"
            }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: pastilla.texto
            font.family: "Montserrat"
            font.pixelSize: 13
            font.weight: pastilla.principal ? Font.Bold : Font.DemiBold
            color: pastilla.principal ? "#171519" : "white"
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: pastilla.clic()
    }
    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
            pastilla.clic()
            e.accepted = true
        }
    }
}
