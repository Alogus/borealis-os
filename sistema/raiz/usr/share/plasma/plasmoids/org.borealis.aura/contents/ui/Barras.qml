// Tres barras Lily que se mueven mientras suena algo (quietas en pausa o con Reducir movimiento)
import QtQuick

import Borealis.Texto
Row {
    id: barras
    property bool moviendo: true
    spacing: 2
    height: 14

    Repeater {
        model: 3
        Rectangle {
            id: barra
            required property int index
            anchors.bottom: parent.bottom
            width: 3
            radius: 1.5
            color: Tema.base
            height: barras.moviendo ? 4 : [8, 12, 6][index]
            SequentialAnimation on height {
                running: barras.moviendo
                loops: Animation.Infinite
                NumberAnimation { to: [12, 6, 14][barra.index]; duration: [420, 360, 480][barra.index]; easing.type: Easing.InOutSine }
                NumberAnimation { to: [5, 13, 7][barra.index]; duration: [380, 440, 400][barra.index]; easing.type: Easing.InOutSine }
            }
        }
    }
}
