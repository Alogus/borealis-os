// Botón píldora 44 (ficha § 4): blanco 10 %; el principal con el degradado y texto Night
import QtQuick

Rectangle {
    id: boton
    readonly property bool esFila: true
    property string texto: ""
    property bool principal: false
    signal activar()
    function izquierda() { return false }
    function derecha() { return false }
    readonly property bool enfocada: ajustes.porTeclado && ajustes.filaActual === boton && ajustes.region === "panel"
    width: etiqueta.implicitWidth + 44
    height: 44
    radius: 22
    color: principal ? "transparent" : (zona.containsMouse || enfocada ? "#26212b" : Qt.rgba(1, 1, 1, 0.1))
    Accessible.role: Accessible.Button
    Accessible.name: texto
    gradient: principal ? degradado : null
    Gradient {
        id: degradado
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: "#b79cfe" }
        GradientStop { position: 0.55; color: "#e99794" }
        GradientStop { position: 1; color: "#fe9565" }
    }
    Text {
        id: etiqueta
        anchors.centerIn: parent
        text: boton.texto
        font.family: "Montserrat"
        font.pixelSize: 15
        font.weight: boton.principal ? Font.Bold : Font.DemiBold
        color: boton.principal ? "#171519" : "white"
    }
    Aro { visible: zona.containsMouse || boton.enfocada; radio: 22 }
    MouseArea {
        id: zona
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            ajustes.enfocarFila(boton)
            boton.activar()
        }
    }
}
