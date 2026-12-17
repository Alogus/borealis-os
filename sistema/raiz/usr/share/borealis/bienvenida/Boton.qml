// Botón píldora: 52 de alto en el pie (17/600), 40 el chico (15/600). El principal lleva el degradado
// y el texto en Night 700; el secundario, blanco 10 %. Aro con el ratón encima o con el teclado.
import QtQuick

Rectangle {
    id: boton
    property string texto: ""
    property bool principal: false
    property bool chico: false
    signal activar()
    readonly property bool encima: zona.containsMouse
    width: etiqueta.implicitWidth + (chico ? 40 : 60)
    height: chico ? 40 : 52
    radius: height / 2
    color: principal ? "transparent" : (encima ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.1))
    gradient: principal ? degradado : null
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: texto
    Accessible.onPressAction: activar()
    Keys.onReturnPressed: activar()
    Keys.onEnterPressed: activar()
    Keys.onSpacePressed: activar()
    Degradado { id: degradado }
    Text {
        id: etiqueta
        anchors.centerIn: parent
        text: boton.texto
        font.family: "Montserrat"
        font.pixelSize: bv.tam(boton.chico ? 15 : 17)
        font.weight: boton.principal ? 700 : bv.pesoBoton
        color: boton.principal ? "#171519" : "white"
    }
    Aro { visible: boton.encima || (boton.activeFocus && bv.teclado); radio: boton.radius }
    MouseArea {
        id: zona
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: boton.activar()
    }
}
