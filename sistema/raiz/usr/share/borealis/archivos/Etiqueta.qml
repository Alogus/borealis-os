// Etiqueta emergente Borealis (ficha os-archivos § 5): píldora #2A2430, texto 13/600, relleno 8 × 15,
// borde 1 px del énfasis al 65 %; sale a los 350 ms. Uso: Etiqueta { visible: algo.hovered; text: "…"; acento: … }
import QtQuick
import QtQuick.Controls.Basic as C
import Borealis.Texto

C.ToolTip {
    id: et
    property color acento: "#b79cfe"
    delay: 350
    padding: 0
    leftPadding: 15
    rightPadding: 15
    topPadding: 8
    bottomPadding: 8
    contentItem: Text {
        text: et.text
        font.family: "Montserrat"
        font.pixelSize: 13
        font.weight: Grosor.boton
        color: "white"
    }
    background: Rectangle {
        radius: height / 2
        color: "#2a2430"
        border.color: Qt.rgba(et.acento.r, et.acento.g, et.acento.b, 0.65)
    }
}
