// Botón de texto (prototipo .btn): alto 36, radio 18, 600/13. estilo "" = blanco 10 %;
// "p" = principal (degradado, texto Night 700); "w" = cuidado (Melon 18 %, texto Melon).
import QtQuick

import Borealis.Texto
Rectangle {
    id: boton
    property string texto: ""
    property string estilo: ""
    signal pulsado()

    width: etiqueta.implicitWidth + 32
    height: 36
    radius: 18
    color: estilo === "w" ? Qt.rgba(254 / 255, 149 / 255, 101 / 255, encima.hovered ? 0.26 : 0.18)
         : estilo === "p" ? "transparent" : Qt.rgba(1, 1, 1, encima.hovered ? 0.16 : 0.1)
    gradient: estilo === "p" ? degradado : null
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: texto
    Gradient {
        id: degradado
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: Tema.uno }
        GradientStop { position: 0.55; color: Tema.medio }
        GradientStop { position: 1; color: Tema.dos }
    }
    Text {
        id: etiqueta
        anchors.centerIn: parent
        text: boton.texto
        font.family: "Montserrat"
        font.pixelSize: 13
        font.weight: Grosor.boton
        color: boton.estilo === "p" ? "#171519" : boton.estilo === "w" ? "#fe9565" : "white"
    }
    Aro {
        visible: encima.hovered || boton.activeFocus
        radio: boton.radius
    }
    HoverHandler { id: encima; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: boton.pulsado() }
    Keys.onReturnPressed: boton.pulsado()
    Keys.onEnterPressed: boton.pulsado()
    Keys.onSpacePressed: boton.pulsado()
}
