// Borealis OS · Nombre de una sección (13/700, mayúsculas, espaciado 0.08 em, alto 24)
import QtQuick

import Borealis.Texto
Text {
    property string texto
    property color tinta: "#e99794"
    height: 24
    leftPadding: 8
    verticalAlignment: Text.AlignVCenter
    text: texto.toUpperCase()
    font.family: "Montserrat"
    font.pixelSize: 13
    font.weight: Grosor.titulo
    font.letterSpacing: 13 * 0.08
    color: Tema.deSeccion(tinta, Tema.mezcla)   // su color con Borealis; con otra mezcla, el base
}
