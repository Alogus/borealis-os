// "Esta sección llega en una próxima versión…" + "Abrir herramientas avanzadas" (ficha § 5)
import QtQuick

import Borealis.Texto
Column {
    width: parent ? parent.width : 0
    spacing: 0
    Item { width: 1; height: 6 }
    Rectangle {
        x: 20
        width: parent.width - 40
        height: caja.implicitHeight + 80
        radius: 20
        color: Qt.rgba(1, 1, 1, 0.06)
        Column {
            id: caja
            anchors.centerIn: parent
            width: parent.width - 60
            spacing: 20
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                lineHeight: 1.5
                textFormat: Text.StyledText
                text: "Esta sección llega en una próxima versión.<br><font color='#bdbdbd'>Mientras tanto, puedes usar las herramientas avanzadas del sistema.</font>"
                font.family: "Montserrat"
                font.pixelSize: 17
                font.weight: Grosor.contenido
                color: "white"
            }
            Boton {
                anchors.horizontalCenter: parent.horizontalCenter
                texto: "Abrir herramientas avanzadas"
                onActivar: ajustes.herramientasAvanzadas()
            }
        }
    }
}
